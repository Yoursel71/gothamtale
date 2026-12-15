"""chess.com bot sekmesinin ekran goruntulerini tek uzun seride birlestirir (donguye girer)."""
import os
from PIL import Image
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); S=K+'/kaynak/bot_sekmesi/'
kay=[0,750,1500,2250,3000,3750,4326]
b=Image.open(S+'0.jpg').convert('RGB').crop((520,0,800,172)); H=172+int(5126*.8)
W=Image.new('RGB',(280,H)); W.paste(b,(0,0))
for i,k in enumerate(kay): W.paste(Image.open(S+f'{i+1}.jpg').convert('RGB').crop((320,0,600,640)),(0,172+round(k*.8)))
W.save(S+'tam_serit.png')
# ekran kartlarinin doku siniri icin iki sutuna bol
h=H//2; A=Image.new('RGB',(560,h)); A.paste(W.crop((0,0,280,h)),(0,0)); A.paste(W.crop((0,h,280,2*h)),(280,0)); A.save(K+'/oyun/gorsel/bot_sekmesi.png'); print(W.size,A.size)
