"""Ekran goruntulerini tek sayfada dizer: tabaka.py cikti.png sutun genislik dosyalar..."""
import sys
from PIL import Image
c,n,g=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); l=[Image.open(f).convert('RGB') for f in sys.argv[4:]]
h=g*l[0].height//l[0].width; s=Image.new('RGB',(n*g,-(-len(l)//n)*h))
for i,r in enumerate(l): s.paste(r.resize((g,h),Image.LANCZOS),(i%n*g,i//n*h))
s.save(c)
