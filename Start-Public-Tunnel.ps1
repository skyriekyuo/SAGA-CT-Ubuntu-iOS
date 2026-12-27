Write-Host "=== SAGA-CT v34.0 GLOBAL HTTPS TUNNEL (CLOUDFLARED) ===" -ForegroundColor Cyan
$wingetLinks = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links"
if ((Test-Path "$wingetLinks\cloudflared.exe") -and ($env:Path -notlike "*$wingetLinks*")) {
    $env:Path = "$wingetLinks;$env:Path"
}
if (-not (Get-Command cloudflared -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Cloudflare Tunnel CLI via winget..." -ForegroundColor Yellow
    winget install --id Cloudflare.cloudflared --exact --silent --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User") + ";$wingetLinks"
}
Write-Host "Starting encrypted HTTPS tunnel to http://127.0.0.1:8765 (Copy the *.trycloudflare.com URL below onto your iPhone or Android)..." -ForegroundColor Green
cloudflared tunnel --url http://127.0.0.1:8765
