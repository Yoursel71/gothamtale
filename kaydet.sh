#!/bin/bash
# Oyunu ekranda acar ve oynarken kaydeder. Oyun kapaninca video promo/ klasorune cikar.
cd "$(dirname "$(readlink -f "$0")")"; A=$(date +%Y%m%d_%H%M%S); T=$PWD/.araclar/kayit_$A; mkdir -p "$T" promo
./.araclar/godot/Godot_v4.8-stable_linux.x86_64 --path oyun $GE_EK res://test/kayit.tscn -- "$T" > "$T/log.txt" 2>&1
timeout 60 bash -c "while pgrep -f '$T/g.mkv' >/dev/null; do sleep 0.5; done"
grep -E "KAYIT|ERROR" "$T/log.txt"; HZ=$(grep -oP 'hz=\K\d+' "$T/log.txt")
ffmpeg -v error -y -i "$T/g.mkv" -f f32le -ar "${HZ:-44100}" -ac 2 -i "$T/s.raw" -vf scale=1920:1080:flags=neighbor -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p -c:a aac -b:a 256k -movflags +faststart "promo/gotham_$A.mp4" && rm -r "$T" && echo "VIDEO promo/gotham_$A.mp4"
