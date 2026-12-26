[![CI Status](https://github.com)](https://github.com)

# SAGA-CT-Ubuntu-iOS v19.0 — Dual-Superpower Native Platform

Combines the exclusive capabilities of **Native Android** and **Bootrom-Exploited `checkm8` iPhones (iPhone 5s – X)** under a unified **Ubuntu Linux** control plane (`127.0.0.1:8765`), with zero Termux dependency.

## What Each Platform Executes Best

* **Android Node (`app/` + `android-adb-core/`):** Full `CATEGORY_HOME` iOS-styled launcher (`MainActivity.kt`), arbitrary Android app intent launching (`AndroidBridge.launchApp`), direct `Camera2` hardware torch control, system settings routing, direct `/sdcard` & USB-OTG storage access, and `adb reverse tcp:8765 tcp:8765` tunneling.
* **`checkm8` iPhone Node (`ios-ubuntu-core/` — iPhone 5s through iPhone X, including iPhone 7 Plus):** Unpatchable A7–A11 bootrom root via `palera1n` / `checkra1n`, native kernel filesystem mounts (`/dev`, `/proc`, `/sys`), true ARM64 Ubuntu 22.04.5 `chroot`, and direct `OpenSSH` terminal orchestration over port `22`.
* **Unified Ubuntu Server (`saga_ubuntu_server.py`):** Exposes `/health` and `POST /` routing commands dynamically to `target: "android"` (via `adb shell`), `target: "iphone"` (via `ssh` + `chroot`), or `target: "local"`.