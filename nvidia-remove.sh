#!/bin/bash
# Unbind nvidia driver first (if loaded) so the PCI remove doesn't hang
systemctl stop nvidia-persistenced 2>/dev/null

fuser -k /dev/nvidia* 2>/dev/null
sleep 1

modprobe -r nvidia_drm nvidia_modeset nvidia_uvm nvidia 2>/dev/null

if lsmod | grep -q '^nvidia '; then
  echo "nvidia module still loaded, aborting PCI remove to avoid corruption" >&2
  exit 1
fi

for dev in $(lspci -D -d 10de: | awk '{print $1}'); do
  path="/sys/bus/pci/devices/$dev"
  [ -e "$path/remove" ] && echo 1 >"$path/remove"
done
