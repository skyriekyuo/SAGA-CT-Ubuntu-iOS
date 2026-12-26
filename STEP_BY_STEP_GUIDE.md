

## Tier 3: Modern Non-Jailbroken iPhones (iPhone 15 / 16 / 17 & iOS 17+)
1. Install **SideStore** + **UTM** + **StikDebug** (for on-device JIT) on your modern iPhone.
2. Boot an **Ubuntu 22.04 / 24.04 ARM64** VM inside UTM.
3. Inside the UTM Ubuntu terminal, run: `bash tier3_modern_iphone.sh <YOUR_WINDOWS_PC_IP> <YOUR_WINDOWS_USER>` to link the iPhone directly into `127.0.0.1:8765` over Reverse-SSH.


## Tier 4: Zero-Jailbreak & Zero-Sideload Stock iPhone (Safari WebClip PWA)
1. Bind `saga_ubuntu_server.py` to `0.0.0.0:8765` (or expose via Tailscale / Cloudflare Tunnel).
2. On any stock iPhone, open Safari to `http://<WINDOWS_PC_IP>:8765/`.
3. Tap **Share -> Add to Home Screen** to launch the full-screen **Ubuntu-iOS** interface with zero jailbreak or sideloading.
