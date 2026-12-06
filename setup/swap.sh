#!/usr/bin/env bash
set -euo pipefail
apt update
apt install util-linux -y

echo need to run as "su -l" or sudo
SWAPFILE="/swapfile"
SWAPSIZE="12G"

if [[ $EUID -ne 0 ]]; then
  echo "Error: Run this script as root (e.g., sudo $0)" >&2
  exit 1
fi

if swapon --show=NAME --noheadings | grep -qx "$SWAPFILE"; then
  echo "$SWAPFILE is already active."
  exit 0
fi

# Allocate 12GB (fallocate is fast; dd serves as a fallback for unsupported filesystems)
if ! fallocate -l "$SWAPSIZE" "$SWAPFILE" 2>/dev/null; then
  dd if=/dev/zero of="$SWAPFILE" bs=1M count=12288 status=progress
fi

# Secure permissions and format as swap
chmod 600 "$SWAPFILE"
mkswap "$SWAPFILE"
swapon "$SWAPFILE"

# Add to /etc/fstab if not already configured
if ! grep -qE "^[[:space:]]*${SWAPFILE}[[:space:]]" /etc/fstab; then
  cp /etc/fstab /etc/fstab.bak
  echo "$SWAPFILE none swap sw 0 0" >> /etc/fstab
fi

echo "Swap enabled successfully:"
swapon --show
free -h
