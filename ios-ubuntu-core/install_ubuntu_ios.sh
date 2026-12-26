#!/bin/sh
set -e

MODEL=$(uname -m)
echo "=== APPLE BOOTROM CHECK: $MODEL ==="
case "$MODEL" in
    iPhone6,*|iPhone7,*|iPhone8,*|iPhone9,*|iPhone10,*)
        echo "[VERIFIED] Hardware-exploitable checkm8 iPhone (A7-A11) confirmed."
        ;;
    *)
        echo "[WARNING] $MODEL is outside the A7-A11 checkm8 matrix (iPhone 5s - iPhone X)."
        ;;
esac

if [ -d "/var/jb" ]; then
    JB_PREFIX="/var/jb"
else
    JB_PREFIX=""
fi

export PATH="$JB_PREFIX/usr/bin:$JB_PREFIX/bin:$JB_PREFIX/usr/sbin:$JB_PREFIX/sbin:/usr/bin:/bin:/usr/sbin:/sbin"
UBUNTU_DIR="/var/mobile/ubuntu-arm64"
ROOTFS_TAR="ubuntu-base-22.04.5-base-arm64.tar.gz"
ROOTFS_URL="https://ubuntu.com"

apt-get update -y || true
apt-get install -y curl tar gzip wget python3 coreutils grep sed || true

mkdir -p "$UBUNTU_DIR"
cd "$UBUNTU_DIR"
if [ ! -f "$ROOTFS_TAR" ]; then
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
    echo "SAGA-CT Native Ubuntu 22.04.5 ARM64 Live on 127.0.0.1:8765 (PID: $!)"
else
    echo "Ubuntu 22.04.5 ARM64 Shell Active"
fi
EOF
chmod +x "$UBUNTU_DIR/root/boot_saga.sh"

chroot "$UBUNTU_DIR" /bin/bash /root/boot_saga.sh