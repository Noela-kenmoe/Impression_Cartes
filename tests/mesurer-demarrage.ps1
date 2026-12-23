param([Parameter(Mandatory=$true)][string]$Exe)
$ErrorActionPreference = 'Stop'
$resolved = (Resolve-Path -LiteralPath $Exe).Path
for ($run = 1; $run -le 3; $run++) {
    $info = [Diagnostics.ProcessStartInfo]::new($resolved)
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.WorkingDirectory = Split-Path -Parent $resolved
    $info.EnvironmentVariables['NK_FENETRE_CACHEE'] = '1'
    $info.EnvironmentVariables['NK_AGENT_EXIT'] = '30'
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $process = [Diagnostics.Process]::Start($info)
    $peak = 0L
    while (-not $process.WaitForExit(20)) {
        $process.Refresh()
        $peak = [Math]::Max($peak, $process.PeakWorkingSet64)
        if ($watch.ElapsedMilliseconds -gt 60000) { throw 'Timeout NkRef' }
    }
    $watch.Stop()
    if ($process.ExitCode -ne 0) { throw 'NkRef failed' }
    [pscustomobject]@{ Run=$run; Milliseconds=$watch.ElapsedMilliseconds; PeakMiB=[Math]::Round($peak / 1MB, 2) }
    $process.Dispose()
}