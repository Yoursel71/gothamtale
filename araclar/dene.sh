#!/bin/bash
# dene.sh <tam|giris|kac> <cikti> [tohum]: oyunu gorunmez ekranda otomatik oynatir
cd "$(dirname "$0")/../oyun"; mkdir -p "$2"
Xvfb :77 -screen 0 1280x720x24 >/dev/null 2>&1 & X=$!; sleep 1
DISPLAY=:77 WAYLAND_DISPLAY= timeout ${SURE:-110} ../.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path . --display-driver x11 --audio-driver Dummy --fixed-fps 60 --resolution 960x540 res://test/test.tscn -- "$@" 2>&1 | grep -vE "^Godot|^OpenGL|^$"
kill $X
