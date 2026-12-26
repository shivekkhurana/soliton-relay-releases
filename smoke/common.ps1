# Shared by the tests that open the real app.
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force results | Out-Null
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

# The runner has no graphics card, so Mesa draws in software. The driver is named,
# because Mesa's own choice on Windows (Direct3D 12) ends every program that opens a
# window there, with code 0x80070057: 0.0.22, from before the updater, just the same.
$env:GALLIUM_DRIVER = "llvmpipe"

function Find-Mesa([string]$Msys) {
    $dll = Get-ChildItem $Msys, "C:/msys64" -Recurse -Filter opengl32.dll -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match "mingw64" } | Select-Object -First 1
    if (-not $dll) { throw "Mesa is not installed" }
    $dll.DirectoryName
}

function Save-Picture([string]$Name) {
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $picture = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
    [System.Drawing.Graphics]::FromImage($picture).CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
    $picture.Save((Join-Path (Resolve-Path results) "$Name.png"))
}

# What Windows noted about programs that crashed or hung.
function Show-Crashes([datetime]$Since) {
    Start-Sleep 3
    Get-WinEvent -FilterHashtable @{ LogName = "Application"; StartTime = $Since } -ErrorAction SilentlyContinue |
        Where-Object { $_.ProviderName -match "Application Error|Application Hang|Error Reporting" } |
        ForEach-Object { Write-Host "$($_.ProviderName): $($_.Message)" }
}
