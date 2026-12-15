"""sesler/ham icindeki kesitlerden replikleri keser -> sesler/temiz/*.ogg, sonra efektli -> oyun/ses/*.ogg (iyi_levy_* efektsiz)
Saniyeler videonun kendi saniyesi; dosya adi <video>_<t>, kesit t-4'ten baslar. Uclar en sessiz ana kaydirilir."""
import os,subprocess,array,math,shutil,sys
from levy_efekt import efektle
K=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');H=K+'/sesler/ham/';O=K+'/sesler/temiz/';SON=K+'/oyun/ses/'
L='''
levy_kale phs85SZpNWM_751 752.20 754.35
levy_saldiri_2 O3wI1Bddf4E_730 732.40 734.90
levy_saldiri_3 sww9tt3blpk_3178 3180.10 3181.60
levy_saldiri_1 acDZk-h9R0U_1448 1449.95 1451.50
levy_hasar_1 VoQgbxPQd-Q_1016 1016.78 1018.35
levy_hasar_2 acDZk-h9R0U_1448 1445.00 1446.80
levy_kacis_3 acDZk-h9R0U_1448 1460.12 1461.30
levy_feda_1 VoQgbxPQd-Q_1016 1016.78 1018.35
levy_feda_2 C3MFDoaD0Xs_697 699.55 703.10
levy_feda_p acDZk-h9R0U_1448 1451.50 1453.15
levy_feda_q -m33dn_3sNQ_1403 1404.92 1407.00
levy_kacis_1 XF7VTZa8znY_572 573.32 574.98
levy_kacis_2 VwpccleAseM_684 685.66 686.62
levy_red_1 8GRbAIaqsD4_1845 1846.22 1847.88
levy_11fil N-1xEWHgt38_1542 1541.70 1543.10
levy_son acDZk-h9R0U_1448 1446.86 1448.95
levy_giris tsDJLUL-vo4_486 486.45 487.74
levy_saldiri_4 sww9tt3blpk_632 632.35 633.52
levy_saldiri_5 sww9tt3blpk_539 538.40 539.95
levy_saldiri_6 XF7VTZa8znY_2594 2593.92 2594.85
levy_hasar_3 sww9tt3blpk_655 655.18 656.15
levy_hasar_4 XF7VTZa8znY_867 865.13 866.30
levy_hasar_5 XF7VTZa8znY_346 345.75 346.80
levy_red_2 sww9tt3blpk_935 933.98 936.35
levy_feda_3 N-1xEWHgt38_1407 1407.58 1410.55
levy_feda_4 sww9tt3blpk_1663 1667.00 1668.78
levy_feda_5 VoQgbxPQd-Q_1564 1563.98 1565.55
levy_feda_6 sww9tt3blpk_786 786.05 789.05
levy_feda_b XF7VTZa8znY_2639 2638.38 2640.10
levy_feda_n -m33dn_3sNQ_482 481.40 482.95
levy_feda_q_2 -m33dn_3sNQ_252 252.02 253.80
levy_kapan sww9tt3blpk_273 273.08 274.52
levy_korkak R_DbzVz_1bo_214 222.86 223.50
levy_motor_ac B9nOHjdtJG8_199 198.97 200.82
levy_hile _7sHdxptKZE_1115 1115.50 1117.28
levy_gecis_1 pXSVNgRAodU_280 279.68 281.82
levy_gecis_2 eMuJ4LB2T5o_419 419.52 420.44
levy_terfi Ob3Ix4baMPg_315 315.32 316.75
levy_cek_1 BEhOv3e0Fdg_1758 1758.50 1761.40
levy_cek_2 ebXXxoZ_DoE_1375 1375.02 1378.30
levy_motor -Kp5nPFz8mo_1621 1620.05 1625.80
levy_iki A1eIVz_QYsw_2037 2034.25 2037.02
levy_az_1 A1eIVz_QYsw_2037 2037.00 2038.36
levy_az_2 IPbZ5cKHixU_1014 1014.45 1015.75
levy_neydi R_DbzVz_1bo_1567 1566.84 1568.40
levy_feda_q_3 XF7VTZa8znY_845 844.44 846.40
levy_bitti_1 BEhOv3e0Fdg_873 873.48 874.80
levy_bitti_2 CWYRHB4MX-k_1905 1905.66 1906.34
levy_bitti_3 A1eIVz_QYsw_1726 1726.60 1727.72
levy_sans N4tmP647HqA_651 651.45 652.48
levy_mac_bas C3MFDoaD0Xs_454 453.86 456.50
levy_mac_bar jMkYbVTQdpU_1246 1245.34 1248.20
levy_mac_dusus Ta4ncYgb5-U_975 974.26 975.86
levy_mac_vur_1 B9nOHjdtJG8_810 810.95 812.00
levy_mac_vur_2 Ob3Ix4baMPg_994 995.42 997.20
levy_mac_vur_3 XF7VTZa8znY_798 797.74 799.30
levy_mac_hic_1 N-1xEWHgt38_625 625.30 626.60
levy_mac_hic_2 A1eIVz_QYsw_1122 1121.34 1122.60
levy_mac_insan DuldllYHBec_1150 1149.94 1152.20
levy_mac_istifa 3YKYQJiTh9c_885 884.14 886.80
levy_mac_yersiz A1eIVz_QYsw_421 420.46 422.50
levy_mac_hamle N-1xEWHgt38_565 565.20 568.40
levy_mac_umur 3YKYQJiTh9c_288 287.62 289.46
levy_mac_vezir pXSVNgRAodU_1771 1770.88 1772.00
levy_mac_ber jMkYbVTQdpU_1375 1375.18 1376.60
levy_mac_son 0kjmdJ6W56Q_1438 1437.12 1440.20
levy_mac_ciglik S2VcbvxJ7Z0_281 280.02 282.40
iyi_levy_uyanis -m33dn_3sNQ_1403 1412.72 1413.40
iyi_levy_kale C3MFDoaD0Xs_697 695.75 699.20
iyi_levy_kanal GvJHCIkPb7g_3158 3158.62 3160.00
'''
R=44100
def db(x): return 20*math.log10(max(x,1)/32768)
for s in L.split('\n'):
    if not s: continue
    if len(sys.argv)>1 and s.split()[0] not in sys.argv[1:]: continue      # yalniz istenenler
    ad,f,a,b=s.split();bas=int(f.rsplit('_',1)[1])-4
    p=array.array('h',subprocess.run(['ffmpeg','-v','error','-i',os.path.abspath(H+f+'.m4a'),'-ac','1','-ar',str(R),'-f','s16le','-'],capture_output=True,check=True).stdout)
    def e(t,w=.02): i=int(t*R);q=p[max(0,i):i+int(w*R)];return math.sqrt(sum(v*v for v in q)/len(q)) if len(q) else 0
    def kay(t,g,i): return min((t+d*.01 for d in range(-g,i)),key=e)
    a0,b0=float(a)-bas,min(float(b)-bas,len(p)/R-.03); a1,b1=kay(a0,12,6),kay(b0,10,12)
    q=p[int(a1*R):int(b1*R)]; rms=math.sqrt(sum(v*v for v in q)/len(q)); g=-15-db(rms)
    subprocess.run(['ffmpeg','-v','error','-y','-f','s16le','-ar',str(R),'-ac','1','-i','-','-af',f'highpass=f=80,volume={g:.1f}dB,alimiter=limit=0.89:level=0,afade=t=in:d=0.012,afade=t=out:st={len(q)/R-.06:.3f}:d=0.06','-c:a','libvorbis','-q:a','5',O+ad+'.ogg'],input=q.tobytes(),check=True)
    print(f'{ad:17} {len(q)/R:.2f}s kazanc {g:+.1f}  uclar {db(e(a1)):.0f}/{db(e(b1-.02)):.0f} dB, ortalama {db(rms):.0f}')
    if ad.startswith('iyi_'):shutil.copy(O+ad+'.ogg',SON)
    else:efektle(O+ad+'.ogg',SON+ad+'.ogg',56,('-c:a','libvorbis','-q:a','5'))
