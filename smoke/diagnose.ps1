# Temporary: finds out why the app ends on the runner.
param([string]$New, [string]$Control, [string]$Msys)
$ErrorActionPreference = "Continue"
New-Item -ItemType Directory -Force results | Out-Null
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
function Picture($name) {
    $s = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $p = New-Object System.Drawing.Bitmap $s.Width, $s.Height
    [System.Drawing.Graphics]::FromImage($p).CopyFromScreen($s.Location, [System.Drawing.Point]::Empty, $s.Size)
    $p.Save("$PWD/results/$name.png")
}
$bin = Get-ChildItem $Msys, "C:/msys64" -Recurse -Filter opengl32.dll -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match "mingw64" } | Select-Object -First 1
Write-Host "Mesa: $($bin.FullName)"
Get-ChildItem "$($bin.DirectoryName)/*.dll" | Select-Object Name, Length | Out-String | Write-Host
foreach ($case in @(
        @("control-llvmpipe", $Control, "llvmpipe"), @("new-llvmpipe", $New, "llvmpipe"),
        @("control-softpipe", $Control, "softpipe"), @("new-softpipe", $New, "softpipe"),
        @("control-default", $Control, ""), @("new-default", $New, ""))) {
    $name, $source, $driver = $case
    Write-Host "::group::$name"
    $dir = Join-Path $env:RUNNER_TEMP "run-$name"; $data = Join-Path $env:RUNNER_TEMP "data-$name"
    New-Item -ItemType Directory -Force $dir, $data | Out-Null
    Copy-Item $source "$dir/soliton-weighbridge-relay.exe"
    Copy-Item "$($bin.DirectoryName)/*.dll" $dir
    $env:WEIGHBRIDGE_CONFIG_DIR = $data
    $env:GALLIUM_DRIVER = $driver
    $start = Get-Date
    $app = Start-Process "$dir/soliton-weighbridge-relay.exe" -ArgumentList open -PassThru -RedirectStandardError "results/$name.txt"
    $null = $app.Handle # keeps the exit code readable
    foreach ($i in 1..50) {
        Start-Sleep -Milliseconds 400
        $app.Refresh()
        if ($app.HasExited) { break }
        if ($i -in 3, 6, 12, 25, 50) { Picture "$name-$i"; Write-Host "$i window $($app.MainWindowHandle) '$($app.MainWindowTitle)' responding $($app.Responding) memory $([int]($app.WorkingSet64/1MB)) MB" }
    }
    if ($app.HasExited) { Write-Host ("ENDED after {0:n1} s, code 0x{1:X8}" -f ($app.ExitTime - $start).TotalSeconds, $app.ExitCode) }
    else {
        Write-Host "STILL OPEN after 20 s"
        New-Item "$data/window-quit" | Out-Null
        if ($app.WaitForExit(20000)) { Write-Host ("quit when asked, code 0x{0:X8}" -f $app.ExitCode) } else { Write-Host "DID NOT QUIT"; $app.Kill() }
    }
    Get-Content "results/$name.txt" | Select-Object -First 80 | Out-String | Write-Host
    Get-ChildItem $data -Recurse | Select-Object FullName, Length, LastWriteTime | Out-String -Width 200 | Write-Host
    Get-Content "$data/update/*.log" -ErrorAction SilentlyContinue | Write-Host
    Start-Sleep 3
    Get-WinEvent -FilterHashtable @{ LogName = "Application"; StartTime = $start } -ErrorAction SilentlyContinue |
        Where-Object { $_.ProviderName -match "Application Error|Error Reporting|Hang" } | ForEach-Object { Write-Host $_.ProviderName; Write-Host $_.Message }
    Write-Host "::endgroup::"
}
