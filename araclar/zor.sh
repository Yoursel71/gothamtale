#!/bin/bash
# zor.sh [tohumlar]: her turda otomatik oyuncu kac kez vuruluyor (1..7, son atak)
cd "$(dirname "$0")/../oyun"
for s in ${@:-1 2 3 4 5 6 7 8}; do (timeout 280 ../.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path . --headless --fixed-fps 60 res://test/test.tscn -- zor /tmp $s 2>&1 | grep -E "VURUS|SCRIPT|Parse|at: .*betik" | sed "s/^/[$s] /" | head -5) & done; wait
