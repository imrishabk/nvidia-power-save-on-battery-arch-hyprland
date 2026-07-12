#!/bin/bash
echo 1 >/sys/bus/pci/rescan
sleep 1
modprobe nvidia
modprobe nvidia_modeset
modprobe nvidia_uvm
#modprobe nvidia_drm
