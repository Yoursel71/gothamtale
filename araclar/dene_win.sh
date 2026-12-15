#!/bin/bash
# Windows'ta otomatik deneme: dene_win.sh <senaryo> [cikti] [tohum].  BAS=1: pencereli (ekran goruntusu icin)
K="$(cd "$(dirname "$0")/.." && pwd -W)"; C="${2:-$K/cikti}"; mkdir -p "$C"
[ -n "$BAS" ] && M="--audio-driver Dummy --resolution 960x540" || M="--headless"
timeout ${SURE:-280} "$K/.araclar/godot/Godot_v4.8-stable_win64_console.exe" --path "$K/oyun" $M --fixed-fps 60 res://test/test.tscn -- "$1" "$C" ${3:-7} 2>&1 | grep -vE "^Godot|^OpenGL|^$"
