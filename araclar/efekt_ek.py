"""Eksik efektleri ayni Undertale paketinden (sesler/efekt/Z4dPoOSVwQo.m4a) keser -> oyun/ses/<ad>.wav
Anlar efekt_listele.py ciktisindan secildi.  UYARI: telifli; efekt_kes.py'deki not burada da gecerli."""
import os, subprocess, wave
import numpy as np
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
R = 44100
p = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', K + '/sesler/efekt/Z4dPoOSVwQo.m4a', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, np.int16) / 32768
kes = lambda t, s: p[int((t - .01) * R):int((t + s + .03) * R)].copy()
def oku(ad):
    w = wave.open(f'{K}/oyun/ses/{ad}.wav'); return np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768
def yaz(ad, q, tepe):
    q = q / (abs(q).max() or 1) * tepe; n = min(220, len(q) // 4)
    q[:n] *= np.linspace(0, 1, n); q[-n:] *= np.linspace(1, 0, n)
    w = wave.open(f'{K}/oyun/ses/{ad}.wav', 'wb'); w.setparams((1, 2, R, 0, 'NONE', '')); w.writeframes((q * 32767).astype('<i2').tobytes()); w.close()
    print(f'{ad:12} {len(q) / R:.2f}s')
tak = kes(456.38, .20); cift = np.zeros(int(.13 * R) + len(tak)); cift[:len(tak)] += tak; cift[-len(tak):] += tak * .85
yaz('iska', kes(467.49, .37), .40)
yaz('rok', cift, .50)                              # iki tas: sah, sonra kale
yaz('kutu_ac', kes(465.15, .42), .34)
yaz('kutu_kapa', kes(465.15, .42)[::-1], .34)      # ayni ses tersten
yaz('fischer_gel', oku('fischer_git')[::-1].copy(), .45)
yaz('siyir', kes(494.09, .07), .20)
yaz('motor_ac', kes(485.30, .74), .45)
