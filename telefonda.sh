#!/bin/bash
# Oyunu Tailscale'deki telefona acar.  Ev agindan: telefonda.sh wifi   Kapatmak: telefonda.sh kapat
cd "$(dirname "$(readlink -f "$0")")"
D=.araclar/telefon; mkdir -p $D; chmod 700 $D
if [ -f $D/pid ] && grep -qa telefon_sunucu "/proc/$(cat $D/pid)/cmdline" 2>/dev/null; then kill "$(cat $D/pid)"; sleep 0.5; fi
rm -f $D/pid
[ "$1" = kapat ] && { echo "Kapandi."; exit; }
if [ "$1" = wifi ]; then IP=$(ip -4 route get 192.168.1.1 | grep -oP 'src \K\S+'); else IP=$(tailscale ip -4); fi
[ -n "$IP" ] || { echo "Tailscale acik degil."; exit 1; }
[ "$(cat $D/ip 2>/dev/null)" = "$IP" ] || { openssl req -x509 -newkey rsa:2048 -nodes -days 90 -subj "/CN=gotham-exe" -addext "subjectAltName=IP:$IP" -keyout $D/anahtar.pem -out $D/sertifika.pem 2>/dev/null; chmod 600 $D/anahtar.pem; echo "$IP" > $D/ip; }
setsid nohup python3 araclar/telefon_sunucu.py "$IP" 8767 web $D/sertifika.pem $D/anahtar.pem >$D/hata.txt 2>&1 </dev/null &
echo $! > $D/pid; sleep 1
echo "https://$IP:8767/"; qrencode -t ANSIUTF8 "https://$IP:8767/"
