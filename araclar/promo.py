"""Dikey (9:16) tanitim videolari: oyun/test/klip.gd kayitlarini vurusa oturtur. Cizim: oyun/test/kurgu.gd, ses: burada.
python araclar/promo.py <video adi> [bak 120,300,...]   bak: yalniz o kareleri png cikarir
Ham klipler .araclar/promo/ham (klip.sh uretir, gitignore), cikti promo/ klasorune."""
import os,sys,json,math,subprocess
import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.signal import butter,sosfilt
K=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')).replace('\\','/');P=K+'/.araclar/promo';HAM=P+'/ham';SES=K+'/oyun/ses/'
FPS=60;SR=48000;W,H=1080,1920
VUR=60/94.96;PAT=1.26                      # muzik: bir vurus, sert giris. Bolumler 32 vurus: PAT+32n*VUR
def bolum(n): return PAT+n*VUR            # n. vurusun muzikteki yeri
SARI='ffe846';BEYAZ='f4e6e4';KIZIL='ff3c28';CAM='5cebbd';PEMBE='ffa5c8';TURUNCU='ff821e'
_bil={}
def bil(ad):
    if ad in _bil: return _bil[ad]
    iz={c:[] for c in 'LFKST'};s=[];b=(960,540);can=[]
    for l in open(f'{HAM}/{ad}.txt',encoding='utf-8'):
        q=l.split()
        if q[0]=='B': b=(int(q[1]),int(q[2]))
        elif q[0]=='S': s.append((int(q[1]),q[2],float(q[3]),float(q[4])))
        elif q[0]=='K':
            can.append(int(q[4]))
            for i,c in enumerate('LFKST'): iz[c].append((float(q[6+i*3]),float(q[7+i*3])))
    d={'b':b,'s':s,'can':can}
    for c in iz: d[c]=np.array(iz[c])
    _bil[ad]=d;return d
_yum={}
def iz(ad,c,yum):
    a=(ad,c,yum)
    if a not in _yum: _yum[a]=gaussian_filter1d(bil(ad)[c],yum,axis=0,mode='nearest') if yum else bil(ad)[c]
    return _yum[a]
def yumusat(o): o=min(max(o,0),1);return o*o*(3-2*o)
class Kurgu:
    def __init__(s,ad): s.ad=ad;s.ops=[];s.ol=[];s.muz=[];s.sars_l=[];s.vurus=[];s.son=0
    def _f(s,t): return int(round(t*FPS))
    def op(s,f,z,o): s.ops.append((f,z,len(s.ops),o));s.son=max(s.son,f+1)
    # --- goruntu
    def klip(s,b,e,ad,k0,kat,hiz=1.0,zemin=1.0,ses=0.0,levy=False,vur=1.0,z=0,harf=True):
        d=bil(ad);fb,fe=s._f(b),s._f(e);bw,bh=d['b'];n=len(d['can'])
        for f in range(fb,fe):
            t=(f-fb)/FPS;no=min(int(k0+(f-fb)*hiz),n-1);o=(f-fb)/max(1,fe-fb-1)
            if zemin:
                w=bh*W/H*0.8;x=d['L'][no][0]*0.35+480*0.65;s.op(f,z,{'t':'k','ad':ad,'no':no,'h':[0,0,W,H],'s':[(x-w/2)/bw,0.1,w/bw,0.8],'bulan':0.035,'gain':0.55*zemin})
            for q in kat:
                h=q['h'];en=q['en']+(q.get('en2',q['en'])-q['en'])*yumusat(o);en*=1-0.10*vur*math.exp(-t*9)-s._nab(f)*0.022;he=en*h[3]/h[2]
                m=q['m'];c=iz(ad,m,q.get('yum',10))[no] if isinstance(m,str) else np.array(m,float)
                if 'm2' in q: c=c+(np.array(q['m2'],float)-c)*yumusat(o*q.get('mh',1.0))
                of=q.get('of',(0,0));x,y=c[0]+of[0],c[1]+of[1]
                if en<=bw: x=min(max(x,en/2),bw-en/2)
                if he<=bh: y=min(max(y,he/2),bh-he/2)
                g={'t':'k','ad':ad,'no':no,'h':list(h),'s':[(x-en/2)/bw,(y-he/2)/bh,en/bw,he/bh],'gain':q.get('gain',1.45),'yirt':q.get('yirt',1.0),'ab':0.006*vur*math.exp(-t*11),'sar':1}
                for a in ('al','kz','gri'): 
                    if a in q: g[a]=q[a]
                s.op(f,z+1,g)
        if ses is not None:
            for no,dos,pr,db in d['s']:
                if k0<=no<k0+(fe-fb)*hiz and (levy or 'levy' not in dos) and (harf or dos!='harf.wav'): s.ses(b+(no-k0)/hiz/FPS,dos,db+ses-(5 if dos=='harf.wav' else 0),pr)
    def _nab(s,f):
        for b,e in s.vurus:
            if b<=f/FPS<e: return math.exp(-(((f/FPS-b+0.004)/VUR)%1.0)*VUR*9)
        return 0.0
    def yazi(s,b,e,m,y,boy,renk=BEYAZ,x=540,kutu=0,jit=1.3,pat=0.35,n=None,daktilo=0,z=50,al=1.0,sol=0,ses=None,kr=None,buyu=0.0,sil=0.0):
        fb,fe=s._f(b),s._f(e);n=(sum(map(ord,m))%97) if n is None else n
        boy=min(boy,(880 if kutu else 960)/(0.44*max(len(q) for q in m.split('\n'))))      # kenardan tasmasin
        pat=min(pat,max(0.06,1060/(0.44*boy*max(len(q) for q in m.split('\n')))-1))
        for f in range(fb,fe):
            t=(f-fb)/FPS;o={'t':'y','m':m,'x':x,'y':y,'b':boy,'r':renk,'n':n,'j':jit,'sc':round(1+pat*math.exp(-t*16)+buyu*t,4),'sar':0.6}
            if al!=1.0 or sil: o['al']=al*(min(1.0,(fe-f)/FPS/sil) if sil else 1.0)
            if kutu: o['kutu']=1
            if kr: o['kr']=kr
            if sol: o['sol']=1
            if daktilo: o['har']=int(t*daktilo)+1
            s.op(f,z,o)
        if daktilo:
            for i in range(0,len(m),2):
                if m[i] not in ' \n' and b+i/daktilo<e: s.ses(b+i/daktilo,'harf.wav',-7,0.8 if ses is None else ses)
    def levy(s,b,e,x,y,sc,sc2=None,z=10,**k):
        fb,fe=s._f(b),s._f(e)
        for f in range(fb,fe):
            o=(f-fb)/max(1,fe-fb-1);t=(f-fb)/FPS;q=(sc+((sc2 or sc)-sc)*o)*(1+0.25*math.exp(-t*14)*k.get('pat',1));s.op(f,z,{'t':'L','x':x,'y':y,'sc':q,'sar':1,**{a:v for a,v in k.items() if a!='pat'}})
    def balik(s,b,e,x,y,sc,sc2=None,x2=None,y2=None,us=1.0,z=10,**k):
        fb,fe=s._f(b),s._f(e)
        for f in range(fb,fe):
            o=((f-fb)/max(1,fe-fb-1))**us;s.op(f,z,{'t':'F','x':x+((x2 if x2 is not None else x)-x)*o,'y':y+((y2 if y2 is not None else y)-y)*o,'sc':sc*((sc2 or sc)/sc)**o,'sar':1,**k})
    def resim(s,b,e,ad,x,y,sc,r='ffffff',z=40,pat=0.4,**k):
        for f in range(s._f(b),s._f(e)): s.op(f,z,{'t':'s','ad':ad,'x':x,'y':y,'sc':sc*(1+pat*math.exp(-(f-s._f(b))/FPS*14)),'r':r,'sar':1,**k})
    def flas(s,t,r='ffffff',g=0.9,h=9.0,z=90):
        for f in range(s._f(t),s._f(t)+40):
            a=g*math.exp(-(f-s._f(t))/FPS*h)
            if a>0.01: s.op(f,z,{'t':'r','h':[0,0,W,H],'r':r,'al':a})
    def dolu(s,b,e,r='000000',al=1.0,al2=None,z=-5):
        fb,fe=s._f(b),s._f(e)
        for f in range(fb,fe): s.op(f,z,{'t':'r','h':[0,0,W,H],'r':r,'al':al+((al if al2 is None else al2)-al)*(f-fb)/max(1,fe-fb-1)})
    def sars(s,t,g=1.0,h=7.0): s.sars_l.append((t,g,h))
    # --- ses
    def ses(s,t,dos,db=0.0,pr=1.0,bas=0.0,sure=None): s.ol.append((t,dos,db,pr,bas,sure))
    def soz(s,t,dos,db=4.0,bas=0.0,sure=None): s.ol.append((t,dos+'.ogg',db,1.0,bas,sure))
    def muzik(s,t,kay,sure,db=-4.0,bas=0.004,son=0.02,lp=None,nab=True,dos='muzik_savas.ogg'):
        s.muz.append((t,kay,sure,db,bas,son,lp,dos))
        if nab: s.vurus.append((t,t+sure))
    def yaz(s):
        rs=np.random.RandomState(3);n=s.son;kk=[[] for _ in range(n)]
        for f,z,i,o in sorted(s.ops,key=lambda q:(q[0],q[1],q[2])): kk[f].append(o)
        for f in range(n):
            g=sum(a*math.exp(-(f/FPS-t)*h) for t,a,h in s.sars_l if 0<=f/FPS-t<1.5);dx,dy=rs.uniform(-1,1,2)*g*34
            for o in kk[f]:
                c=o.pop('sar',0)
                if c and g>0.02:
                    if o['t']=='k': o['h']=[o['h'][0]+dx*c,o['h'][1]+dy*c]+o['h'][2:]
                    else: o['x']+=dx*c;o['y']+=dy*c
        return kk
_dos={}
def oku(dos):
    if dos not in _dos: _dos[dos]=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',SES+dos,'-ac','2','-ar',str(SR),'-f','f32le','-'],capture_output=True,check=True).stdout,np.float32).reshape(-1,2)
    return _dos[dos]
def mikser(k,yol):
    N=int((k.son/FPS)*SR);ana=np.zeros((N,2),np.float32);soz=np.zeros((N,2),np.float32);muz=np.zeros((N,2),np.float32)
    def koy(h,t,x,g):
        i=int(round(t*SR))
        if i<0: x=x[-i:];i=0
        if i>=N: return
        x=x[:N-i];h[i:i+len(x)]+=x*g
    for t,kay,sure,db,bas,son,lp,dos in k.muz:
        x=oku(dos)[int(kay*SR):int((kay+sure)*SR)].copy();m=len(x);e=np.ones(m,np.float32);a,b=max(1,int(bas*SR)),max(1,int(son*SR));e[:a]=np.linspace(0,1,a);e[-b:]*=np.linspace(1,0,b)
        if lp: x=sosfilt(butter(4,lp,fs=SR,output='sos'),x,axis=0).astype(np.float32)
        koy(muz,t,x*e[:,None],10**(db/20))
    for t,dos,db,pr,bas,sure in k.ol:
        x=oku(dos)
        if bas or sure: x=x[int(bas*SR):int((bas+sure)*SR) if sure else None].copy();q=min(400,len(x));x[-q:]*=np.linspace(1,0,q)[:,None]
        if abs(pr-1)>0.004: i=np.arange(0,len(x)-1,pr);x=np.stack([np.interp(i,np.arange(len(x)),x[:,c]) for c in (0,1)],1).astype(np.float32)
        koy(soz if 'levy' in dos else ana,t,x,10**(db/20))
    z=np.abs(soz).max(1);m=int(0.02*SR);z=np.convolve(z,np.ones(m)/m,'same');z=np.minimum(1,z*9)                 # soz varken muzik ve efekt geri ceker
    from scipy.ndimage import maximum_filter1d
    z=gaussian_filter1d(maximum_filter1d(z[::48],90),25);z=np.interp(np.arange(N),np.arange(len(z))*48,z)[:,None]
    if getattr(k,'duz',0): z=z*0      # duz kesit: oyundaki gibi, geri cekme yok
    x=muz*(1-0.55*z)+ana*(1-0.35*z)+soz
    np.clip(x/4,-1,1).astype(np.float32).tofile(yol+'.f32')
    r=subprocess.run(['ffmpeg','-hide_banner','-f','f32le','-ar',str(SR),'-ac','2','-i',yol+'.f32','-af','ebur128','-f','null','-'],capture_output=True,text=True,encoding='utf-8',errors='replace').stderr
    I=float(r[r.rindex('I:')+2:].split()[0]);g=-12.5-I
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(SR),'-ac','2','-i',yol+'.f32','-af',f'volume={g}dB,alimiter=limit=0.89:attack=2:release=60:level=false',yol],check=True);os.remove(yol+'.f32')
    r=subprocess.run(['ffmpeg','-hide_banner','-i',yol,'-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True,encoding='utf-8',errors='replace').stderr
    print('ses',[l.strip() for l in r[r.rindex('Summary'):].split('\n') if 'I:' in l or 'Peak:' in l])
# --- kadrajlar (kaynak 960x540)
def boss(en=410,alt=440,en2=None,alt2=None,l='L',gain=1.5,of=(0,10)):      # ustte rakip, altta savas kutusu; arada yazi bandi
    return [{'h':(-30,60,1140,800),'m':l,'en':en,'en2':en2 or en,'of':of,'gain':gain,'yirt':1.5},{'h':(-30,900,1140,1060),'m':'K','en':alt,'en2':alt2 or alt,'of':(0,26),'gain':gain,'yirt':1.5}]
def orta(m,en,en2=None,y=420,yuk=1080,gain=1.25,**q): return [{'h':(-30,y,1140,yuk),'m':m,'en':en,'en2':en2 or en,'gain':gain,'yirt':1.5,**q}]
def tam(m,en=304,en2=None,gain=1.25,**q): return [{'h':(0,0,W,H),'m':m,'en':en,'en2':en2 or en,'gain':gain,'yirt':0,**q}]
def uret(k,bak=None):
    kk=k.yaz();j=f'{P}/{k.ad}.json';json.dump({'kareler':kk},open(j,'w'));print(k.ad,len(kk),'kare',round(len(kk)/FPS,1),'sn')
    g=[K+'/.araclar/godot/Godot_v4.8-stable_win64_console.exe','--path',K+'/oyun','--audio-driver','Dummy','--resolution','320x180','--position','4000,3000','--disable-vsync','--fixed-fps','60','res://test/kurgu.tscn','--',j,HAM]
    if bak is not None:
        os.makedirs(P+'/bak_'+k.ad,exist_ok=True)
        for f in os.listdir(P+'/bak_'+k.ad): os.remove(P+'/bak_'+k.ad+'/'+f)
        g+=['-',P+'/bak_'+k.ad,bak]
    else: g+=[f'{P}/{k.ad}_g.mp4']
    r=subprocess.run(g,capture_output=True,text=True,encoding='utf-8',errors='replace');c=r.stdout+r.stderr
    print('\n'.join([l for l in c.split('\n') if 'KURGU' in l or 'SCRIPT' in l or 'ERROR' in l and 'resources still' not in l][:8]))
    if bak is None:
        os.makedirs(K+'/promo',exist_ok=True);mikser(k,f'{P}/{k.ad}.wav')
        c=f'{K}/promo/{k.ad}.mp4';subprocess.run(['ffmpeg','-v','error','-y','-i',f'{P}/{k.ad}_g.mp4','-i',f'{P}/{k.ad}.wav','-c:v','copy','-c:a','aac','-b:a','256k','-movflags','+faststart','-shortest',c],check=True);print('CIKTI',c,round(os.path.getsize(c)/1e6,1),'MB')
if __name__=='__main__':
    import promo_videolar as V
    k=getattr(V,sys.argv[1])();uret(k,sys.argv[3] if len(sys.argv)>3 else None)
