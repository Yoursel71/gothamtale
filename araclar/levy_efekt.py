"""Levy sesi icin 10 aday efekt. efektle(giris, cikis, no). Dogrudan calistirilirsa dinleme sayfasini uretir."""
import os,subprocess,array,random,base64,sys
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');R=44100
per=lambda p,h=1.0:f'asetrate={int(R*p)},aresample={R},atempo={h/p:.4f}'      # perde p, hiz h
def kat(*l): # (zincir, kazanc)
    n=len(l);return f'asplit={n}'+''.join(f'[i{k}]' for k in range(n))+';'+';'.join(f'[i{k}]{z},volume={g}[o{k}]' for k,(z,g) in enumerate(l))+';'+''.join(f'[o{k}]' for k in range(n))+f'amix={n}:normalize=0'
ODA='aecho=0.9:0.6:23|37|53|71:0.28|0.22|0.16|0.11'
E={
1:('Az lanetli','Kendi sesi, biraz kalın',per(.92)+','+ODA),
2:('Kalın','Düz kalın ses, bozulma yok',per(.80)+',bass=g=4:f=140'),
3:('Gölgeli','Kendi sesi + altında kalın gölgesi',kat(('anull',.8),(per(.70)+',lowpass=f=2600,adelay=18',.9))),
4:('Üç ağızlı','Kalın, normal ve ince aynı anda',kat((per(.68),.9),('anull',.55),(per(1.22)+',adelay=12',.4))+','+ODA),
5:('Bozuk telsiz','Eski hoparlörden gelir gibi','highpass=f=420,lowpass=f=3100,volume=9dB,asoftclip=type=tanh,acrusher=bits=7:mix=0.5:samples=4'),
6:('Takılan dosya','Kalın, heceler dijital takılır',per(.88)+',acrusher=bits=6:mix=0.45:samples=6'),
7:('Patlak mikrofon','Edit videolarındaki gibi sonuna kadar açık','bass=g=12:f=110,volume=17dB,asoftclip=type=hard,lowpass=f=7500'),
8:('Ters yankı','Yankısı kelimeden önce gelir',per(.86)+','+kat(('anull',1),('areverse,aecho=0.8:0.7:60|120|190|270:0.5|0.4|0.3|0.2,areverse,lowpass=f=3000',.5))),
9:('Makine','Metalik, robotumsu titreşim',per(.90)+','+kat(('tremolo=f=62:d=0.95',1.1),('flanger=delay=3:depth=1:regen=60:speed=0.3',.4))),
10:('Şeytan','Çok kalın, kirli, büyük odada',kat((per(.62)+',bass=g=6:f=100',1),(per(.82)+',volume=8dB,asoftclip=type=tanh',.5))+',aecho=0.9:0.7:80|160|260:0.3|0.2|0.12'),
}
def takil(p,ol=.5,tohum=7):      # heceler takilir; ayni tohum hep ayni yerde
    random.seed(tohum);o=array.array('h');i=0
    while i<len(p):
        n=int(R*random.uniform(.16,.34));o+=p[i:i+n];i+=n
        if random.random()<ol and i<len(p):
            w=p[max(0,i-int(R*.045)):i]
            for _ in range(random.randint(2,4)):o+=w
    return o
# SECILEN (kullanici: "5-6 arasi"): 5'in telsiz tinisi + 6'nin kalinligi ve seyrek takilmasi
E56=per(.93)+',highpass=f=300,lowpass=f=3500,volume=7dB,asoftclip=type=tanh,acrusher=bits=6.5:mix=0.5:samples=5'
def efektle(g,c,no,son=()):
    q=subprocess.run(['ffmpeg','-v','error','-i',g,'-ac','1','-ar',str(R),'-f','s16le','-'],capture_output=True,check=True).stdout
    if no==6:q=takil(array.array('h',q)).tobytes()
    if no==56:q=takil(array.array('h',q),.32,sum(map(ord,os.path.basename(g)))).tobytes()
    z=f'[0:a]apad=pad_dur=0.35,{E56 if no==56 else E[no][2]},loudnorm=I=-15:TP=-1.2:LRA=11,aresample={R}[x]'
    subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(R),'-ac','1','-i','-','-filter_complex',z,'-map','[x]',*son,c],input=q,check=True)
if __name__=='__main__':
    D=K+'/sesler/levy_10/';SES=K+'/oyun/ses/';ornek=['levy_son','levy_kale_2','levy_hasar_1']
    uc=D+'_temiz.wav';subprocess.run(['ffmpeg','-v','error','-y',*sum((['-i',SES+a+'.ogg'] for a in ornek),[]),'-filter_complex',''.join(f'[{i}:a]apad=pad_dur=0.35[a{i}];' for i in range(3))+'[a0][a1][a2]concat=n=3:v=0:a=1','-ar',str(R),uc],check=True)
    b=lambda f,t='mp4':f'data:audio/{t};base64,'+base64.b64encode(open(f,'rb').read()).decode()
    h=''
    for n,(ad,ac,_) in E.items():
        f=f'{D}{n:02d}.m4a';efektle(uc,f,n,('-b:a','128k'))
        h+=f'<button data-s="{b(f)}"><b>{n}</b><span><strong>{ad}</strong><small>{ac}</small></span></button>'
    ref=D+'_video.m4a';subprocess.run(['ffmpeg','-v','error','-y','-i',sys.argv[1],'-vn','-b:a','128k',ref],check=True)
    open(K+'/sesler/levy_10.html','w').write('''<!doctype html><html lang="tr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Levy'nin sesi: 10 aday</title><style>
body{background:#0b0608;color:#eee;font:17px/1.35 VT323,ui-monospace,monospace;max-width:760px;margin:0 auto;padding:22px 16px}h1{font-size:26px;margin:0 0 4px}p{color:#b9a9ab;margin:0 0 16px}
div{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:10px}button{all:unset;box-sizing:border-box;display:flex;gap:14px;align-items:center;border:2px solid #7a3a22;padding:10px 14px;cursor:pointer;min-height:58px}
button:hover,button:focus-visible{border-color:#f08a3c}button.c{border-color:#e11;background:#2a0709}b{font-size:30px;min-width:36px;color:#f08a3c}small{display:block;color:#b9a9ab;font-size:14px}.r{width:100%;margin-bottom:12px;border-color:#666}.r b{color:#ccc}</style>
<h1>Levy'nin sesi: 10 aday</h1><p>Hepsi aynı üç replik. Bir daha basınca durur. Videodakine en yakın numarayı yaz.</p>
<button class="r" data-s="'''+b(ref)+'''"><b>▶</b><span><strong>Senin videon</strong><small>Karşılaştırmak için, baştan sona</small></span></button><div>'''+h+'''</div>
<script>const a=new Audio();let s=null;const d=()=>{s&&s.classList.remove('c');s=null};a.onended=d;document.querySelectorAll('button').forEach(b=>b.onclick=()=>{const k=s===b;a.pause();d();if(!k){a.src=b.dataset.s;a.play();s=b;b.classList.add('c')}})</script></html>''')
