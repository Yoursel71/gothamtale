"""Undertale TARZI retro efektler: hepsi burada sifirdan uretilir (hicbir oyundan alinmadi) -> oyun/ses/<ad>.wav"""
import math,os,random,struct,sys,wave
R=44100;O=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','oyun','ses')
random.seed(4)
kare=lambda f,d=.5:(1.0 if f%1<d else -1.0)
ucgen=lambda f:4*abs(f%1-.5)-1
test=lambda f:2*(f%1)-1
sinus=lambda f:math.sin(2*math.pi*f)
def zarf(t,s,a=.003,k=3.0): return min(1,t/a)*math.exp(-k*t/s)*min(1,max(0,(s-t)/.008))
def ton(s,f,dalga=kare,k=3.0,g=1.0,a=.003):      # f: sabit ya da f(o), o 0..1
    o=[];p=0
    for i in range(int(s*R)):
        t=i/R;p+=(f(t/s) if callable(f) else f)/R;o.append(g*dalga(p)*zarf(t,s,a,k))
    return o
def gurultu(s,kes,k=3.0,g=1.0,a=.003,tut=1,yuksek=False):      # kes(o): alcak geciren kesim Hz; tut: 8 bit hissi
    o=[];y=0;y2=0;n=0
    for i in range(int(s*R)):
        t=i/R
        if i%tut==0:n=random.uniform(-1,1)
        c=1-math.exp(-2*math.pi*(kes(t/s) if callable(kes) else kes)/R);y+=c*(n-y);y2+=c*(y-y2)
        o.append(g*((n-y2) if yuksek else y2)*zarf(t,s,a,k))
    return o
def kat(*l):                                         # (baslangic sn, dizi)
    n=max(int(b*R)+len(d) for b,d in l);o=[0.0]*n
    for b,d in l:
        j=int(b*R)
        for i,v in enumerate(d):o[i+j]+=v
    return o
def yanki(d,s,g,n=4):return kat(*[(i*s,[v*g**i for v in d]) for i in range(n)])
def yaz(ad,d,tepe=.5,biz=0):
    if biz:d=[round(v*biz)/biz for v in d]
    m=max(abs(v) for v in d) or 1
    w=wave.open(f'{O}/{ad}.wav','wb');w.setparams((1,2,R,0,'NONE',''));w.writeframes(b''.join(struct.pack('<h',int(v/m*tepe*32767)) for v in d));w.close();print(ad,f'{len(d)/R:.2f}s')
# menu
yaz('sec',ton(.055,lambda o:760+520*o,lambda f:kare(f,.5),1.2),.22)
yaz('onay',kat((0,ton(.05,620,lambda f:kare(f,.25),.8)),(.045,ton(.13,988,lambda f:kare(f,.25),3))),.26)
yaz('geri',kat((0,ton(.05,520,kare,1)),(.045,ton(.09,350,kare,3))),.20)
yaz('harf',ton(.032,430,lambda f:kare(f,.5),1.5),.10)
# tas firlatma: havayi yaran, yukselip sonen islik
yaz('firlat',kat((0,gurultu(.34,lambda o:700+5200*math.sin(math.pi*min(1,o*1.3)),2.2,1.6,.03)),(0,ton(.26,lambda o:260+680*o,ucgen,2.5,.35))),.50)
# hasar: sert, dusen, catirtili
yaz('hasar',kat((0,ton(.20,lambda o:540*(1-o)**1.6+95,lambda f:kare(f,.5),2.6,.8)),(0,gurultu(.16,5200,4,1.1,.001,7)),(.05,ton(.16,lambda o:260-150*o,test,3,.5))),.62,24)
# bicak: Levy tasi keser. hizli savrulma + metal cinlama + vurus
yaz('yut',kat((0,gurultu(.13,lambda o:1500+9000*o,.6,1.3,.04)),(.10,gurultu(.22,3000,5,1.2,.001,1,True)),
  (.10,ton(.42,3140,sinus,5,.35)),(.10,ton(.36,4710,sinus,6,.25)),(.10,ton(.30,6890,sinus,7,.16)),(.11,ton(.16,lambda o:210-140*o,kare,4,.5))),.58)
yaz('iska',gurultu(.22,lambda o:900+3600*math.sin(math.pi*o),1.2,1,.05),.32)
yaz('iyilesme',kat(*[(i*.065,ton(.16 if i<4 else .34,f,lambda p:kare(p,.25)*.6+ucgen(p)*.4,3)) for i,f in enumerate((523,659,784,1047,1319))]),.34)
yaz('rok',kat((0,gurultu(.07,900,4,1.6,.001)),(0,ton(.08,lambda o:190-80*o,ucgen,3)),(.11,gurultu(.08,700,4,1.8,.001)),(.11,ton(.11,lambda o:150-70*o,ucgen,3))),.50)
yaz('kutu_ac',kat((0,gurultu(.40,lambda o:300+2600*o,1,1,.05)),(0,ton(.40,lambda o:140+420*o*o,kare,1.2,.18,.03))),.26)
yaz('kutu_kapa',kat((0,gurultu(.60,lambda o:2900-2600*o,1,1,.05)),(0,ton(.60,lambda o:560-430*o,kare,1.2,.18,.03))),.26)
# miyav: perde 'mi-ya-uv' egrisi + iki bicimlendirici suzgec
def miyav():
    s=.62;p=0;x1=x2=0;c1=[0,0];c2=[0,0];o=[]
    for i in range(int(s*R)):
        t=i/R;q=t/s;f=520+330*math.sin(math.pi*min(1,q*1.15)**.8)+14*math.sin(2*math.pi*6.5*t);p+=f/R
        v=test(p)*.7+random.uniform(-.06,.06);y=0
        F1=420+700*math.sin(math.pi*q)**1.2;F2=2300-1250*q
        for c,F,B,g in((c1,F1,170,1.0),(c2,F2,260,.8)):
            r=math.exp(-math.pi*B/R);z=(1-r)*v*g*4+2*r*math.cos(2*math.pi*F/R)*c[0]-r*r*c[1];c[1]=c[0];c[0]=z;y+=z
        o.append(y*min(1,t/.05)*min(1,(s-t)/.16))
    return o
yaz('mittens',miyav(),.50)
# sah
def cit(s,g=1):return gurultu(s,6500,6,g,.0005,3)
yaz('sah_catla',kat((0,cit(.05,1.5)),(.02,cit(.12)),(0,ton(.10,lambda o:900-600*o,kare,4,.5)),(.05,ton(.12,2400,sinus,6,.3))),.60)
yaz('sah_kiril',kat((0,cit(.10,1.6)),*[(.03+i*.055,ton(.12,random.choice((1245,1661,2093,2637,1480))*(1-i*.05),ucgen,5,.5)) for i in range(8)],*[(.02+i*.06,cit(.06,.6)) for i in range(7)]),.55)
yaz('sah_birles',kat((0,ton(.42,lambda o:200+900*o*o,ucgen,.3,.6,.2)),(.42,ton(.60,1047,lambda p:kare(p,.25),3,.5)),(.42,ton(.60,1568,ucgen,3,.6)),(.42,cit(.06,.9))),.50)
yaz('yorulma',kat(*[(i*.17,ton(.22,f,lambda p:kare(p,.5)*.5+ucgen(p)*.5,2)) for i,f in enumerate((294,277,262,196))]),.32)
# final
def ped(s,ak,k=1.0,a=.5):return kat(*[(0,ton(s,f*c,ucgen,k,.5,a)) for f in ak for c in(.997,1.003)])
yaz('fischer_gel',yanki(ped(2.4,(110,164.8,220,261.6),1.2,.7),.31,.45),.36)
yaz('fischer_git',yanki(ped(1.8,(220,277.2,329.6,440),2,.2),.27,.5),.30)
yaz('lanet_kir',kat((0,gurultu(1.5,lambda o:5200*(1-o)**2+90,3.2,2.2,.001,2)),(0,ton(1.1,lambda o:120*(1-o)+32,sinus,2.5,1.5)),(0,cit(.14,1.4)),*[(.08+i*.07,ton(.25,random.uniform(1300,3600),ucgen,5,.22)) for i in range(14)]),.85)
yaz('bir_sifir',yanki(kat(*[(b,ton(s,f,lambda p:kare(p,.25)*.6+ucgen(p)*.5,2)) for b,s,f in((0,.16,523),(.15,.16,523),(.30,.16,659),(.45,1.1,784),(.45,1.1,523),(.45,1.1,1047))]),.18,.3,3),.42)
