"""Duz oyun kesiti: efektsiz, yazisiz. Ham klip parcalari art arda, ses oyundaki seviyelerde.
Muzik oyundaki gibi: kesintisiz surer, sah dusunce bogulur, savasa donunce acilir."""
import sys,subprocess,numpy as np
import promo
from promo import *
def duz(ad,parca,muz):      # parca: [(klip, ilk kare, son kare, bogu mu)], muz: muzigin baslangic saniyesi
    k=Kurgu(ad);k.duz=1;t=0.0;ham=f'{P}/{ad}.rgb'
    with open(ham,'wb') as c:
        for kl,a,b,lp in parca:
            with open(f'{HAM}/{kl}.rgb','rb') as f:
                f.seek(a*960*540*3)
                for _ in range(b-a): c.write(f.read(960*540*3))
            for no,dos,pr,db in bil(kl)['s']:
                if a<=no<b: k.ses(t+(no-a)/FPS,dos,db,pr)
            k.muz.append((t,muz+t,(b-a)/FPS,-2.0 if lp else -3.0,0.01,0.01,650 if lp else None,'muzik_savas.ogg'));t+=(b-a)/FPS
    k.son=int(round(t*FPS));mikser(k,f'{P}/{ad}.wav');c=f'{K}/promo/{ad}.mp4'
    subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','960x540','-r','60','-i',ham,'-i',f'{P}/{ad}.wav','-vf','scale=1920:1080:flags=neighbor:out_color_matrix=bt709:out_range=tv','-c:v','libx264','-preset','slow','-crf','18','-maxrate','20M','-bufsize','40M','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','aac','-b:a','256k','-movflags','+faststart','-shortest',c],check=True)
    os.remove(ham);print('CIKTI',c,round(t,1),'sn',round(os.path.getsize(c)/1e6,1),'MB')
if __name__=='__main__':
    duz('gotham_exe_30sn',[('lzv',470,985,0),('sonatak',62,281,1),('sonatak',1705,2292,0),('sonatak',3891,4370,0)],bolum(192)-(515+219)/FPS)
