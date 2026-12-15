"""altyazi_ara.py <duzenli ifade> : sesler/altyazi/*.json3 icinde arar, video + saniye + cevre yazar"""
import json,glob,re,sys,os
for f in sorted(glob.glob(os.path.dirname(os.path.abspath(__file__))+'/../sesler/altyazi/*.json3')):
    w=[]
    for e in json.load(open(f))['events']:
        for s in e.get('segs',[]):
            for k in s['utf8'].split():w.append(((e['tStartMs']+s.get('tOffsetMs',0))/1000,k))
    txt='';yer=[]
    for i,(t,k) in enumerate(w):yer+= [i]*(len(k)+1);txt+=k+' '
    for m in re.finditer(sys.argv[1],txt,re.I):
        i=yer[m.start()];j=yer[m.end()-1]
        print(f"{os.path.basename(f)[:11]} {w[i][0]:.2f}-{w[min(j+1,len(w)-1)][0]:.2f} | {' '.join(x[1] for x in w[max(0,i-4):i])} >>{' '.join(x[1] for x in w[i:j+1])}<< {' '.join(x[1] for x in w[j+1:j+6])}")
