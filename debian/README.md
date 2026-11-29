# Debian Packaging for Pi-AAMPS

This directory contains package metadata for building `.deb` packages targeting Debian, Raspberry Pi OS (Raspbian), and Ubuntu.

## Files
- `control`: Package description, dependency declarations (`mpv`, `ffmpeg`, `alsa-utils`, `bluez`, etc.), and maintainer info.

## Building the Package
From the repository root, run:
```bash
sudo bash build_deb.sh
```
This script populates `/opt/pi-aamps/`, installs `pi-aamps.service`, and builds `pi-aamps_<version>_all.deb`.
