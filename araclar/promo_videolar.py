"""Videolarin kurgusu (promo.py ile calisir). Sureler vurus (VUR) cinsinden."""
from promo import *
def kapanis(k,t,sure=3.2,soz=True):      # son kart: lanetsiz Levy, oyunun adi
    k.dolu(t,t+sure);k.flas(t,'ffffff',0.8,7);k.sars(t,0.8);k.ses(t,'sah_birles.wav',0)
    k.levy(t,t+sure,540,600,5.6,5.9,iyi=1,pat=0.5)
    k.yazi(t+0.05,t+sure,'Gotham.exe',1040,210,KIZIL,jit=1.6,n=4,z=60)
    k.yazi(t+0.45,t+sure,'free. in your browser.',1200,84,BEYAZ,z=60);k.yazi(t+0.85,t+sure,'link in bio',1335,96,SARI,kutu=1,z=60,kr=SARI)
    k.yazi(t+0.45,t+sure,'fan-made parody game',1465,48,'9a8c8c',z=60,pat=0)
    if soz: k.soz(t+0.15,'iyi_levy_kanal',5)
def v1():
    k=Kurgu('1_gotham_boss_fight');D=2.2;b=lambda n:D+n*VUR
    # --- kanca: normal Levy -> lanetli
    k.dolu(0,D);k.levy(0,0.98,540,1010,8.0,8.3,iyi=1,pat=0);k.yazi(0,0.98,'GothamChess',400,180,BEYAZ,pat=0)
    k.soz(0.04,'levy_giris',6);k.ses(0.98,'sah_catla.wav',3);k.ses(0.98,'vurus.wav',4);k.sars(0.98,1.3,5);k.flas(0.98,'ff2010',0.8,8)
    k.levy(0.98,D,540,1030,8.6,11.5,d=1.0,hz=13);k.yazi(0.98,D,'but he is an',330,120,BEYAZ);k.yazi(1.3,D,'UNDERTALE BOSS',480,156,KIZIL,jit=2.0);k.sars(1.3,0.7);k.ses(1.3,'vurus.wav',2)
    # --- oyunun icinden
    k.muzik(D,bolum(0),24*VUR,-5);k.flas(D,'ffffff',1.0,8);k.sars(D,1.4)
    for i,(ad,k0,m,r) in enumerate([('kale',392,'DODGE THE ROOKS',BEYAZ),('at',300,'DODGE THE KNIGHTS',BEYAZ),('vezir',405,'DODGE THE QUEENS',BEYAZ),('piyon',236,'...dodge the pawns',BEYAZ)]):
        t=b(i*2);k.klip(t,b(i*2+2),ad,k0,boss(en=400,en2=370,alt=470,alt2=430),hiz=1.15,ses=-3);k.yazi(t,b(i*2+2),m,862,118 if i<3 else 108,r);k.sars(t,0.6);k.ses(t,'kutu_kapa.wav',-5,1.2)
    for i,k0 in enumerate([403,754]):
        t=b(8+i*3)if i==0 else b(10.5);e=b(10.5) if i==0 else b(13);k.klip(t,e,'feda',k0+(2 if i else 0),orta((330,200),470,430,m2=(720,190),mh=2.2,gain=1.6),hiz=1.25,ses=0);k.sars(t,0.4)
    k.yazi(b(8),b(10.5),'SACRIFICE A PAWN',300,122);k.yazi(b(10.5),b(13),'SACRIFICE A KNIGHT',300,114);k.yazi(b(9.45),b(10.5),'he does not care',1580,90,KIZIL);k.yazi(b(11.95),b(13),'he does not care',1580,90,KIZIL);k.soz(b(11.3),'levy_feda_1',5)
    t=b(13);k.klip(t,b(16),'mitt',168,orta((330,290),470,420,gain=1.5),hiz=1.05,ses=2);k.yazi(t,b(16),'CALL MITTENS',300,150);k.yazi(t+0.85,b(16),'she heals you',1580,96,'6bea70')
    t=b(16);k.klip(t,b(17),'fil11',122,[{'h':(-30,600,1140,700),'m':(330,455),'en':400,'en2':340,'gain':1.7,'yirt':1.5}],ses=0);k.yazi(t,b(17.2),'OR USE 11 BISHOPS',400,124);k.ses(b(17)-0.1,'onay.wav',2)
    t=b(17);k.klip(t,b(20),'fil11',211,orta('L',330,230,y=560,yuk=900,yum=6,gain=1.35),ses=0);k.yazi(t,b(20),'"WHAT ARE WE\nWATCHING?!"',360,150,KIZIL,jit=2.2);k.soz(t+0.02,'levy_11fil',7);k.sars(t,1.2,3)
    t=b(20);k.klip(t,b(22.05),'ready',1044,orta((470,330),620,560,y=420,yuk=1000,gain=1.5),hiz=1.53,ses=1);k.yazi(t,b(24),'HE CAN DELETE\nYOUR BUTTONS',300,132);
    for i in range(4): k.sars(b(20)+(7+i*29)/1.53/60,0.8)
    t=b(22.05);k.klip(t,b(24),'ready',1150,orta((300,230),560,620,y=420,yuk=1000,gain=1.5),ses=2);k.sars(t+0.6,1.4,5)
    # --- BOSS: LEVY
    t=b(24);T=t+2.9;k.dolu(t,T);k.ses(t,'sah_kiril.wav',2);k.ses(t,'vurus.wav',4);k.sars(t,1.2,4);k.flas(t,'ff1a0c',0.9,6)
    k.levy(t,T,540,1000,7.5,12.5,d=0.8,hz=11);k.yazi(t+0.1,T,'LEVY',390,330,KIZIL,jit=1.8,z=60);k.yazi(t+0.55,T,'"You are not\ncheckmating me, Magnus!"',1490,82,BEYAZ,kutu=1,z=60);k.soz(t+0.35,'levy_son',7)
    k.muzik(t,bolum(24),2.9,-13,lp=260,nab=False)
    c=lambda n:T+n*VUR;k.muzik(T,bolum(64),12*VUR,-5);k.flas(T,'ffffff',1.0,8);k.sars(T,1.4)
    for i,(a,e,ad,k0,hz) in enumerate([(0,2,'sonatak',2130,1.2),(2,4,'sonatak',2768,1.1),(4,6,'goz',300,1.2),(6,8,'sonatak',3838,1.0),(8,9,'sonatak',3218,1.2),(9,10,'cek',330,1.2),(10,12,'sonatak',4765,1.1)]):
        k.klip(c(a),c(e),ad,k0,boss(en=420,en2=360,alt=470,alt2=410,gain=1.6),hiz=hz,ses=-2);k.sars(c(a),0.8);k.ses(c(a),'kutu_kapa.wav',-5,0.9)
    k.yazi(c(0),c(4),'HE THROWS THE\nWHOLE BOARD AT YOU',850,104);k.yazi(c(4),c(6),'HE LASERS YOU',850,130,KIZIL);k.yazi(c(8),c(10),'and this is',850,120);k.yazi(c(10),c(12),'THE EASY BOSS',850,140,SARI,jit=2)
    # --- Stockfish'i acar
    t=c(12);S=t+2.35;k.klip(t,S,'sonatak',1570,orta('L',330,250,y=430,yuk=1000,yum=8),ses=-6,harf=False);k.soz(t+0.02,'levy_motor_ac',7);k.yazi(t,S,'"Gonna turn on\nSTOCKFISH"',300,132,BEYAZ);k.yazi(t+1.2,S,'"in the middle\nof the game."',1540,88,BEYAZ)
    k.ses(t,'sah_catla.wav',0)
    t=S;U=t+1.75;k.dolu(t,U);k.ses(t,'motor_ac.wav',4);k.balik(t+0.12,U,620,1010,5.4,30,1560,1150,us=3.2,zay=0.7);k.yazi(t+0.3,t+1.5,'STOCKFISH',430,236,CAM,jit=2.0,z=60);k.yazi(t+0.7,t+1.5,'depth 99',1500,90,CAM,z=60);k.sars(t+0.3,0.8);k.ses(t+0.3,'vurus.wav',2)
    g=lambda n:U+n*VUR;k.muzik(U,bolum(192),16*VUR,-5);k.flas(U,'4dffc0',0.9,12);k.sars(U,1.6)
    for a,e,ad,k0,hz in [(0,2,'stock4',432,1.1),(2,4,'stock4',636,1.1),(4,6,'stock4',752,1.0),(6,8,'stock4',86,1.12),(8,10,'stock4',1408,1.0),(10,11,'stock6',640,1.2),(11,12,'stock6',940,1.2),(12,13,'stock6',1060,1.2),(13,14,'stock6',1330,1.2),(14,16,'stock6',1400,1.1)]:
        kt=boss(en=430,en2=390,alt=480,alt2=430,l='F',gain=1.6,of=(10,10))
        if (a,e)==(8,10): kt=[{'h':(-30,60,1140,800),'m':(820,200),'en':300,'en2':240,'gain':1.7,'yirt':1.5,'of':(60,0)}]+kt[1:]
        if (a,e)==(6,8): kt=orta((600,270),640,600,y=200,yuk=1300,gain=1.6)
        k.klip(g(a),g(e),ad,k0,kt,hiz=hz,ses=-2);k.sars(g(a),0.7);k.ses(g(a),'kutu_kapa.wav',-6,0.8)
    k.yazi(g(0),g(2),'IT NEVER STOPS',850,136,CAM);k.yazi(g(2),g(4),'IT PREDICTS YOU',850,130,CAM);k.yazi(g(4),g(6),'ZUGZWANG:\nMOVE OR DIE',850,124,KIZIL,jit=2);k.yazi(g(6),g(8),'EVEN IN THE MENU',300,120,CAM);k.yazi(g(8),g(10),'THAT BAR IS YOU',850,124,BEYAZ)
    k.yazi(g(10),g(13),'YOU CANNOT WIN',850,134,BEYAZ);k.yazi(g(13),g(16),'ONLY SURVIVE',850,150,KIZIL,jit=2);k.soz(g(8.2),'levy_mac_dusus',5)
    kapanis(k,g(16),3.3);return k

ZOR=[('Baby',PEMBE),('Hard',SARI),('Impossible',TURUNCU),('True Levy',KIZIL),('VS Stockfish',CAM)]
def v2():      # zorluk secimi: yorum yazdiran soru
    k=Kurgu('2_pick_your_difficulty')
    def liste(b,e,sec,y0=690,ar=142,boy=118,hiz=0.3):      # sec: [(an, secenek)]
        for i,(ad,r) in enumerate(ZOR):
            par=[(t,(sec[j+1][0] if j+1<len(sec) else e),s) for j,(t,s) in enumerate(sec)]
            for t,u,s in par: k.yazi(b+t if t<b else t,u,ad,y0+i*ar,boy,r if s==i else '8a7d7d',pat=0.12 if s==i and t>b else 0,n=i*7)
        for t,u,s in par: k.resim(t,u,'kucuk_k',540-len(ZOR[s][0])*boy*0.22-70,y0+s*ar-6,4.0,r='ff1214',pat=0.3);k.ses(t,'sec.wav',0)
    # --- kanca
    k.dolu(0,2.5);k.yazi(0,2.5,'How do you want\nto lose?',400,124,BEYAZ,pat=0);k.muzik(0,0,2.5,0,dos='muzik_sakin.ogg',nab=False)
    liste(0,2.5,[(0,2),(0.45,3),(0.9,4),(1.3,3),(1.5,2),(1.7,1),(1.9,0)]);k.ses(2.42,'onay.wav',3)
    # --- Baby
    t=2.5;k.dolu(t,5.0);k.flas(t,PEMBE,0.6);k.ses(t,'kutu_kapa.wav',0);k.levy(t,5.0,540,800,5.6,6.2,hz=7);k.yazi(t,9.9,'BABY',290,150,PEMBE,z=60)
    k.yazi(t+0.1,t+1.0,'* Baby mode?',1430,84,kutu=1,daktilo=26,sol=1,ses=0.7,z=60);k.yazi(t+1.0,5.0,'* Aww. Did the pawns\n  scare you?',1430,84,kutu=1,daktilo=30,sol=1,ses=0.7,z=60)
    k.klip(5.0,8.2,'baby',250,boss(en=420,alt=470,gain=1.6),ses=-3);k.yazi(5.0,8.2,'* Levy has arrived.\n* He brought a juice box.',868,74,kutu=1,daktilo=40,sol=1,ses=0.7,z=60)
    k.levy(8.2,9.5,540,900,8,10,hz=8);k.dolu(8.2,9.5);k.soz(8.28,'levy_korkak',8);k.yazi(8.28,9.5,'* Coward.',1430,130,kutu=1,z=60);k.sars(8.28,0.8)
    # --- Hard, Impossible, True Levy
    D=9.5;b=lambda n:D+n*VUR;k.muzik(D,bolum(0),8*VUR,-5);k.flas(D,SARI,0.9,9);k.sars(D,1.3)
    k.klip(b(0),b(2),'hard',350,boss(),hiz=1.1,ses=-2);k.klip(b(2),b(4),'kale',400,boss(),hiz=1.1,ses=-2);k.yazi(b(0),b(4),'HARD',290,170,SARI,z=60);k.yazi(b(0),b(4),'hard hits. fair rules.',850,92)
    for i,(ad,k0) in enumerate([('fil',270),('piyon',250),('at',330),('vezir',472)]): k.klip(b(4+i),b(5+i),ad,k0,boss(en=390,alt=450,gain=1.6),hiz=1.15,ses=-2);k.sars(b(4+i),0.8);k.ses(b(4+i),'kutu_kapa.wav',-4,0.9)
    k.yazi(b(4),b(8),'IMPOSSIBLE',290,170,TURUNCU,z=60,jit=1.8);k.yazi(b(4),b(8),'two attacks every turn.',850,86)
    t=b(8);k.dolu(t,t+1.5);k.ses(t,'vurus.wav',4);k.sars(t,1.4,4);k.levy(t,t+1.5,540,1010,7,15,d=1,hz=13);k.yazi(t,t+1.5,'TRUE LEVY',330,176,KIZIL,jit=2.2,z=60);k.yazi(t+0.35,t+1.5,'READY',1440,230,KIZIL,jit=2.4,z=60);k.ses(t+0.35,'sah_catla.wav',3)
    T=t+1.5;c=lambda n:T+n*VUR;k.muzik(T,bolum(64),6*VUR,-5);k.flas(T,'ff2010',1,9);k.sars(T,1.5)
    k.klip(c(0),c(2),'ready',500,boss(gain=1.6),hiz=1.2,ses=-2);k.klip(c(2),c(4.05),'ready',1044,orta((470,330),620,560,gain=1.6),hiz=1.53,ses=1);k.klip(c(4.05),c(6),'ready',1150,orta((300,230),560,620,gain=1.6),ses=2);k.sars(c(4.05)+0.6,1.4,5)
    k.yazi(c(0),c(6),'TRUE LEVY',290,170,KIZIL,z=60,jit=1.8,pat=0);k.yazi(c(0),c(2),'no story. no mercy.',850,96);k.yazi(c(2),c(6),'no buttons.',1590,120)
    # --- Stockfish
    t=c(6);U=t+1.6;k.dolu(t,U);k.ses(t,'motor_ac.wav',4);k.balik(t+0.08,U,620,1010,5.6,30,1560,1150,us=3.0,zay=0.7);k.yazi(t+0.25,t+1.35,'STOCKFISH',430,236,CAM,jit=2,z=60);k.sars(t+0.25,0.8);k.ses(t+0.25,'vurus.wav',2)
    g=lambda n:U+n*VUR;k.muzik(U,bolum(192),8*VUR,-5);k.flas(U,'4dffc0',0.9,12);k.sars(U,1.6)
    for a,e,ad,k0 in [(0,2,'stock6',560),(2,4,'stock4',760),(4,5,'stock4',1000),(5,6,'stock6',1130),(6,8,'stock6',1380)]: k.klip(g(a),g(e),ad,k0,boss(en=430,en2=390,alt=480,alt2=430,l='F',gain=1.6),hiz=1.15,ses=-2);k.sars(g(a),0.7)
    k.yazi(g(0),g(8),'VS STOCKFISH',290,170,CAM,z=60,jit=1.8);k.yazi(g(0),g(4),'it does not stop.',850,104);k.yazi(g(4),g(8),'it does not blink.',850,104)
    # --- soru
    t=g(8);e=t+3.6;k.dolu(t,e);k.flas(t,'ffffff',0.8,8);k.ses(t,'sah_birles.wav',0);k.muzik(t,0.0,3.5,0,dos='muzik_sakin.ogg',nab=False,son=0.3)
    k.yazi(t,e,'which one\nare YOU?',360,170,SARI,z=60);liste(t,e,[(t,0),(t+0.5,1),(t+1.0,2),(t+1.5,3),(t+2.0,4)],y0=640,ar=126,boy=104);k.yazi(t+0.6,e,'Gotham.exe',1360,130,KIZIL,z=60);k.yazi(t+0.9,e,'free in your browser. link in bio',1465,60,z=60);return k
def v3():      # telefonda tek parca Stockfish: kac saniye dayanirsin
    k=Kurgu('3_how_long_can_you_survive');H0=1.9;ad='por5';K0=70;B0=123;OL=1188
    k.dolu(0,H0);k.balik(0,H0,700,900,7.5,17,1150,1000,us=1.6,zay=0.6);k.yazi(0,H0,'HOW LONG CAN\nYOU SURVIVE',360,146,pat=0);k.yazi(0.25,H0,'STOCKFISH?',1430,200,CAM,jit=2);k.ses(0,'motor_ac.wav',3);k.ses(0.25,'vurus.wav',2);k.sars(0.25,0.8)
    z=lambda n:H0+(n-K0)/60;e=z(OL)
    kt=[{'h':(-20,470,1120,730),'m':(530,370),'en':820,'gain':1.6,'yirt':1.5},{'h':(0,1215,1080,480),'m':(480,1210),'en':960,'gain':1.35,'yirt':0}]
    k.muzik(z(B0),bolum(192),(OL-B0)/60,-6);k.klip(H0,e,ad,K0,kt,ses=-2,levy=True,vur=0.4,zemin=0,harf=False);k.flas(z(B0),'4dffc0',0.6,10);k.sars(z(B0),1.0)
    fb,fe=k._f(z(B0)),k._f(e)
    for f in range(fb,fe+1): k.op(f,60,{'t':'y','m':'%05.2f'%((f-fb)/60),'x':540,'y':375,'b':230,'r':BEYAZ if (f-fb)/60<10 else (SARI if (f-fb)/60<15 else KIZIL),'n':3,'j':0.9,'sc':1.0+0.12*math.exp(-((f-fb)%60)/6),'sar':0.6})
    k.yazi(H0,z(B0),'GET READY',375,170,CAM);k.yazi(z(150),z(300),'real gameplay. on a phone.',1180,72,'b8aaaa')
    for n,m in [(468,'-28'),(835,'-28'),(937,'-28')]: k.sars(z(n),1.1);k.flas(z(n),'ff1a0c',0.5,8);k.yazi(z(n),z(n)+0.8,m,620,170,KIZIL,x=830,buyu=0.3)
    k.yazi(z(560),z(760),'it never stops attacking',1180,80,CAM);k.yazi(z(850),z(935),'he is cooked',1180,110,SARI);k.yazi(z(1000),z(1180),'ONE HIT LEFT',1180,120,KIZIL,jit=2.2)
    # --- olum
    S='%.2f'%((OL-B0)/60);k.dolu(e,e+6.0);k.flas(e,'ffffff',0.9,10);k.sars(e,1.4);k.ses(e,'hasar.wav',3);k.muzik(e,bolum(192)+(OL-B0)/60,2.6,-9,lp=300,nab=False,son=0.5)
    k.resim(e,e+1.0,'kucuk_k',540,900,9,r='ff1214',pat=0);k.ses(e+1.0,'sah_catla.wav',4);k.sars(e+1.0,0.6)
    for s in (-1,1): k.resim(e+1.0,e+1.9,'kucuk_k',540+s*45,900,9,r='ff1214',a=s*0.35,pat=0.2)
    k.ses(e+1.9,'sah_kiril.wav',4);k.sars(e+1.9,1.2);t=e+1.9;u=t+3.6;k.dolu(e,u)
    k.yazi(e,e+1.9,S+' s',375,230,KIZIL,pat=0);k.yazi(t,u,S+' seconds',470,190,KIZIL,jit=1.6);k.yazi(t+0.25,u,'* Mate. As announced.',690,84,kutu=1,daktilo=34,ses=0.8)
    k.yazi(t+0.9,u,'can you beat that?',930,124,SARI);k.yazi(t+1.3,u,'comment your time',1080,96);k.yazi(t+1.7,u,'Gotham.exe',1300,150,KIZIL);k.yazi(t+1.7,u,'free. link in bio.',1430,72);k.soz(t+0.1,'levy_bitti_3',7);return k
def v4():      # THE ROOK
    k=Kurgu('4_the_rook');b=lambda n:n*VUR
    k.muzik(0,bolum(0),12*VUR,-5)
    for i,(k0,m,ds,a) in enumerate([(522,'a pawn?','levy_feda_p','"That\'s just a\nfree pawn, Magnus."'),(639,'a bishop?','levy_feda_b','"Hey, that\'s just\na free bishop."'),(756,'a knight?','levy_feda_n','"It\'s just\na free knight."')]):
        t,e=b(i*4),b(i*4+4);k.klip(t,e,'feda',k0+(12 if i==0 else 0),orta((330,200),480,400,y=560,yuk=1000,m2=(730,190),mh=2.6,gain=1.6),hiz=0.9,ses=1);k.sars(t,0.5);k.yazi(t,b(i*4+1.75),m,470,150,SARI);k.soz(b(i*4+1.8),ds,6);k.yazi(b(i*4+1.8),e,a,470,108,KIZIL)
    k.yazi(0,b(12),'LEVY DESTROYS EVERYTHING\nYOU THROW AT HIM',270,74,pat=0)
    # --- Fischer
    t=b(12);F=t+5.0;k.dolu(t,F);k.klip(t,F,'sonatak',905,[{'h':(90,330,900,800),'m':(172,300),'en':330,'en2':290,'gain':1.5,'yirt':0}],hiz=0.25,zemin=0,ses=None,vur=0);k.ses(t,'fischer_gel.wav',2);k.muzik(t,0,3.75,-3,dos='muzik_sakin.ogg',nab=False,son=0.4)
    k.yazi(t+0.5,t+3.1,'* So throw the one piece\n  he would never expect.',1330,78,daktilo=24,sol=1,ses=0.7,pat=0);k.yazi(t+3.2,F,'* The rook, Magnus.',1330,104,daktilo=24,ses=0.7,pat=0)
    # --- kale
    T=F;c=lambda n:T+n*VUR;k.muzik(T,bolum(64),8*VUR,-5);k.flas(T,'ffd890',1,9);k.sars(T,1.4)
    k.klip(c(0),c(2),'finalkale',230,orta((250,200),470,430,y=520,yuk=1040,m2=(700,170),mh=1.7,gain=1.6),hiz=1.108,ses=2);k.yazi(c(0),c(2),'* You sacrifice...\nTHE ROOK.',320,130,SARI)
    for i,(m,en,mk) in enumerate([('he tries to destroy it',420,(730,190)),('he tries again',340,'L'),('IT IS STILL THERE',300,(650,100))]):
        k.klip(c(2+i*2),c(4+i*2),'finalkale',314+i*68,orta(mk,en,en-50,y=520,yuk=1040,gain=1.6),hiz=0.895,ses=2);k.sars(c(2+i*2),1.0+i*0.3);k.yazi(c(2+i*2),c(4+i*2),m,340,120 if i<2 else 130,BEYAZ if i<2 else SARI,jit=1.3+i*0.4)
    t=c(8);P_=t+2.85;k.muzik(t,bolum(72),2.85,-12,lp=420,nab=False);k.dolu(t,P_);k.levy(t,P_,540,1080,6.5,14,d=1,hz=14);k.soz(t,'levy_kale',9);k.yazi(t,t+1.15,'"HE SACRIFICES..."',380,122,jit=2,z=60);k.yazi(t+1.15,P_,'"THE ROOOOOK!"',380,190,KIZIL,jit=3,z=60,buyu=0.16);k.sars(t,0.6,3);k.sars(t+1.15,1.6,1.4)
    # --- lanet kirilir
    t=P_;k.klip(t,t+1.9,'finalkale',692,orta('L',420,330,y=520,yuk=1040,gain=1.3),hiz=1.0,ses=3,vur=0.5);k.flas(t,'ffffff',1.0,2.2)
    t+=1.9;Q=t+1.1;R=Q+3.75;S=R+1.45;k.klip(t,S,'finalkale',836,orta('L',330,250,y=520,yuk=1040,gain=1.3),hiz=0.8,ses=None,vur=0);k.soz(t+0.05,'iyi_levy_uyanis',7);k.yazi(t+0.05,Q,'"...What?"',380,160);k.soz(Q,'iyi_levy_kale',6);k.yazi(Q,Q+1.6,'"Sacrificed..."',380,140);k.yazi(Q+1.6,R,'"THE ROOK\nON F3!"',350,170,SARI)
    k.soz(R,'iyi_levy_kanal',6);k.yazi(R,S,'"Peace out."',380,150);k.muzik(t,0,3.79,-6,dos='muzik_sakin.ogg',nab=False);k.muzik(t+3.79,0,S-t-3.79,-6,dos='muzik_sakin.ogg',nab=False)
    e=S+3.0;k.dolu(S,e);k.ses(S,'bir_sifir.wav',3);k.yazi(S,e,'1-0',520,420,jit=2);k.yazi(S+0.5,e,'Magnus wins by sacrifice',800,78);k.yazi(S+0.9,e,'Gotham.exe',1060,190,KIZIL);k.yazi(S+1.2,e,'free. in your browser.',1210,84);k.yazi(S+1.5,e,'link in bio',1340,96,SARI,kutu=1,kr=SARI);return k
def v5():      # 11 fil
    k=Kurgu('5_eleven_bishops');t=0
    k.klip(0,1.7,'fil11',88,[{'h':(-30,640,1140,700),'m':(330,455),'en':430,'en2':340,'gain':1.8,'yirt':1.5}],ses=2,hiz=0.62,vur=0.4);k.yazi(0,1.7,'DO NOT USE\nTHIS ITEM',380,170,pat=0);k.yazi(0.7,1.7,'"You do not need these"',1470,84,'b8aaaa');k.muzik(0,0,3.7,0,dos='muzik_sakin.ogg',nab=False)
    k.ses(1.62,'onay.wav',4);k.klip(1.7,3.4,'fil11',150,orta('L',420,300,y=560,yuk=1000,gain=1.6),hiz=0.5,ses=None,vur=0.5);k.yazi(1.7,3.4,'* You put 11 bishops\n  on the board.',380,96,kutu=1,daktilo=34,sol=1,ses=0.9)
    t=3.4;k.dolu(t,5.5);k.levy(t,5.5,540,1060,8,13,d=1,hz=14);k.soz(t+0.02,'levy_11fil',9);k.sars(t,1.6,2);k.flas(t,'ff1a0c',0.8,8);k.yazi(t,t+0.95,'"WHAT ARE WE\nWATCHING?!"',380,170,KIZIL,jit=2.6,z=60);k.yazi(t+0.95,5.5,'"WHAT IS THIS?!"',380,170,KIZIL,jit=3,z=60)
    k.dolu(5.5,7.2);k.levy(5.5,7.2,540,820,5.5,5.8,d=0.6,hz=12);k.yazi(5.55,7.2,'* Levy has gone\n  completely crazy.\n* This helped nobody.',1380,88,kutu=1,daktilo=44,sol=1,ses=0.9,z=60)
    D=7.2;b=lambda n:D+n*VUR;k.muzik(D,bolum(192),9*VUR,-5);k.flas(D,'ffffff',1,9);k.sars(D,1.5)
    e=D+(860-516)/60;k.klip(D,e,'fil11',516,boss(en=410,en2=370,alt=480,alt2=430,gain=1.65),ses=0)
    for n in (568,745): k.sars(D+(n-516)/60,1.3);k.flas(D+(n-516)/60,'ff1a0c',0.5,8)
    k.yazi(D,b(3),'HE IS 2X FASTER',850,126);k.yazi(b(3),b(6),'AND HITS HARDER',850,124,KIZIL);k.yazi(b(6),e,'you did this',850,130,SARI)
    k.sars(e,1.5);k.flas(e,'ffffff',1,10);k.ses(e,'hasar.wav',3);k.dolu(e,e+5.6);k.resim(e,e+0.9,'kucuk_k',540,860,9,r='ff1214',pat=0);k.ses(e+0.9,'sah_catla.wav',4)
    for s in (-1,1): k.resim(e+0.9,e+1.7,'kucuk_k',540+s*45,860,9,r='ff1214',a=s*0.35,pat=0.2)
    t=e+1.7;u=t+3.3;k.ses(t,'sah_kiril.wav',4);k.sars(t,1.2);k.yazi(t+0.1,u,'* You hung your king.',520,96,daktilo=30,ses=0.8);k.soz(t+0.1,'levy_neydi',7)
    k.yazi(t+0.9,u,'Gotham.exe',900,200,KIZIL,jit=1.6);k.yazi(t+1.2,u,'free. in your browser.',1060,84);k.yazi(t+1.5,u,'link in bio',1200,96,SARI,kutu=1,kr=SARI);k.yazi(t+1.8,u,'(do not use the bishops)',1400,66,'9a8c8c');return k

def kisa():      # 15 sn, her vurusta kesme
    k=Kurgu('gotham_exe_tiktok');D=1.55;b=lambda n:D+n*VUR
    k.dolu(0,D);k.levy(0,0.62,540,1010,8.0,8.3,iyi=1,pat=0);k.yazi(0,0.62,'GothamChess',400,180,pat=0);k.soz(0.0,'levy_giris',6,bas=0.1,sure=1.5)
    k.ses(0.62,'sah_catla.wav',3);k.ses(0.62,'vurus.wav',4);k.sars(0.62,1.4,4);k.flas(0.62,'ff2010',0.8,9);k.levy(0.62,D,540,1030,8.6,12.5,d=1.0,hz=15);k.yazi(0.62,D,'but he is an\nUNDERTALE BOSS',420,150,KIZIL,jit=2.0)
    k.muzik(D,bolum(192),14*VUR,-5);k.flas(D,'ffffff',1.0,9);k.sars(D,1.6)
    L=[(0,1,'at',330,'DODGE'),(1,2,'vezir',396,'DODGE'),(2,3,'kale',420,'DODGE'),(3,4,'piyon',250,'DODGE')]
    for a,e,ad,k0,m in L: k.klip(b(a),b(e),ad,k0,boss(en=400,en2=350,alt=470,alt2=410,gain=1.6),hiz=1.2,ses=-2);k.yazi(b(a),b(e),m+'!'*a,850,170+a*14,[BEYAZ,SARI,TURUNCU,KIZIL][a],jit=1.3+a*0.5)
    k.klip(b(4),b(6),'feda',790,orta((470,190),470,390,m2=(730,190),mh=3,gain=1.6),hiz=0.85,ses=2);k.yazi(b(4),b(6),'SACRIFICE YOUR PIECES',300,104)
    k.klip(b(6),b(8),'mitt',174,orta((330,290),480,400,gain=1.5),hiz=1.05,ses=3);k.yazi(b(6),b(8),'CALL MITTENS',300,150,'6bea70')
    k.klip(b(8),b(9.35),'ready',1044,orta((470,330),620,540,gain=1.6),hiz=2.2,ses=1);k.klip(b(9.35),b(10),'ready',1180,orta((300,230),560,620,gain=1.6),ses=3);k.yazi(b(8),b(10),'LOSE YOUR BUTTONS',300,120,KIZIL)
    for i,(ad,k0) in enumerate([('goz',318),('sonatak',2770),('sonatak',3866),('sonatak',4762)]): k.klip(b(10+i),b(11+i),ad,k0,boss(en=390,en2=320,alt=460,alt2=390,gain=1.7),hiz=1.15,ses=-2)
    k.yazi(b(10),b(12),'BEAT LEVY',850,180,KIZIL,jit=2);k.yazi(b(12),b(14),'THEN BEAT...',850,160)
    for n in list(range(14)): k.sars(b(n),0.8);k.ses(b(n),'kutu_kapa.wav',-5,0.9+0.03*n)
    t=b(14);U=t+1.45;k.dolu(t,U);k.ses(t,'motor_ac.wav',5);k.balik(t+0.06,U,620,1010,5.6,30,1560,1150,us=2.8,zay=0.7);k.yazi(t+0.2,t+1.2,'STOCKFISH',430,236,CAM,jit=2.2,z=60);k.sars(t+0.2,1.0);k.ses(t+0.2,'vurus.wav',3)
    g=lambda n:U+n*VUR;k.muzik(U,bolum(208),6*VUR,-5);k.flas(U,'4dffc0',0.9,12);k.sars(U,1.7)
    for a,e,ad,k0 in [(0,1,'stock4',640),(1,2,'stock6',250),(2,3,'stock4',764),(3,4,'stock6',1060),(4,5,'stock6',1330),(5,6,'stock6',1425)]: k.klip(g(a),g(e),ad,k0,boss(en=430,en2=370,alt=480,alt2=410,l='F',gain=1.7),hiz=1.2,ses=-2);k.sars(g(a),0.9);k.ses(g(a),'kutu_kapa.wav',-5,0.8)
    k.yazi(g(0),g(2),'IT NEVER STOPS',850,140,CAM);k.yazi(g(2),g(4),'MOVE OR DIE',850,160,KIZIL,jit=2.2);k.yazi(g(4),g(6),'GOOD LUCK.',850,170)
    kapanis(k,g(6),2.1);return k
