#!/bin/bash
LOG=/tmp/nvidia-remove.log
echo "=== $(date) ===" >>"$LOG"

systemctl stop nvidia-persistenced 2>&1 >>"$LOG"
systemctl stop nvidia-powerd 2>&1 >>"$LOG"
pkill -x btop 2>&1 >>"$LOG"
pkill -x walker 2>&1 >>"$LOG"
pkill -x 1password 2>&1 >>"$LOG"
sleep 1

for mod in nvidia_drm nvidia_modeset nvidia_uvm nvidia; do
  echo "Unloading $mod..." >>"$LOG"
  if ! modprobe -r "$mod" 2>>"$LOG"; then
    echo "FAILED to unload $mod" >>"$LOG"
    lsof /dev/nvidia* >>"$LOG" 2>&1
    fuser -v /dev/nvidia* >>"$LOG" 2>&1
    exit 1
  fi
done

if lsmod | grep -q '^nvidia '; then
  echo "nvidia module still loaded after sequential unload, aborting" >>"$LOG"
  exit 1
fi

for dev in $(lspci -D -d 10de: | awk '{print $1}'); do
  path="/sys/bus/pci/devices/$dev"
  [ -e "$path/remove" ] && echo 1 >"$path/remove"
done
echo "Done." >>"$LOG"
