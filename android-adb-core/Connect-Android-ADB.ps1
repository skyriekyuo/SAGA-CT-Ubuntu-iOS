param(
    [string]$ApkPath = ""
)
$rootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not $ApkPath) {
    $ApkPath = Join-Path $rootDir "Ubuntu-iOS-Android-v21.apk"
}
adb devices
if (Test-Path $ApkPath) {
    Write-Host "Installing $ApkPath via ADB..." -ForegroundColor Yellow
    adb install -r $ApkPath
}
adb reverse tcp:8765 tcp:8765
Write-Host "[ACTIVE] Android 127.0.0.1:8765 tunneled to Host Ubuntu Bridge (Zero Termux)" -ForegroundColor Green