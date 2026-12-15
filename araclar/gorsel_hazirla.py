"""kaynak/ icindeki orijinalleri oyun boyutuna indirir -> oyun/gorsel/"""
import glob,os
from PIL import Image,ImageDraw,ImageEnhance
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); G=K+'/oyun/gorsel/'
L=Image.LANCZOS
def ac(p): return Image.open(K+'/kaynak/'+p).convert('RGBA')
def kirp(im): return im.crop(im.getchannel('A').point(lambda v:255*(v>20)).getbbox())
# kucuk taslar (Levy'nin tahtalari, simgeler)
for t in 'pnbrqk':
    im=kirp(ac(f'taslar/w{t}.png'))
    s=24; k=Image.new('RGBA',(s,s)); q=im.copy(); q.thumbnail((s-2,s-2),L); k.paste(q,((s-q.width)//2,s-1-q.height)); k.save(G+f'kucuk_{t}.png')
# karakterler
for a,n in(('magnus_sinirli','magnus'),('magnus_yorgun','magnus_yorgun'),('fischer_1','fischer')):
    im=kirp(ac(f'karakter/{a}.png')); im.resize((int(im.width*176/im.height),176),L).save(G+n+'.png')
m=kirp(ac('karakter/coachmittens.png')); m.resize((int(m.width*150/m.height),150),L).save(G+'mittens.png')
# Levy: siyah zemini kenardan doldurarak sil
im=ac('karakter/cursed_levy.png'); r=im.convert('RGB')
for p in((0,0),(383,0),(0,200),(383,200)): ImageDraw.floodfill(r,p,(255,0,255),thresh=14)
px,q=im.load(),r.load()
for y in range(384):
    for x in range(384):
        if q[x,y]==(255,0,255): px[x,y]=(0,0,0,0)
im.crop((62,0,322,384)).resize((176,260),L).save(G+'levy.png')
# saldiri taslari: orijinal chess.com tasi, ust uste gelince secilsin diye yalniz ince koyu kenar
from PIL import ImageFilter
for t in 'pnbrqk':
    im=kirp(ac(f'taslar/w{t}.png')); b=Image.new('RGBA',(im.width+10,im.height+10)); b.paste(im,(5,5))
    o=Image.new('RGBA',b.size,(46,34,36,0)); o.putalpha(b.getchannel('A').filter(ImageFilter.MaxFilter(7))); o.alpha_composite(b)
    # efektin bukebilmesi icin bos pay: yanlarda %60, ustte %60, altta %5
    w,h=o.size; P=Image.new('RGBA',(round(w*2.2),round(h*1.65)),(46,34,36,0)); P.paste(o,(round(w*.6),round(h*.6))); P.resize((round(P.width*.8),round(P.height*.8)),L).save(G+f'tas_{t}.png')
# finalde duzelen Levy: orijinal coach gorseli
im=kirp(ac('karakter/coachlevy.png')); im.resize((int(im.width*200/im.height),200),L).save(G+'levy_normal.png')
