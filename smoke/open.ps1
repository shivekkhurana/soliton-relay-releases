# Opens the app with its own data folder, checks that it runs and reports, takes a
# picture and asks it to quit.
param([string]$Folder, [string]$Version, [string]$Msys)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force results | Out-Null
$exe = (Resolve-Path "$Folder/soliton-weighbridge-relay.exe").Path

# Software OpenGL next to the app; only this test needs it.
$bin = Get-ChildItem $Msys, "C:/msys64" -Recurse -Filter opengl32.dll -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match "mingw64" } | Select-Object -First 1
if (-not $bin) { throw "Mesa is not installed" }
Copy-Item "$($bin.DirectoryName)/*.dll" (Split-Path $exe)

$data = Join-Path $env:RUNNER_TEMP "relay-data"
New-Item -ItemType Directory -Force $data | Out-Null
$env:WEIGHBRIDGE_CONFIG_DIR = $data
$app = Start-Process $exe -ArgumentList open -PassThru -RedirectStandardError results/stderr.txt
$status = Join-Path $data "monitor.json"
foreach ($i in 1..60) {
    Start-Sleep 1
    if ($app.HasExited) { Get-Content results/stderr.txt; throw "the app ended with code $($app.ExitCode)" }
    if (Test-Path $status) { break }
}
if (-not (Test-Path $status)) { throw "the relay does not report" }
Start-Sleep 10
$app.Refresh()
if ($app.HasExited) { throw "the app ended" }
if ($app.MainWindowHandle -eq 0) { throw "the app has no window" }
if (-not (Test-Path (Join-Path $data "tickets.sqlite3"))) { throw "no ticket database" }
$shown = (Get-Content $status -Raw | ConvertFrom-Json).Version
if ($shown -ne $Version) { throw "the app is version $shown" }

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$picture = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
[System.Drawing.Graphics]::FromImage($picture).CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
$picture.Save((Join-Path (Resolve-Path results) "app.png"))

New-Item (Join-Path $data "window-quit") | Out-Null
if (-not $app.WaitForExit(20000)) { $app.Kill(); throw "the app did not quit" }
Write-Host "the app opened, reported version $shown and quit"
