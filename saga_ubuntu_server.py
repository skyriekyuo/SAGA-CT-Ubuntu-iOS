#!/usr/bin/env python3
import json
import os
import platform
import subprocess
from http.server import BaseHTTPRequestHandler, HTTPServer

HOST = "0.0.0.0"
PORT = 8765

def detect_device_profile(ua: str, client_ip: str) -> dict:
    u = (ua or "").lower()
    if "xbox" in u:
        return {"device": "Xbox Series X|S / Xbox One", "mode": "xbox-edge-portal", "default_target": "windows", "action_label": "Open Xbox Dev Portal (11443)", "action_cmd": f"Start-Process 'https://{client_ip}:11443'"}
    if "playstation 5" in u or "ps5" in u:
        return {"device": "PlayStation 5", "mode": "playstation-ps5", "default_target": "local", "action_label": "PS5 Node Status", "action_cmd": f"echo PS5 Connected at {client_ip}"}
    if "playstation 4" in u or "ps4" in u:
        return {"device": "PlayStation 4 (GoldHEN)", "mode": "playstation-goldhen", "default_target": "local", "action_label": "Probe GoldHEN (9090)", "action_cmd": f"Test-NetConnection -ComputerName {client_ip} -Port 9090"}
    if "nintendo switch" in u:
        return {"device": "Nintendo Switch", "mode": "switch-nx-mode", "default_target": "local", "action_label": "Check Switch Stage", "action_cmd": "dir C:\\Skyriekyuo_Universal_Stage\\Switch_SD"}
    if "playstation vita" in u or "vita" in u:
        return {"device": "PS Vita (1GB Internal Ready)", "mode": "vita-internal-1gb", "default_target": "windows", "action_label": "Push VitaDeploy via FTP", "action_cmd": f"C:\\Skyriekyuo_Universal_Stage\\Universal-Launch-Hub.ps1 -Target Vita-FTP -IpAddress {client_ip}"}
    if "nintendo 3ds" in u or "new nintendo 3ds" in u:
        return {"device": "Nintendo 3DS", "mode": "3ds-luma-mode", "default_target": "windows", "action_label": "Sync 3DS SD", "action_cmd": "C:\\Skyriekyuo_Universal_Stage\\Universal-Launch-Hub.ps1 -Target 3DS-SD -DriveLetter D"}
    if "iphone" in u or "ipad" in u:
        return {"device": "Apple iPhone / iPad", "mode": "ios-4tier-runtime", "default_target": "iphone", "action_label": "Ubuntu ARM64 Check", "action_cmd": "uname -a"}
    if "android" in u:
        return {"device": "Android Native Node", "mode": "android-native-bridge", "default_target": "android", "action_label": "Android Kernel Check", "action_cmd": "uname -a"}
    if "steam" in u or "linux" in u:
        return {"device": "Linux / Steam Deck PC", "mode": "desktop-linux-mesh", "default_target": "wsl", "action_label": "WSL2 Kernel Check", "action_cmd": "uname -a"}
    return {"device": "Windows / Desktop Workstation", "mode": "desktop-full-mesh", "default_target": "local", "action_label": "Host Info", "action_cmd": "hostname"}

class AdaptiveMeshHandler(BaseHTTPRequestHandler):
    def _send_json(self, code, payload):
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()
        self.wfile.write(json.dumps(payload).encode("utf-8"))

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        client_ip = self.client_address[0]
        ua = self.headers.get("User-Agent", "")
        if self.path == "/" or self.path == "/index.html":
            ui_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "saga_dual_core.html")
            if os.path.exists(ui_path):
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.end_headers()
                with open(ui_path, "rb") as f:
                    self.wfile.write(f.read())
                return
        if self.path == "/device-profile":
            prof = detect_device_profile(ua, client_ip)
            prof["client_ip"] = client_ip
            self._send_json(200, prof)
            return
        if self.path == "/health":
            self._send_json(200, {
                "status": "online",
                "version": "31.0-AdaptiveMeshFixed",
                "arch": platform.machine(),
                "os": platform.system(),
                "detected_client": detect_device_profile(ua, client_ip)
            })
            return
        self._send_json(404, {"error": "unknown endpoint"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length).decode("utf-8", errors="replace") if length > 0 else "{}"
        body = json.loads(raw or "{}")
        target = body.get("target", "local")
        cmd = body.get("cmd", "")
        ip = body.get("ip", self.client_address[0])
        user = body.get("user", "root")

        if not cmd:
            self._send_json(400, {"error": "missing cmd"})
            return

        try:
            if target == "android":
                res = subprocess.run(["adb", "shell", cmd], capture_output=True, text=True, timeout=20)
            elif target == "iphone":
                res = subprocess.run(["ssh", "-o", "StrictHostKeyChecking=no", f"{user}@{ip}", f"chroot /var/mobile/ubuntu-arm64 /bin/bash -c '{cmd}'"], capture_output=True, text=True, timeout=20)
            elif target == "linux":
                res = subprocess.run(["ssh", "-o", "StrictHostKeyChecking=no", f"{user}@{ip}", cmd], capture_output=True, text=True, timeout=20)
            elif target == "wsl":
                res = subprocess.run(["wsl", "-u", "root", "--", "bash", "-c", cmd], capture_output=True, text=True, timeout=20)
            else:
                res = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=20)

            combined = (res.stdout or "") + (res.stderr or "")
            self._send_json(200, {"target": target, "returncode": res.returncode, "output": combined.strip()})
        except Exception as exc:
            self._send_json(200, {"target": target, "returncode": 1, "output": f"Execution note: {exc}"})

if __name__ == "__main__":
    server = HTTPServer((HOST, PORT), AdaptiveMeshHandler)
    print(f"SAGA-CT v31.0 Adaptive Mesh listening on http://{HOST}:{PORT}")
    server.serve_forever()