param(
    [string]$ApkPath = ""
)
$ptDir = "C:\platform-tools"
if ((Test-Path "$ptDir\adb.exe") -and ($env:Path -notlike "*$ptDir*")) {
    $env:Path = "$ptDir;$env:Path"
}
if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host "Downloading Android Platform-Tools..." -ForegroundColor Yellow
    $zip = "$env:TEMP\pt.zip"
    Invoke-WebRequest -Uri "https://google.com" -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath "C:\" -Force
    Remove-Item $zip -Force
    $env:Path = "$ptDir;$env:Path"
}

$rootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $ApkPath) {
    $ApkPath = Join-Path $rootDir "Ubuntu-iOS-Android-v21.apk"
}

Write-Host "=== SAGA-CT NATIVE ANDROID ADB TERMINAL BRIDGE ===" -ForegroundColor Cyan
adb devices
if ($ApkPath -and (Test-Path $ApkPath)) {
    Write-Host "Installing $ApkPath via ADB..." -ForegroundColor Yellow
    adb install -r $ApkPath
}
adb reverse tcp:8765 tcp:8765
Write-Host "[ACTIVE] Android 127.0.0.1:8765 tunneled to Host Ubuntu Bridge (Zero Termux)" -ForegroundColor Green