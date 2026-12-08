[CmdletBinding()]
param([switch]$SkipChecks)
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

Push-Location $root
try {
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
    $flutter = (Get-Command flutter -ErrorAction Stop).Source
    if (-not $SkipChecks) {
        Write-Host '[1/5] Checking Python modules'
        Invoke-Checked $python @('-m','unittest','discover','-s','tests/unit/bridge','-v')
        Invoke-Checked $python @('-m','unittest','discover','-s','tests/unit/performance','-v')
    }
    Write-Host '[2/5] Exporting performance snapshot'
    Invoke-Checked $python @('-m','src.performance.export')
    $env:KESARA_PERFORMANCE_SNAPSHOT = (Resolve-Path 'data/performance-snapshot.json').Path

    Set-Location $ui
    Write-Host '[3/5] Preparing Flutter Windows application'
    if (-not (Test-Path 'windows/CMakeLists.txt')) {
        Invoke-Checked $flutter @('create','--platforms=windows','--project-name','kesara_workspace','.')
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
    Write-Host '[5/5] Launching Kesara Flutter preview'
    Invoke-Checked $flutter @('run','-d','windows')
} catch {
    Write-Host "Kesara Flutter launch failed: $_" -ForegroundColor Red
    exit 1
} finally {
    Pop-Location
}
