"""Efekt paketini sessizliklere gore boler, her parcanin suresini ve tinisini yazar."""
import subprocess,sys,numpy as np
R=22050
p=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',sys.argv[1],'-ac','1','-ar',str(R),'-f','s16le','-'],capture_output=True).stdout,np.int16)/32768
h=R//100;n=len(p)//h;e=np.abs(p[:n*h]).reshape(n,h).max(1);a=e>.012;i=0
while i<n:
    if not a[i]:i+=1;continue
    j=i;s=0
    while j<n and s<12:
        s=0 if a[j] else s+1;j+=1
    q=p[i*h:(j-s)*h]
    if len(q)>R*.03:
        def c(x):
            f=np.abs(np.fft.rfft(x*np.hanning(len(x))));k=np.fft.rfftfreq(len(x),1/R);return (f*k).sum()/(f.sum()+1e-9)
        y=len(q)//2;f=np.abs(np.fft.rfft(q*np.hanning(len(q))))
        duz=np.exp(np.log(f+1e-9).mean())/(f.mean()+1e-9)
        print(f'{i/100:.2f} {len(q)/R:.2f}s tepe {abs(q).max():.2f} tini {c(q[:y]):.0f}>{c(q[y:]):.0f} gurultu {duz:.2f}')
    i=j
