"""Tek parca, kesintisiz oyun klibi: oyun/test/klip.gd kaydini (ham kare + ses kayitlari) mp4 yapar. numpy gerekmez.
python3 araclar/promo_tek.py <ham klasoru> <klip adi> <cikti.mp4> [ilk kare] [son kare]
Muzik oyundaki gibi kurulur: savas muzigi bastan beri kac karedir caliyorsa oradan, dongu PATLAMA'ya doner;
oyunun bogaz suzgeci (olumde 260 Hz) ve muzik sesi her karede kayittan okunur. Efektler kaydedildikleri karede, kendi perde ve seviyeleriyle."""
import sys, os, math, array, subprocess, struct
KOK = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
SES = KOK + '/oyun/ses/'
FPS, SR, PATLAMA = 60, 48000, 1.26
HAM, AD, CIKTI = sys.argv[1], sys.argv[2], sys.argv[3]

def coz(dos, af=None):      # ses dosyasi -> stereo float listesi (sol, sag ayri)
    g = ['ffmpeg', '-v', 'error', '-i', SES + dos] + (['-af', af] if af else []) + ['-ac', '2', '-ar', str(SR), '-f', 's16le', '-']
    b = subprocess.run(g, capture_output=True, check=True).stdout
    a = array.array('h'); a.frombytes(b); return a

kare, sesler = {}, []
for l in open(f'{HAM}/{AD}.txt'):
    q = l.split()
    if q[0] == 'M': kare[int(q[1])] = (int(q[2]), float(q[3]), float(q[4]), int(q[5]))
    elif q[0] == 'S': sesler.append((int(q[1]), q[2], float(q[3]), float(q[4])))
ilk = int(sys.argv[4]) if len(sys.argv) > 4 else 0
son = int(sys.argv[5]) if len(sys.argv) > 5 else max(kare) + 1
N = (son - ilk) * SR // FPS
L = [0.0] * N; R = [0.0] * N

# --- efektler
onb = {}
for no, dos, pr, db in sesler:
    if not ilk <= no < son: continue
    k = (dos, round(pr, 3))
    if k not in onb: onb[k] = coz(dos, None if abs(pr - 1) < 0.004 else f'asetrate={int(SR * pr)},aresample={SR}')
    x = onb[k]; g = 10 ** (db / 20) / 32768.0; i0 = (no - ilk) * SR // FPS
    for j in range(0, min(len(x) // 2, N - i0)):
        L[i0 + j] += x[2 * j] * g; R[i0 + j] += x[2 * j + 1] * g

# --- muzik: acik ve bogulmus iki hali, karedeki suzgece gore karisir
acik = coz('muzik_savas.ogg'); bog = coz('muzik_savas.ogg', 'lowpass=f=260,lowpass=f=260')
uz = len(acik) // 2; dong0 = int(PATLAMA * SR)
for f in range(ilk, son):
    mk, kes, vol, cal = kare.get(f, kare[max(k for k in kare if k <= f)] if any(k <= f for k in kare) else (-1, 20000.0, -3.0, 0))
    if not cal or mk < 0: continue
    w = min(1.0, max(0.0, math.log(20000.0 / kes) / math.log(20000.0 / 260.0)))      # 0 acik, 1 tam bogulmus
    g = 10 ** (vol / 20) / 32768.0
    p = dong0 + mk * SR // FPS
    i0 = (f - ilk) * SR // FPS
    for j in range(SR // FPS):
        q = p + j
        if q >= uz: q = dong0 + (q - dong0) % (uz - dong0)
        a = (acik[2 * q] * (1 - w) + bog[2 * q] * w) * g; b = (acik[2 * q + 1] * (1 - w) + bog[2 * q + 1] * w) * g
        if i0 + j < N: L[i0 + j] += a; R[i0 + j] += b

# --- yaz, oyundaki oranlarla birlikte -14 LUFS'a getir
tmp = f'{HAM}/{AD}_mix'
with open(tmp + '.f32', 'wb') as c:
    c.write(struct.pack(f'<{2 * N}f', *[v for ab in zip(L, R) for v in ab]))
r = subprocess.run(['ffmpeg', '-hide_banner', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', tmp + '.f32', '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr
I = float(r[r.rindex('I:') + 2:].split()[0]); gain = -14.0 - I
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', tmp + '.f32', '-af', f'volume={gain}dB,alimiter=limit=0.89:attack=2:release=60:level=false', tmp + '.wav'], check=True)
os.remove(tmp + '.f32')
# --- goruntu: ham kareler, 1080p'ye piksel piksel
B = 960 * 540 * 3
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '960x540', '-r', str(FPS), '-ss', str(ilk / FPS), '-i', f'{HAM}/{AD}.rgb', '-i', tmp + '.wav',
                '-frames:v', str(son - ilk), '-vf', 'scale=1920:1080:flags=neighbor:out_color_matrix=bt709:out_range=tv', '-c:v', 'libx264', '-preset', 'slow', '-crf', '18', '-maxrate', '20M', '-bufsize', '40M',
                '-pix_fmt', 'yuv420p', '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', '-shortest', CIKTI], check=True)
print('CIKTI', CIKTI, round((son - ilk) / FPS, 2), 'sn', round(os.path.getsize(CIKTI) / 1e6, 1), 'MB', 'kazanc', round(gain, 1), 'dB')
