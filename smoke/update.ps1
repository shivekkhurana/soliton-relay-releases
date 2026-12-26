# Lets the real app update itself, and go back after an update that fails. The
# builds have a throwaway key and read releases from this computer only.
param([string]$Tests, [string]$Msys)
. "$PSScriptRoot/common.ps1"
$mesa = Find-Mesa $Msys
$start = Get-Date
$run = Start-Process "$Tests/update-rehearsal.exe" -ArgumentList "run", "`"$(Resolve-Path "$Tests/rehearsal")`"", "`"$mesa`"" -PassThru -NoNewWindow -RedirectStandardOutput results/update.txt -RedirectStandardError results/update-errors.txt
$null = $run.Handle
$i = 0
while (-not $run.WaitForExit(5000)) {
    Save-Picture ("update-{0:d2}" -f $i)
    if (++$i -gt 72) { $run.Kill(); break }
}
Get-Content results/update.txt, results/update-errors.txt | Write-Host
if ($run.ExitCode -ne 0) { Show-Crashes $start; throw "the update rehearsal failed" }
if (-not (Select-String -Quiet "passed" results/update.txt)) { throw "the update rehearsal did not finish" }
