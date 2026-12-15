"""altyazi_ara2.py <ifade> [en cok]: altyazi + altyazi2 + ham icindeki butun json3'lerde arar (ayni video bir kez)"""
import json,glob,re,sys,os
K=os.path.dirname(os.path.abspath(__file__))+'/../sesler/';gor=set();say=0
for f in sorted(glob.glob(K+'altyazi/*.json3')+glob.glob(K+'altyazi2/*.json3')+glob.glob(K+'ham/*.json3')):
    v=os.path.basename(f)[:11]
    if v in gor: continue
    gor.add(v);w=[]
    for e in json.load(open(f,encoding='utf-8'))['events']:
        for s in e.get('segs',[]):
            for k in s['utf8'].split():w.append(((e['tStartMs']+s.get('tOffsetMs',0))/1000,k))
    txt='';yer=[]
    for i,(t,k) in enumerate(w):yer+=[i]*(len(k)+1);txt+=k+' '
    for m in re.finditer(sys.argv[1],txt,re.I):
        i=yer[m.start()];j=yer[m.end()-1];say+=1
        if say>int(sys.argv[2] if len(sys.argv)>2 else 12):sys.exit()
        print(f"{v} {w[i][0]:.2f}-{w[min(j+1,len(w)-1)][0]:.2f} | {' '.join(x[1] for x in w[max(0,i-5):i])} >>{' '.join(x[1] for x in w[i:j+1])}<< {' '.join(x[1] for x in w[j+1:j+7])}")
