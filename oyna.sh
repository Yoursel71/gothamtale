#!/bin/bash
# Gotham.exe'yi baslatir
cd "$(dirname "$(readlink -f "$0")")" && exec ./.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path oyun
