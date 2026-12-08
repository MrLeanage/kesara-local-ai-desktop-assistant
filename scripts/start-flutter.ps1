[CmdletBinding()]
param([switch]$SkipChecks, [switch]$ForceRestart)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$python = Join-Path $root '.venv\Scripts\python.exe'
$ui = Join-Path $root 'ui'

function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Program exited with code $LASTEXITCODE"
    }
}

. (Join-Path $PSScriptRoot 'stop-flutter-instance.ps1')

Push-Location $root
try {
    Stop-KesaraFlutterInstance -Root $root -ForceRestart:$ForceRestart
    if (-not (Test-Path $python)) {
        Write-Host '[Setup] Creating Python 3.13 virtual environment'
        $py = Get-Command py.exe -ErrorAction SilentlyContinue
        if (-not $py) {
            throw 'Python launcher not found. Install Python 3.13 for Windows, then rerun this command.'
        }
        Invoke-Checked $py.Source @('-3.13','-m','venv','.venv')
        if (-not (Test-Path $python)) {
            throw 'Virtual environment creation did not produce python.exe.'
        }
    }
    # Install declared voice dependencies only when the import probe fails.
    & $python -c "import importlib.util as u; import sys; sys.exit(0 if all(u.find_spec(m) is not None for m in ('huggingface_hub','faster_whisper','sounddevice')) else 1)"
    if ($LASTEXITCODE -ne 0) {
        Write-Host '[Setup] Restoring pinned Python dependencies for voice'
        try {
            Invoke-Checked $python @('-m','pip','install','-r','requirements-lock.txt')
            Invoke-Checked $python @('-m','pip','check')
        } catch {
            Write-Warning "Voice setup failed; text workspace remains available. $_"
        }
    }
    $flutter = (Get-Command flutter -ErrorAction Stop).Source
    if (-not $SkipChecks) {
        Write-Host '[1/5] Checking Python modules'
        Invoke-Checked $python @('-m','unittest','discover','-s','tests/unit/bridge','-v')
        Invoke-Checked $python @('-m','unittest','discover','-s','tests/unit/performance','-v')
    }
    Write-Host '[Setup] Checking configured AI model'
    try {
        Invoke-Checked $python @('-m','src.bridge.model_preflight')
    } catch {
        Write-Warning "AI model setup failed; workspace remains available. $_"
    }
    Write-Host '[2/5] Exporting performance snapshot'
    Invoke-Checked $python @('-m','src.performance.export')
    $env:KESARA_PERFORMANCE_SNAPSHOT = (Resolve-Path 'data/performance-snapshot.json').Path

    $env:KESARA_ROOT = $root
    $env:KESARA_PYTHON = $python
    Set-Location $ui
    Write-Host '[3/5] Preparing Flutter Windows application'
    if (-not (Test-Path 'windows/CMakeLists.txt')) {
        # Generate in isolation so SDK templates cannot modify application sources.
        $scaffold = Join-Path ([System.IO.Path]::GetTempPath()) ("kesara-scaffold-" + [guid]::NewGuid().ToString('N'))
        try {
            Invoke-Checked $flutter @('create','--no-pub','--platforms=windows','--project-name','kesara_workspace',$scaffold)
            Copy-Item (Join-Path $scaffold 'windows') -Destination (Join-Path $ui 'windows') -Recurse
        } finally {
            if (Test-Path $scaffold) { Remove-Item $scaffold -Recurse -Force }
        }
    }
    # Apply existing Kesara branding to both existing and newly generated runners.
    Invoke-Checked $python @((Join-Path $root 'scripts/brand-windows.py'))
    # Earlier versions of this launcher created a default counter-app test.
    # Only remove an untracked file that matches that known generated template.
    $template = Join-Path $ui 'test\widget_test.dart'
    if (Test-Path $template) {
        $tracked = git ls-files -- 'test/widget_test.dart'
        if ($LASTEXITCODE -ne 0) { throw 'Unable to check generated test ownership.' }
        $content = Get-Content $template -Raw
        if (-not $tracked -and $content -match 'MyApp' -and $content -match 'Counter increments smoke test') {
            Write-Host '[Setup] Removing obsolete generated counter test'
            Remove-Item $template
        }
    }
    Invoke-Checked $flutter @('pub','get')

    if (-not $SkipChecks) {
        Write-Host '[4/5] Running Flutter checks'
        Invoke-Checked $flutter @('analyze')
        # Widget tests must not consume the user's real benchmark snapshot.
        $snapshot = $env:KESARA_PERFORMANCE_SNAPSHOT
        try {
            Remove-Item Env:KESARA_PERFORMANCE_SNAPSHOT -ErrorAction SilentlyContinue
            Invoke-Checked $flutter @('test','--coverage')
        } finally {
            $env:KESARA_PERFORMANCE_SNAPSHOT = $snapshot
        }
    }
    Stop-KesaraFlutterInstance -Root $root -ForceRestart:$ForceRestart
    Write-Host '[5/5] Launching Kesara Flutter workspace'
    Invoke-Checked $flutter @('run','-d','windows')
} catch {
    Write-Host "Kesara Flutter launch failed: $_" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
