#!/bin/sh
set -e

MODEL=$(uname -m)
IOS_VER=$(sw_vers -productVersion 2>/dev/null || echo "unknown")
echo "=== SAGA-CT v22.0 UNIVERSAL IPHONE HARDWARE PROBE ==="
echo "Detected Hardware: $MODEL | iOS Version: $IOS_VER"

if [ -d "/var/jb" ]; then
    JB_PREFIX="/var/jb"
    JB_MODE="rootless"
else
    JB_PREFIX=""
    JB_MODE="rootful"
fi

export PATH="$JB_PREFIX/usr/bin:$JB_PREFIX/bin:$JB_PREFIX/usr/sbin:$JB_PREFIX/sbin:/usr/bin:/bin:/usr/sbin:/sbin"

# Determine tier by Apple board identifier
TIER="unsupported"
case "$MODEL" in
    iPhone6,*|iPhone7,*|iPhone8,*|iPhone9,*|iPhone10,*)
        TIER="checkm8_full_chroot"
        ;;
    iPhone11,*|iPhone12,*|iPhone13,*|iPhone14,*|iPhone15,*)
        TIER="dopamine_rootless_native"
        ;;
esac

echo "Assigned Runtime Tier: $TIER ($JB_MODE)"

apt-get update -y || true
apt-get install -y curl tar gzip wget python3 coreutils grep sed || true

if [ "$TIER" = "checkm8_full_chroot" ]; then
    UBUNTU_DIR="/var/mobile/ubuntu-arm64"
    ROOTFS_TAR="ubuntu-base-22.04.5-base-arm64.tar.gz"
    ROOTFS_URL="https://ubuntu.com"

    mkdir -p "$UBUNTU_DIR"
    cd "$UBUNTU_DIR"
    if [ ! -f "$ROOTFS_TAR" ]; then
        echo "Downloading Ubuntu 22.04.5 ARM64 rootfs..."
        curl -L -o "$ROOTFS_TAR" "$ROOTFS_URL"
        tar -xzf "$ROOTFS_TAR"
    fi

    printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > "$UBUNTU_DIR/etc/resolv.conf"
    mount -t devfs devfs "$UBUNTU_DIR/dev" 2>/dev/null || true
    mount -t proc proc "$UBUNTU_DIR/proc" 2>/dev/null || true
    mount -t sysfs sysfs "$UBUNTU_DIR/sys" 2>/dev/null || true

    cp -f /var/mobile/saga_ubuntu_server.py "$UBUNTU_DIR/root/saga_ubuntu_server.py" 2>/dev/null || true

    cat << 'EOF' > "$UBUNTU_DIR/root/boot_saga.sh"
#!/bin/bash
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
if [ -f /root/saga_ubuntu_server.py ]; then
    pkill -f saga_ubuntu_server.py || true
    nohup python3 /root/saga_ubuntu_server.py > /root/saga_ios.log 2>&1 &
    echo "[ONLINE] Full Ubuntu 22.04.5 ARM64 Chroot Server on 127.0.0.1:8765 (PID: $!)"
else
    echo "[READY] Ubuntu 22.04.5 ARM64 Chroot Shell Active"
fi
EOF
    chmod +x "$UBUNTU_DIR/root/boot_saga.sh"
    chroot "$UBUNTU_DIR" /bin/bash /root/boot_saga.sh

elif [ "$TIER" = "dopamine_rootless_native" ]; then
    echo "Configuring native Procursus ARM64 runtime for A12-A16 rootless iPhone..."
    mkdir -p /var/mobile/saga-native
    cp -f /var/mobile/saga_ubuntu_server.py /var/mobile/saga-native/saga_ubuntu_server.py 2>/dev/null || true
    if [ -f /var/mobile/saga-native/saga_ubuntu_server.py ]; then
        pkill -f saga_ubuntu_server.py || true
        nohup python3 /var/mobile/saga-native/saga_ubuntu_server.py > /var/mobile/saga-native/saga.log 2>&1 &
        echo "[ONLINE] Native Rootless ARM64 Bridge Server on 127.0.0.1:8765 (PID: $!)"
    fi
else
    echo "[NOTICE] $MODEL (iOS $IOS_VER) uses user-space sandbox mode (no bootrom/kernel root)."
fi