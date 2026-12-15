#!/bin/bash
# Yeni web surumunu siteye (github.com/Yoursel71/gotham-exe, Pages) gonderir. Diger PC'de yrslf kullanicisiyla calistirilir:
#   bash /home/tailnet/gotham-yeni/yayinla.sh "commit mesaji"
set -e
W="${WEB:-$(dirname "$(readlink -f "$0")")/web}"; Y="${YAYIN:-$HOME/gotham-exe/yayin}"; export PATH="$HOME/.local/bin:$PATH"
cd "$Y"; git pull --ff-only
for f in "$W"/index.*; do cp "$f" "./$(basename "$f")"; done; chmod 644 index.*
grep -q 'content="noindex"' index.html || sed -i '0,/<meta charset[^>]*>/s//&\n\t\t<meta name="robots" content="noindex">/' index.html
grep -q 'content="noindex"' index.html || { echo "noindex eklenemedi, durdum"; exit 1; }
grep -q 'Stockfish logo' README.md || printf '\nFish image: the official Stockfish logo (https://stockfishchess.org), GPLv3, modified.\n' >> README.md
git add README.md index.*
if git diff --cached --quiet; then echo "Yeni bir sey yok."; else
git commit -q -m "${1:-Update web build}" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01YSXqUSAGXeBpkWaEBvvgFp"
fi
git push origin main && echo "GONDERILDI: https://yoursel71.github.io/gotham-exe/ (1-2 dakikada guncellenir)"
