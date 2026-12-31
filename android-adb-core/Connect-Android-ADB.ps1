param(
    [string]$ApkPath = ""
)

$wingetLinks = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links"
if ((Test-Path "$wingetLinks\adb.exe") -and ($env:Path -notlike "*$wingetLinks*")) {
    $env:Path = "$wingetLinks;$env:Path"
}

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Google Android Platform-Tools via winget..." -ForegroundColor Yellow
    winget install --id Google.PlatformTools --exact --silent --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User") + ";$wingetLinks"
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
