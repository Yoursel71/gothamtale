import subprocess, os
from PIL import Image, ImageDraw, ImageFont
T='/home/yrslf/gotham-exe/.tiktok_ham2/f'; O='/tmp/claude-1000/s/204884246058/scratchpad/tt'
G='/home/yrslf/Masaüstü/Gotham.exe Kaynak Kod/oyun'
F=ImageFont.truetype(G+'/font/VT323-Regular.ttf', 120)
def logo(w):      # GOTHAM beyaz + sari TALE, oyundaki gibi
    a=Image.open(G+'/gorsel/hikaye/baslik_1.png').convert('RGBA'); b=Image.open(G+'/gorsel/hikaye/baslik_2.png').convert('RGBA')
    s=w/a.width; A=a.resize((round(a.width*s),round(a.height*s)),Image.NEAREST)
    bs=s/2; Bm=b.resize((round(b.width*bs),round(b.height*bs)),Image.NEAREST)
    px=Bm.load()
    for y in range(Bm.height):
        for x in range(Bm.width):
            r,g,bb,al=px[x,y]
            if al: px[x,y]=(255,232,70,al)
    c=Image.new('RGBA',(A.width,A.height+Bm.height+int(8*s)),(0,0,0,0)); c.paste(A,(0,0),A); c.paste(Bm,(A.width-Bm.width,A.height+int(4*s)),Bm); return c
# arka plan: ustte logo, oyun ortada
arka=Image.new('RGB',(1080,1920),(0,0,0)); L=logo(860); arka.paste(L,((1080-L.width)//2,300),L); arka.save(O+'/arka.png')
# son kart
son=Image.new('RGB',(1080,1920),(0,0,0)); L=logo(900); son.paste(L,((1080-L.width)//2,640),L)
d=ImageDraw.Draw(son); t='RELEASING SOON'; w=d.textlength(t,font=F); d.text(((1080-w)/2,1100),t,font=F,fill=(255,232,70)); son.save(O+'/son.png')
VURUS=G+'/ses/vurus.wav'
# kara: (sure, tik mi). klip: (ilk kare, son kare)
P=[('kara',1.5,False),(1089,1200),(1590,2010),('kara',0.8,True),(2790,3010),('kara',0.8,True),(4300,4700),('kara',0.8,True),(5420,5650),('fischer',5650,5922,2.6+13/60),(7469,7900),(8730,9000),('kara',0.8,True)]
liste=[]
for i,p in enumerate(P):
    c=f'{O}/p{i:02d}.mkv'
    if p[0]=='fischer':      # olum + Fischer, son kare biraz bekler; muzik (oyunun sakin dongusu) sessizlikten yavasca gelir
        _,a,b,dur=p; n=b-a; D=n/60+dur; bas=2.0
        subprocess.run(['ffmpeg','-v','error','-y','-framerate','60','-start_number',str(a),'-i',T+'/f%08d.png','-ss',f'{a/60:.4f}','-t',f'{n/60:.4f}','-i',T+'/f.wav','-loop','1','-i',O+'/arka.png',
          '-filter_complex',f'[0:v]trim=end_frame={n},tpad=stop_mode=clone:stop_duration={dur},scale=1080:608:flags=neighbor[g];[2:v][g]overlay=0:656:shortest=1,format=yuv420p[v];'
            f'[1:a]aresample=48000,aformat=channel_layouts=stereo,apad=whole_dur={D}[s]',
          '-map','[v]','-map','[s]','-t',f'{D:.4f}','-r','60','-c:v','libx264','-crf','17','-preset','medium','-c:a','pcm_s16le','-ar','48000',c],check=True)
    elif p[0]=='kara':
        sure,tik=p[1],p[2]
        ses=['-i',VURUS] if tik else ['-f','lavfi','-i','anullsrc=r=48000:cl=stereo']
        subprocess.run(['ffmpeg','-v','error','-y','-f','lavfi','-i',f'color=black:s=1080x1920:r=60:d={sure}']+ses+['-filter_complex',f'[1:a]aresample=48000,aformat=channel_layouts=stereo,apad=whole_dur={sure}[s]','-map','0:v','-map','[s]','-t',str(sure),'-pix_fmt','yuv420p','-c:v','libx264','-crf','17','-preset','medium','-c:a','pcm_s16le','-ar','48000',c],check=True)
    else:
        a,b=p[0],p[1]; n=b-a; gir=p[2] if len(p)>2 else 0.0; kaz=p[3] if len(p)>3 else 1.0
        vg=f',fade=t=in:d=0.5' if gir else ''; ag=f'afade=t=in:d={gir}:curve=qsin,' if gir else ''
        subprocess.run(['ffmpeg','-v','error','-y','-framerate','60','-start_number',str(a),'-i',T+'/f%08d.png','-ss',f'{a/60:.4f}','-t',f'{n/60:.4f}','-i',T+'/f.wav','-loop','1','-i',O+'/arka.png',
          '-filter_complex',f'[0:v]trim=end_frame={n},scale=1080:608:flags=neighbor[g];[2:v][g]overlay=0:656:shortest=1{vg},format=yuv420p[v];[1:a]volume={kaz},{ag}afade=t=out:st={n/60-0.02:.3f}:d=0.02[s]',
          '-map','[v]','-map','[s]','-frames:v',str(n),'-r','60','-c:v','libx264','-crf','17','-preset','medium','-c:a','pcm_s16le','-ar','48000',c],check=True)
    liste.append(c)
# son kart: tik ile birden gelir
c=f'{O}/p99.mkv'
subprocess.run(['ffmpeg','-v','error','-y','-loop','1','-framerate','60','-i',O+'/son.png','-i',VURUS,
  '-filter_complex','[0:v]format=yuv420p[v];[1:a]aresample=48000,aformat=channel_layouts=stereo,apad=whole_dur=3.5[s]','-map','[v]','-map','[s]','-t','3.5','-r','60','-c:v','libx264','-crf','17','-preset','medium','-c:a','pcm_s16le','-ar','48000',c],check=True)
liste.append(c)
open(O+'/liste.txt','w').write(''.join(f"file '{x}'\n" for x in liste))
PAT=1.26; MZ=G+'/ses/muzik_savas.ogg'; SK=O+'/sakin_dongu.wav'
olay=[]; t=0.0; pos=PAT
for p in P:
    if p[0]=='kara': t+=p[1]; continue
    if p[0]=='fischer':
        D=(p[2]-p[1])/60+p[3]; bas=2.0; olay.append(('sakin',t+bas,D-bas)); t+=D; pos=PAT; continue
    d=(p[1]-p[0])/60; olay.append(('savas',t,d,pos)); pos+=d; t+=d
girdi=[];fc=[];et=[]
for k,o in enumerate(olay):
    if o[0]=='savas':
        girdi+=['-i',MZ]; fc.append(f'[{k}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=start={o[3]:.4f}:duration={o[2]:.4f},asetpts=PTS-STARTPTS,volume=0.71,afade=t=out:st={o[2]-0.02:.4f}:d=0.02,adelay={int(o[1]*1000)}:all=1[m{k}]')
    else:
        girdi+=['-i',SK]; fc.append(f'[{k}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=duration={o[2]:.4f},asetpts=PTS-STARTPTS,volume=0.5*t*t*t/{o[2]**3:.4f}:eval=frame,adelay={int(o[1]*1000)}:all=1[m{k}]')
    et.append(f'[m{k}]')
fc.append(''.join(et)+f'amix=inputs={len(et)}:normalize=0[m]')
subprocess.run(['ffmpeg','-v','error','-y']+girdi+['-filter_complex',';'.join(fc),'-map','[m]','-ac','2','-ar','48000',O+'/muzik.wav'],check=True)
subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',O+'/liste.txt','-c','copy',O+'/ham.mkv'],check=True)
subprocess.run(['ffmpeg','-v','error','-y','-i',O+'/ham.mkv','-i',O+'/muzik.wav','-filter_complex','[0:a][1:a]amix=inputs=2:normalize=0:duration=first[s]','-map','0:v','-map','[s]','-c:v','copy','-c:a','aac','-b:a','192k','-ar','48000','-movflags','+faststart','/home/yrslf/gotham-exe/promo/gothamtale_tiktok.mp4'],check=True)
