"""json3 altyazidan kelime + saniye dokumu: altyazi_kelime.py <dosya.json3> <bas> <son>"""
import json,sys
d=json.load(open(sys.argv[1]));a,b=float(sys.argv[2]),float(sys.argv[3]);o=[]
for e in d['events']:
    for s in e.get('segs',[]):
        t=(e['tStartMs']+s.get('tOffsetMs',0))/1000;w=s['utf8'].strip()
        if w and a<=t<=b:o.append(f'{t:.2f}:{w}')
print(' '.join(o))
