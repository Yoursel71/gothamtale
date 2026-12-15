"""Flow'da (Nano Banana 3) kaslari catilan baligi (kaynak/stockfish/balik_kizgin_flow.jpg) pembe zeminden ayirir -> oyun/gorsel/stockfish.png
Girdi resmi Stockfish logosundaki balikti (GPLv3). Kirmizi goz yok: ifade resmin kendisinde."""
import os
from PIL import Image, ImageChops, ImageFilter
K = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
r, g, b = Image.open(K + '/kaynak/stockfish/balik_kizgin_flow.jpg').convert('RGB').split()
pem = ImageChops.subtract(ImageChops.darker(r, b), g)      # pembelik: balikta ~0, zeminde ~250
m = pem.point(lambda v: max(0, min(255, round((110 - v) / 80 * 255)))).filter(ImageFilter.MinFilter(3))
tav = g.point(lambda v: min(255, v + 14))                  # kenardaki pembe sizinti
im = Image.merge('RGBA', (ImageChops.darker(r, tav), g, ImageChops.darker(b, tav), m))
im = im.crop(m.point(lambda v: 255 if v > 128 else 0).getbbox())
im = im.resize((440, round(im.height * 440 / im.width)), Image.LANCZOS)
im.save(K + '/oyun/gorsel/stockfish.png'); print(im.size)
