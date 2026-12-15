# Muzigi ikiye ayirir: sakin dongu (menu) + ana muzik (duraklama, patlama, dongu)
import subprocess,array,os,tempfile
K=os.path.dirname(os.path.abspath(__file__))+'/../';F=K+'kaynak/muzik/savas_orijinal.mov';C=K+'oyun/ses/';SR=44100
raw=subprocess.run(['ffmpeg','-v','error','-i',F,'-vn','-ac','2','-ar',str(SR),'-f','s16le','-'],capture_output=True).stdout
a=array.array('h',raw);N=len(a)//2
m=[(a[2*i]+a[2*i+1])/2 for i in range(N)]
def benzer(p,q,n,adim):      # normalize capraz korelasyon
    s=x2=y2=0.0
    for i in range(0,n,adim):
        x=m[p+i];y=m[q+i];s+=x*y;x2+=x*x;y2+=y*y
    return s/((x2*y2)**.5+1e-9)
def ara(p,q,yari,n):
    en=max(range(-yari,yari+1,4),key=lambda d:benzer(p,q+d,n,7))
    en=max(range(en-5,en+6),key=lambda d:benzer(p,q+d,n,3))
    return q+en,benzer(p,q+en,n,3)
def patlama(t0,t1):          # sessizlikten sonra ilk guclu ses
    for i in range(int(t0*SR),int(t1*SR),32):
        if sum(abs(x) for x in m[i:i+64])/64>2500: return i
# 1) sakin kisim: kalibin tam suresi
b=max(range(int(1.22*SR),int(1.40*SR),16),key=lambda i:sum(abs(x) for x in m[i:i+400])-sum(abs(x) for x in m[i-400:i]))-60
# 2) ana muzik: iki patlama arasi
p=patlama(10.0,10.4);print('patlama1 %.4f'%(p/SR))
q,k2=ara(p,int((p/SR+156.9)*SR),22050,int(0.8*SR));print('patlama2 %.4f benzerlik %.3f'%(q/SR,k2))
L=round(3*(q-p)/124)        # iki patlama arasi tam 124 kalip: sakin dongu = 3 kalip
print('sakin: bas %.4f sure %.4f kalip %.5f'%(b/SR,L/SR,(q-p)/124/SR))
def yaz(ad,bas,son,dikis,donus):
    o=array.array('h',a[2*bas:2*son]);n=len(o)//2;g=int(dikis*SR)
    for i in range(g):       # son kismi, donulecek yerin oncesine yumusakca bagla
        w=i/g;j=n-g+i;h=donus-g+i
        for c in (0,1): o[2*j+c]=int(o[2*j+c]*(1-w)+a[2*h+c]*w)
    subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','6',C+ad],input=o.tobytes(),check=True)
GIRIS=1.26                  # kutunun acilma suresi: patlama kutu oturunca gelir
yaz('muzik_sakin.ogg',b,b+L,.012,b)
yaz('muzik_savas.ogg',p-int(GIRIS*SR),q,.005,p)
