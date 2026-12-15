#!/bin/bash
# promo.sh <cikti.mp4> [tohum]: oyunu bastan sona kayipsiz kaydeder, 1080p60 videoya cevirir
C=$(realpath -m "$1"); cd "$(dirname "$0")/../oyun"; T=../.araclar/promo_$2; rm -rf $T; mkdir -p $T; T=$(realpath $T)
Xvfb :7${2:-4} -screen 0 1280x720x24 >/dev/null 2>&1 & X=$!; sleep 1
DISPLAY=:7${2:-4} WAYLAND_DISPLAY= timeout 2400 ../.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path . --display-driver x11 --audio-driver Dummy --write-movie $T/f.png --fixed-fps 60 --resolution 960x540 res://test/test.tscn -- ${SEN:-promo} $T ${2:-4} > $T/log.txt 2>&1
kill $X; ls $T | head -2; grep -E "ERROR|durum=|saldiri|KAYBETTI|TAKILDI|kaydi" $T/log.txt | grep -v "still in use"
ffmpeg -v error -y -framerate 60 -i $T/f%08d.png -i $T/f.wav -vf scale=1920:1080:flags=neighbor -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p -color_range tv -c:a aac -b:a 256k -movflags +faststart -shortest "$C" && rm -f $T/f*.png
