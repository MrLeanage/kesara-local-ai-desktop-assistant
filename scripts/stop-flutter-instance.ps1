# Restrict shutdown to the executable built in this checkout.
function Stop-KesaraFlutterInstance {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root, [switch]$ForceRestart)
    $buildRoot = [IO.Path]::GetFullPath((Join-Path $Root 'ui\build\windows')).TrimEnd('\') + '\'
    foreach ($process in @(Get-Process -Name 'kesara_workspace' -ErrorAction SilentlyContinue)) {
        try { $path = $process.Path } catch { $path = $null }
        if (-not $path) {
            Write-Warning "Cannot inspect Kesara process $($process.Id); leaving it untouched."
            continue
        }
        if (-not $path.StartsWith($buildRoot, [StringComparison]::OrdinalIgnoreCase)) { continue }
        Write-Host "[Preflight] Closing existing Kesara instance (PID $($process.Id))"
        try {
            if ($process.HasExited) { continue }
            [void]$process.CloseMainWindow()
            if ($process.WaitForExit(5000)) { continue }
            if (-not $ForceRestart) {
                throw 'Kesara did not close gracefully. Save any work and close it, or rerun with -ForceRestart to terminate this checkout instance.'
            }
            # Use the original process object rather than looking up its PID again.
            if (-not $process.HasExited) { $process.Kill() }
            if (-not $process.WaitForExit(5000)) { throw 'Kesara is still running; build cancelled.' }
        } catch {
            if (-not $process.HasExited) { throw }
        } finally {
            $process.Dispose()
        }
    }
}
