"""Etiketli Undertale efekt videosundan sesleri keser (etiketin degistigi kareye gore) -> oyun/ses/<ad>.wav
Kullanim: efekt_kes.py <etiket.mp4 (360. saniyeden baslar)>   UYARI: telifli; oyun paylasilmadan once degistirilmeli."""
import os,subprocess,sys,array,math
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');A=K+'/sesler/efekt/Z4dPoOSVwQo.m4a';O=K+'/oyun/ses/'
W,H,F=128,96,30
v=subprocess.run(['ffmpeg','-v','error','-i',sys.argv[1],'-vf',f'fps={F},scale={W}:{H},format=gray','-f','rawvideo','-'],capture_output=True).stdout
n=len(v)//(W*H);ust=int(H*.36)*W;fr=[v[i*W*H+ust:(i+1)*W*H] for i in range(n)]
deg=[0]+[i for i in range(1,n) if sum(abs(a-b) for a,b in zip(fr[i],fr[i-1]))>1500]
print(len(deg),'etiket')
R=44100;p=array.array('h',subprocess.run(['ffmpeg','-v','error','-i',A,'-ac','1','-ar',str(R),'-f','s16le','-'],capture_output=True).stdout)
# ad: (etiketin gorundugu an, tepe, en uzun sn)
L={'sec':(485.9,.30,1),'onay':(471.0,.36,1),'geri':(446.85,.30,1),'harf':(496.5,.11,.07),'firlat':(365.0,.50,1),'hasar':(429.5,.62,1),'yut':(443.0,.62,1.2),
 'iyilesme':(423.7,.50,1.2),'mittens':(388.8,.60,1.3),'sah_catla':(378.7,.62,1),'sah_kiril':(380.6,.62,1.5),'sah_birles':(469.0,.55,1.5),'lanet_kir':(416.6,.75,1.5),'bir_sifir':(443.8,.55,2),'vurus':(438.0,.70,1),'yorulma':(371.3,.45,1.2),'fischer_git':(457.0,.45,3)}
for ad,(t,tepe,en) in L.items():
    i=max(d for d in deg if d/F<=t-360+.02);j=min([d for d in deg if d>i]+[n]);a,b=360+i/F-.03,360+j/F-.02
    q=p[int(a*R):int(b*R)];m=max(map(abs,q)) or 1;es=m*.02
    s=next(k for k,x in enumerate(q) if abs(x)>es);e=len(q)-next(k for k,x in enumerate(reversed(q)) if abs(x)>es)
    if ad=='harf':print('   harf baslangiclari',[round(k/R,3) for k in range(0,len(q)-441,441) if max(map(abs,q[k:k+441]))>m*.3][:20])
    q=q[max(0,s-40):min(e+200,s+int(en*R))];nn=len(q)
    q=array.array('h',(int(x/m*tepe*32767*min(1,(nn-k)/220)) for k,x in enumerate(q)))
    subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(R),'-ac','1','-i','-',O+ad+'.wav'],input=q.tobytes(),check=True)
    print(f'{ad:12} {a:.2f}-{b:.2f}  {nn/R:.2f}s  ham tepe {20*math.log10(m/32768):.0f} dB')
