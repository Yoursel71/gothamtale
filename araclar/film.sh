#!/bin/bash
# film.sh <cikti.mp4> [tohum] [film|olum]: otomatik oyuncuyla kisa oynanis videosu ceker
cd "$(dirname "$0")/../oyun"; T=$(mktemp -d)
Xvfb :78 -screen 0 1280x720x24 >/dev/null 2>&1 & X=$!; sleep 1
DISPLAY=:78 WAYLAND_DISPLAY= timeout 900 ../.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path . --display-driver x11 --audio-driver Dummy --write-movie $T/f.avi --fixed-fps 60 --resolution 960x540 res://test/test.tscn -- ${3:-film} $T ${2:-3} 2>&1 | grep -E "ERROR|kaydi|olum|durum=|TAKILDI|^ses "
kill $X; ffmpeg -v error -y -i $T/f.avi -c:a aac -b:a 192k -vf scale=1920:1080:flags=neighbor -c:v libx264 -crf 20 -preset fast -pix_fmt yuv420p "$1"; rm -r $T
