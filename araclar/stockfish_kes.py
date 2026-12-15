"""Resmi Stockfish logosundan (stockfishchess.org, GPLv3) baligi ayirir, sola dondurur -> oyun/gorsel/stockfish.png"""
import os,cv2,numpy as np
from PIL import Image
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
im=Image.open(K+'/kaynak/stockfish/logo.png').convert('RGBA');bg=Image.new('RGBA',im.size,(20,50,40,255));bg.alpha_composite(im)
a=cv2.cvtColor(np.array(bg)[:,:,:3],cv2.COLOR_RGB2BGR)
# kaba sinir (500'luk onizleme koordinati)
p=np.array([(370,28),(430,62),(402,100),(393,160),(392,190),(374,225),(374,268),(340,312),(322,395),(288,392),(250,425),(240,470),(205,470),(180,460),(184,400),(190,350),(188,245),(230,245),(230,178),(292,180),(294,122),(345,122),(360,85)])
p=(p*1024/500).astype(np.int32)
m=np.full(a.shape[:2],cv2.GC_BGD,np.uint8);cv2.fillPoly(m,[p],cv2.GC_PR_BGD)
r,g,b=[a[:,:,i].astype(int) for i in(2,1,0)]
balik=(r>=g-4)&(r>62)      # balik sari-gri, zemin hep yesil
m[(m==cv2.GC_PR_BGD)&balik]=cv2.GC_PR_FGD
cek=cv2.erode(((m==cv2.GC_PR_FGD)*255).astype(np.uint8),np.ones((9,9),np.uint8));m[cek>0]=cv2.GC_FGD
cv2.grabCut(a,m,None,np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_MASK)
s=np.isin(m,(cv2.GC_FGD,cv2.GC_PR_FGD)).astype(np.uint8)
n,et,ist,_=cv2.connectedComponentsWithStats(s);s=(et==1+ist[1:,4].argmax()).astype(np.uint8)
s=cv2.morphologyEx(s,cv2.MORPH_CLOSE,np.ones((7,7),np.uint8))
kon,_=cv2.findContours(s,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);d=np.zeros_like(s);cv2.drawContours(d,kon,-1,255,-1)
d=cv2.GaussianBlur(cv2.erode(d,np.ones((3,3),np.uint8)),(0,0),1.2)
o=np.array(bg);gg=np.minimum(o[:,:,1],np.maximum(o[:,:,0],o[:,:,2]));o[:,:,1]=gg;o[:,:,3]=d      # yesil sizinti silinir
c=Image.fromarray(o).rotate(-63,Image.BICUBIC,expand=True);c=c.crop(c.getchannel('A').getbbox())
c.save(K+'/kaynak/stockfish/balik.png');w=440;c=c.resize((w,round(c.height*w/c.width)),Image.LANCZOS);c.save(K+'/oyun/gorsel/stockfish.png');print(c.size)
t=Image.new('RGBA',(c.width*2,c.height),(40,32,30,255));t.paste((230,40,200,255),(c.width,0,c.width*2,c.height));t.alpha_composite(c);t.alpha_composite(c,(c.width,0));t.save(K+'/cikti/balik.png')
