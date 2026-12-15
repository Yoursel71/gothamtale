#!/bin/bash
# Gotham.exe'yi tarayicida acar (yalniz bu bilgisayardan erisilir)
cd "$(dirname "$(readlink -f "$0")")"
curl -s -o /dev/null http://127.0.0.1:8766/ || { setsid nohup python3 -m http.server 8766 --bind 127.0.0.1 --directory web >/dev/null 2>&1 </dev/null & sleep 1; }
xdg-open http://127.0.0.1:8766/
