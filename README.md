# SAGA-CT-Ubuntu-iOS

> **Multi-theme iOS/Ubuntu spatial OS, native Android launcher APK, 4-tier iPhone jailbreak/ARM64 chroot, Microsoft WSL2/Xbox mesh & live web portal.**

- **Live Multi-Theme Web Portal:** [https://skyriekyuo.github.io/SAGA-CT-Ubuntu-iOS/](https://skyriekyuo.github.io/SAGA-CT-Ubuntu-iOS/)
- **Step-by-Step Setup Guide:** [STEP_BY_STEP_GUIDE.md](./STEP_BY_STEP_GUIDE.md)
- **Included UI Themes:** iOS Dark Glass | Sunset Aqua | J.A.R.V.I.S. Spatial | Ubuntu Linux | AquaBlue 3DS

---

[![CI Status](https://github.com)](https://github.com)

# SAGA-CT-Ubuntu-iOS v22.0 — Universal iPhone & Android Dual-Superpower Runtime

Combines **Native Android APK Scaffolding** (`CATEGORY_HOME` launcher, `PackageManager` app grid, `Camera2` hardware controls, and `adb reverse` tunneling) with **Multi-Generation Jailbroken iPhone Support** over native OpenSSH—zero Termux required.

## All-iPhone Compatibility Matrix (`install_ubuntu_ios.sh`)

| iPhone Generation | Apple SoC | Jailbreak Stack | Runtime Mode |
| :--- | :--- | :--- | :--- |
| **iPhone 5s – iPhone X** (incl. **iPhone 7 / 7 Plus / 8 / X**) | A7 – A11 (`checkm8`) | `palera1n` / `checkra1n` + Procursus + OpenSSH | **Full Native Ubuntu 22.04.5 ARM64 `chroot`** (`/dev`, `/proc`, `/sys` mounted) |
| **iPhone XS / XR – iPhone 14 Pro** (iOS 15.0 – 16.6.1) | A12 – A16 | `Dopamine` (Rootless) + Procursus + OpenSSH | **Native Rootless ARM64 CLI & Python Bridge** (`/var/jb`) |
| **iPhone 15 / 16 / 17** (or iOS 17+) | A12 – A19 | Non-jailbroken User-Space | **Host Bridge Mode** (Connects to host `127.0.0.1:8765`) |

## One-Command Deployment

* **Any Compatible iPhone (Auto Wi-Fi Scan + USB `iproxy` Fallback):** `.\ios-ubuntu-core\Deploy-Ubuntu-iOS.ps1`
* **Android Phone (Native APK + ADB Port 8765 Tunnel):** `.\android-adb-core\Connect-Android-ADB.ps1`