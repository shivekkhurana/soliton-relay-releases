# Opens the app with its own data folder, checks that it stays open and reports,
# takes pictures and asks it to quit.
param([string]$Folder, [string]$Version, [string]$Msys)
. "$PSScriptRoot/common.ps1"
$exe = (Resolve-Path "$Folder/soliton-weighbridge-relay.exe").Path
Copy-Item "$(Find-Mesa $Msys)/*.dll" (Split-Path $exe)
$data = Join-Path $env:RUNNER_TEMP "relay-data"
New-Item -ItemType Directory -Force $data | Out-Null
$env:WEIGHBRIDGE_CONFIG_DIR = $data
$start = Get-Date
$app = Start-Process $exe -ArgumentList open -PassThru -RedirectStandardError results/stderr.txt
$null = $app.Handle # keeps the exit code readable

function Stop-Test([string]$Reason) {
    Save-Picture "failed"
    if ($app.HasExited) { Write-Host ("the app ended {0:n1} s after its start with code 0x{1:X8}" -f ($app.ExitTime - $start).TotalSeconds, $app.ExitCode) }
    else { $app.Kill() }
    Write-Host "---- what it wrote"; Get-Content results/stderr.txt | Write-Host
    Get-ChildItem $data -Recurse | Select-Object Name, Length | Out-String | Write-Host
    Get-Content "$data/update/*.log" -ErrorAction SilentlyContinue | Write-Host
    Write-Host "---- crashes"; Show-Crashes $start
    throw $Reason
}

$status = Join-Path $data "monitor.json"
foreach ($i in 1..60) {
    Start-Sleep 1
    $app.Refresh()
    if ($app.HasExited) { Stop-Test "the app ended while it was starting" }
    if ((Test-Path $status) -and $app.MainWindowHandle -ne 0) { break }
}
if (-not (Test-Path $status)) { Stop-Test "the relay does not report" }
if ($app.MainWindowHandle -eq 0) { Stop-Test "the app has no window" }
Save-Picture "app-opened"
# Longer than the 15 seconds after which it first looks for updates.
foreach ($i in 1..25) {
    Start-Sleep 1
    $app.Refresh()
    if ($app.HasExited) { Stop-Test "the app ended by itself" }
    if (-not $app.Responding) { Stop-Test "the window does not respond" }
}
Save-Picture "app"
if (-not (Test-Path (Join-Path $data "tickets.sqlite3"))) { Stop-Test "no ticket database" }
$shown = (Get-Content $status -Raw | ConvertFrom-Json).Version
if ($shown -ne $Version) { Stop-Test "the app is version $shown" }

New-Item (Join-Path $data "window-quit") | Out-Null
if (-not $app.WaitForExit(20000)) { Stop-Test "the app did not quit" }
if ($app.ExitCode -ne 0) { Stop-Test "the app did not quit cleanly" }
Get-Content results/stderr.txt | Write-Host
Write-Host "the app opened, reported version $shown, stayed open and quit"
