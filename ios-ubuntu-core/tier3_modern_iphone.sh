#!/bin/bash
set -e
HOST_PC_IP=$1
HOST_PC_USER=$2
if [ -z "$HOST_PC_IP" ] || [ -z "$HOST_PC_USER" ]; then
  echo "Usage: bash tier3_modern_iphone.sh <WINDOWS_PC_IP> <WINDOWS_USERNAME>"
  exit 1
fi
sudo apt-get update -qq && sudo apt-get install -y -qq openssh-server python3 curl
sudo service ssh start
echo "[ACTIVE] Opening Reverse-SSH Tunnel to Windows Control Plane ($HOST_PC_IP:2223)..."
ssh -o StrictHostKeyChecking=no -N -R 2223:127.0.0.1:22 "$HOST_PC_USER@$HOST_PC_IP"