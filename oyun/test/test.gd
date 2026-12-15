extends Node
## Otomatik deneme: tuslara basar, (istenirse) kacar, ekran goruntusu alir.
## Kullanim: godot --path oyun --fixed-fps 60 res://test/test.tscn -- <senaryo> <cikti_klasoru>
var o; var sen := "tam"; var cik := "/tmp"; var kare := 0; var basili := {}
var cekim := {}; var log_can := []; var tur_say := 0; var son_can := 160; var olsun := false; var kacsin := true
var TEPKI := int(OS.get_environment("GE_TEPKI")) if OS.has_environment("GE_TEPKI") else 4      # kac karede bir karar verir: 15 = insan gibi gec
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: sen = a[0]
	if a.size() > 1: cik = a[1]
	if not sen in ["giris", "olum", "promo", "sec", "gec", "kaybet", "tiktok"]: load("res://betik/savas.gd").tekrar = true
	load("res://betik/savas.gd").baslik = sen == "hikaye"
	seed(int(a[2]) if a.size() > 2 else 7)
	load("res://betik/savas.gd").zor = int(OS.get_environment("GE_ZOR"))
	o = load("res://ana.tscn").instantiate(); add_child(o)
	_sen()
func tus(k: int, bas: bool) -> void:
	if basili.get(k, false) == bas: return
	basili[k] = bas
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = bas; Input.parse_input_event(e)
func vur(k: int) -> void:
	tus(k, true); await get_tree().process_frame; await get_tree().process_frame; tus(k, false); await get_tree().process_frame
func sn(s: float) -> void: await get_tree().create_timer(s).timeout
func cek(ad: String) -> void:
	if DisplayServer.get_name() == "headless": return      # penceresiz modda kare cizilmez, beklerse takilir
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [cik, ad])
func durum(d: int, en := 40.0) -> bool:
	var t := 0.0
	while o.durum != d and t < en:
		if o.durum == 3 and kare % 12 == 0: await vur(KEY_Z)
		await get_tree().process_frame; t += 1.0 / 60
	return o.durum == d
func _tehlike(s, p: Vector2, t: float, serit := true) -> float:      # oyunun gercek hasar alanini kullanir
	var en := 99.0
	var gv: Array = s.guvenli(s.t)
	if serit and not gv.is_empty() and gv[2] > 0.0: en = 9.0 - p.distance_to(gv[0]) * 0.2
	if serit:             # uyari seridi yaninca oradan cekil
		for q in s.seritler(s.t): en = minf(en, s.uzak(p, q[0], q[1]) - q[2] - 3.4)
	for c in s.carpanlar(t): en = minf(en, s.uzak(p, c[0], c[1]) - c[2] - 3.4)
	return en
func _process(_d: float) -> void:
	kare += 1
	if sen == "tam" and not olsun and o.ui.can < 70: o.ui.can = 70
	if o.ui.can != son_can: log_can.append("%.1f:%d" % [kare / 60.0, o.ui.can]); son_can = o.ui.can
	if not sen in ["dene", "kac", "film", "olum", "fischer", "bastan", "promo", "zor", "kaybet", "tiktok"] or o.durum != 5 or not is_instance_valid(o.saldiri): return
	if kare % TEPKI: return
	var s = o.saldiri; var en := -1e9; var yon := Vector2.ZERO
	for a in 25:      # iki adimli yol: once bir yon, sonra ikinci yon
		var v1 := Vector2(a % 5 % 3 - 1, a % 3 - 1) if a < 0 else [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][a % 5] as Vector2
		var v2 := [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][a / 5] as Vector2
		var y: Vector2 = o.sah.yer; var puan := 0.0; var mn := 99.0
		for i in 16:
			var dt := 0.05
			y += (v1 if i < 6 else v2) * 134.0 * dt
			var l: Vector2 = s.kutu.boy / 2 - Vector2(8, 9); y = y.clamp(-l, l)
			mn = minf(mn, _tehlike(s, s.kutu.position + y, s.t + (i + 1) * dt * s.hiz, i > 11) + i * 0.15)
		if not kacsin: mn = -mn
		puan = minf(mn, 9.0) * 10.0 - y.length() * 0.05 - v1.length() * 0.2
		if s.has_method("kipirda") and s.kipirda(s.t):      # zugzwang: duran vurulur
			var e: Vector2 = s.kutu.boy / 2 - Vector2(8, 9); if ((o.sah.yer + v1 * 3.0) as Vector2).clamp(-e, e).distance_to(o.sah.yer) < 2.0: puan -= 80.0
		if puan > en: en = puan; yon = v1
	tus(KEY_LEFT, yon.x < 0); tus(KEY_RIGHT, yon.x > 0); tus(KEY_UP, yon.y < 0); tus(KEY_DOWN, yon.y > 0)
func _olum() -> void:          # tanitim videosu: konusma, 1. tur, sonra 11 Bishops ile olum
	for i in 6:
		while o.giris_metin == "" or o.giris_harf < o.giris_metin.length(): await get_tree().process_frame
		await sn(0.85); await vur(KEY_Z); await sn(0.05)
	await durum(1); await sn(1.3); await vur(KEY_RIGHT); await sn(0.45); await vur(KEY_Z); await sn(0.5); await vur(KEY_DOWN); await sn(0.5); await vur(KEY_Z)
	await durum(5); kacsin = false
	while o.durum == 5:
		if o.ui.can <= 90: kacsin = true
		await get_tree().process_frame
	for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
	kacsin = false; await durum(1); await sn(1.2)
	await vur(KEY_RIGHT); await sn(0.35); await vur(KEY_Z); await sn(0.5); await vur(KEY_RIGHT); await sn(0.6); await vur(KEY_Z)
	while o.durum != 3: await get_tree().process_frame
	await sn(1.9); await vur(KEY_Z)
	print("olum: ", await durum(6, 40.0)); await sn(9.5)
static var yari := 0
func _yari() -> void:          # 4. turda ol, "From turn 3" sec, gercekten 3. turdan mi basliyor
	yari += 1; await durum(1)
	if yari == 2: print("yaridan: tur=%d mittens=%d su=%d can=%d muzik=%s kesim=%.0f" % [o.tur, o.mittens, o.esya.water, o.ui.can, o.ses.muzik.playing, o.ses.bogaz.cutoff_hz]); get_tree().quit(); return
	o.tur = 2; o.esya.water = 1; o.mittens = 1; await o._tur_arasi(); o.tur = 4; o.ui.can = 1; o.ui.secili = 0; await vur(KEY_Z)
	await durum(6, 60.0); while not o.son.get("sec", false): await get_tree().process_frame
	await sn(0.3); await vur(KEY_RIGHT); await sn(0.2); await cek("yari"); await vur(KEY_Z)
func _sen() -> void:
	if sen == "replik":          # her repligi oyundaki yerinde caldirir: FIGHT, MERCY, 11 Bishops, feda
		kacsin = false
		for e in ["fight", "mercy", "act1", "item3"]:
			await durum(1); await sn(0.8); o._eylem(e)
			while o.durum != 5: 
				if o.durum == 3 and o.ui.bitti(): await sn(1.6); await vur(KEY_Z)
				await get_tree().process_frame
			await sn(5.0); o.ui.can = 160; o.saldiri.t = 999.0
			while o.durum == 5: await get_tree().process_frame
		await durum(1); await sn(1.0); get_tree().quit(); return
	if sen == "yari": await _yari(); return
	if sen == "gec":          # zorluk ekraninin gecisleri kare kare: gezinme, sonra GE_ZOR secimi
		for i in 5: await sn(0.12); await cek("gc_a%02d" % i)
		for k in [KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_UP]:
			await sn(0.35); await vur(k)
			for i in 3: await cek("gc_b%d_%02d" % [k % 10, i]); await sn(0.05)
		for k in {0: [], 1: [KEY_RIGHT, KEY_RIGHT], 2: [KEY_LEFT], 3: [KEY_RIGHT], 4: [KEY_DOWN]}[int(OS.get_environment("GE_ZOR"))]: await sn(0.3); await vur(k)
		await sn(0.5); await vur(KEY_Z)
		for i in 16: await cek("gc_c%02d" % i); await sn(0.06 if i < 12 else 0.5)
		while o.durum != 5 and o.durum != 1:
			if o.durum == 0 or o.durum == 8: await vur(KEY_Z)
			await get_tree().process_frame
		print("GEC tamam zor=%d" % o.zor); get_tree().quit(); return
	if sen == "sec":          # zorluk ekrani: GE_ZOR secilir, giris baslayana kadar
		var z := int(OS.get_environment("GE_ZOR"))
		await sn(1.0); await cek("sec_a"); await vur(KEY_RIGHT); await sn(0.6); await cek("sec_b")
		if z != 1: await vur(KEY_LEFT); await sn(0.3)
		if z == 2: await vur(KEY_LEFT); await sn(0.4); await cek("sec_e"); await vur(KEY_Z); await sn(1.9); await cek("sec_f"); await sn(2.2); await cek("sec_g")
		if z != 2: await vur(KEY_Z); await sn(1.3); await cek("sec_c")
		while o.durum != 0: await get_tree().process_frame
		while o.durum != 1:
			if o.durum == 0: await vur(KEY_Z)
			await get_tree().process_frame
		await sn(1.6); await cek("sec_h"); print("SEC tamam zor=%d" % o.zor); get_tree().quit(); return
	if sen == "hiz":          # 7. tur (lazer) sirasinda kare basina islemci suresi; --fixed-fps OLMADAN, basliksiz
		await durum(1); o.tur = 7; o._eylem("defend"); await durum(5)
		var l := []; var e := Time.get_ticks_usec(); var bas := e
		while o.durum == 5 and Time.get_ticks_usec() - bas < 14000000:
			o.ui.max_can = 999; o.ui.can = 999; await get_tree().process_frame
			var n := Time.get_ticks_usec(); l.append((n - e) / 1000.0); e = n
		l.sort(); print("HIZ ortanca %.2f ms  p95 %.2f  p99 %.2f  kare %d" % [l[l.size() / 2], l[int(l.size() * 0.95)], l[int(l.size() * 0.99)], l.size()]); get_tree().quit(); return
	if sen == "goz":
		await durum(1); o.tur = 7; o._eylem("defend"); await durum(5)
		while o.durum == 5 and o.saldiri.t < 5.0: await get_tree().process_frame
		while o.levy.kararma < 0.9: await get_tree().process_frame
		await sn(0.1); await cek("goz_a"); await sn(0.25); await cek("goz_b"); get_tree().quit(); return
	if sen == "hazir":
		while not o.hazir: await get_tree().process_frame
		await sn(0.5); await cek("h_a"); await durum(5); o.saldiri.t = 999.0
		while o.ui.yok.size() < 2: await get_tree().process_frame
		await cek("h_b"); await durum(1); await sn(0.6); await cek("h_c"); await vur(KEY_RIGHT); await vur(KEY_Z); await durum(5); print("HAZIR tamam tur=%d secili=%d" % [o.tur, o.ui.secili]); get_tree().quit(); return
	if sen == "lazer":
		await durum(1); o.ui.tp = 80.0; await sn(0.8); o.tur = 2; o._tur_arasi()
		while o.yut.t > 1.0: await get_tree().process_frame
		await sn(0.07); await cek("lz_a"); await sn(0.25); await cek("lz_b"); await durum(1); print("LAZER tp=%.0f durum=%d tur=%d" % [o.ui.tp, o.durum, o.tur]); get_tree().quit(); return
	if sen == "bar":      # TP bari parcalanir + Mittens bardan cikip girer + Stockfish menude vurur: kare kare
		await durum(1); o.ui.tp = 80.0; await sn(0.8); o.tur = 2; o._tur_arasi()
		while o.yut.t > 1.0 or not o.yut.visible: await get_tree().process_frame
		for i in 14: await sn(0.18); await cek("br_a%02d" % i)
		while o.durum != 1:
			if o.durum == 3 and o.ui.bitti(): await vur(KEY_Z)
			await get_tree().process_frame
		await cek("br_a99"); o.ui.tp = 70.0; o.ui.can = 60; o.mittens = 1; await sn(0.3); _git(1, 2)
		while not o.mitt.visible: await get_tree().process_frame
		for i in 8: await cek("br_b%02d" % i); await sn(0.05)
		while o.durum != 3 or not o.ui.bitti(): await get_tree().process_frame
		await vur(KEY_Z)
		for i in 7: await cek("br_c%02d" % i); await sn(0.035)
		get_tree().quit(); return
	if sen == "son":      # VS Stockfish'in son saniyeleri: taslar donar, 0.00, beraberlik
		await durum(1); o.tur = 6; o.ui.can = 120; o.ui.secili = 4; await vur(KEY_Z); await durum(5)
		while o.saldiri.donuk < 0.0: o.ui.can = 120; await get_tree().process_frame
		for i in 5: await cek("sn_%02d" % i); await sn(0.35)
		for i in 400:
			if o.durum == 6 and o.son.get("sec", false): break
			if o.durum == 3 and o.ui.bitti(): await vur(KEY_Z)
			elif o.durum == 1: await sn(0.6); await cek("sn_10"); o.ui.secili = 3; await vur(KEY_Z)
			await sn(0.15)
		await sn(1.5); await cek("sn_20"); get_tree().quit(); return
	if sen == "pon":
		await durum(1); o.tur = 5; o.ui.can = 90
		for i in 12: await sn(0.28); await cek("pn_%02d" % i)
		get_tree().quit(); return
	if sen == "dene": await _dene(); return
	if sen == "promo": await _promo(); return
	if sen == "kaybet": await _kaybet(); return
	if sen == "tiktok": await _tiktok(); return
	if sen == "zor": await _zor(); return
	if OS.has_environment("GE_BASTUR"):
		o.tur = int(OS.get_environment("GE_BASTUR"))
		if o.tur >= 5: o.magnus.yorgun = true; o.ui.max_can = o.YORGUN_CAN[o.tur]; o.ui.can = o.ui.max_can; o.ui.can_yumusak = o.ui.can
	if sen == "olum": await _olum(); print("can kaydi: ", log_can); get_tree().quit(); return
	if sen == "giris":
		await sn(1.4); await cek("giris_1")
		for i in 6: await vur(KEY_Z); await sn(0.2); await vur(KEY_Z); await sn(0.3)
	if sen != "hazir": await durum(1)
	if sen == "giris" or sen == "tam":
		await sn(1.0); await cek("01_menu")
		await vur(KEY_RIGHT); await sn(0.1); await vur(KEY_Z); await sn(0.3); await cek("02_act")
		await vur(KEY_DOWN); await sn(0.15); await vur(KEY_Z)
		await sn(0.35); await cek("03_firlat"); await sn(0.75); await cek("04_havada")
		while o.levy.kararma < 0.5: await get_tree().process_frame
		await sn(0.08); await cek("05_yut"); await sn(0.3); await cek("06_kirilma")
		while not o.kutu.visible: await get_tree().process_frame
		await sn(0.22); await cek("07_kutu_a"); await sn(0.35); await cek("08_kutu_b")
		await durum(5); await sn(0.42); await cek("09_uyari"); await sn(0.33); await cek("10_tek")
		for i in 9: await sn(0.62); await cek("11_cicek_%d" % i)
		if sen == "giris": get_tree().quit(); return
		while not o.kutu.kapaniyor and o.durum != 6: await get_tree().process_frame
		for i in 6: await sn(0.16); await cek("K_%d" % i)
		if o.durum != 6:
			await durum(1); await sn(0.8); await cek("12_menu2")
			o.ui.tp = 60.0
			await vur(KEY_Z); await sn(0.2); await vur(KEY_DOWN); await vur(KEY_DOWN); await sn(0.1); await vur(KEY_Z)
			await sn(1.15); await cek("13_mittens"); await sn(0.35); await cek("13_iyi"); await sn(2.0); await vur(KEY_Z); await durum(5); await sn(0.3); await cek("13b")
		olsun = true; o.ui.can = 1
		await durum(6, 30.0); await sn(0.6); await cek("14_son_a"); await sn(1.6); await cek("15_son_b"); await sn(1.45); await cek("16_son_c"); await sn(3.0); await cek("17_son_d")
	if sen == "film":
		await sn(1.3); await vur(KEY_RIGHT); await sn(0.45); await vur(KEY_Z); await sn(0.5); await vur(KEY_DOWN); await sn(0.5); await vur(KEY_Z)
		await durum(5)
		while o.durum == 5: await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		await durum(1); await sn(1.6)
	if sen in ["fischer", "bastan"]: await _sonuna(); return
	if sen == "kac":
		for i in int(OS.get_environment("GE_TUR") if OS.has_environment("GE_TUR") else "3"):
			await durum(1); o.ui.secili = 4; await vur(KEY_Z); await durum(5)
			while o.durum == 5: await get_tree().process_frame
			print("tur %d bitti can=%d tp=%.0f" % [o.tur, o.ui.can, o.ui.tp])
			for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
			if o.durum == 6: break
	print("can kaydi: ", log_can); get_tree().quit()

## fischer: GE_BASTUR turunda yorgunken olur -> Fischer -> Rook Sacrifice -> 1-0.  bastan: 1. turdan hic olmeden sona.
func _sonuna() -> void:
	kacsin = sen == "bastan" or o.tur > 8
	var gor := ""; var tt := 0.0
	while true:
		await get_tree().process_frame; tt += 1.0 / 60
		if o.olumsuz: kacsin = true
		var ad: String = "%d/%d/%d" % [o.durum, o.tur, int(o.son.get("a", -1))]
		if ad != gor: gor = ad; tt = 0.0; print("%.1fs durum=%d tur=%d son=%d can=%d/%d tp=%.0f kesim=%.0f" % [kare / 60.0, o.durum, o.tur, int(o.son.get("a", -1)), o.ui.can, o.ui.max_can, o.ui.tp, o.ses.bogaz.cutoff_hz])
		if tt > 60.0: print("TAKILDI"); break
		if o.durum != 5: for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		if o.durum == 3 and o.ui.bitti(): await cek("yazi_%02d_%d" % [o.tur, kare]); await sn(0.7); await vur(KEY_Z)
		elif o.durum == 7 and o.giris_metin != "" and o.giris_harf >= o.giris_metin.length(): await sn(0.9); await vur(KEY_Z)
		elif o.durum == 1:
			await sn(0.9)
			await cek("menu_%d%s" % [o.tur, "_s" if o.olumsuz else ""])
			if o.olumsuz: o.ui.secili = 1; await vur(KEY_Z); await sn(1.3); await cek("rook"); await vur(KEY_Z)
			elif o.zor == 4 and o.ui.yok.is_empty() and o.ui.can <= 90 and (o.mittens > 0 and o.ui.tp >= 50.0 or o.esya.water > 0):
				if o.mittens > 0 and o.ui.tp >= 50.0: await _git(1, 2)
				else: await _git(2, 0)
			else: o.ui.secili = 3 if o.ui.yok.size() else 4; await vur(KEY_Z)
		elif o.durum == 6 and o.son.get("sec", false): await sn(4.0 if sen == "tiktok" else 1.5); await cek("bitis"); break
	print("can kaydi: ", log_can); get_tree().quit()

## dene: GE_SAL="cek,2" saldirisini tek basina oynatir, goruntu alir. GE_YARDIM=1: Engine yardimi acik.
func _dene() -> void:
	var p := OS.get_environment("GE_SAL").split(","); await durum(1)
	o.AYAR_DENE = [[p[0], int(p[1]), false]]; o.ui.max_can = 999; o.ui.can = 999
	if OS.has_environment("GE_YARDIM"): o.yardim.acik = true
	if OS.has_environment("GE_BALIK"): o.balik.gor_h = 1.0
	o.ui.secili = 4; await vur(KEY_Z); await durum(5)
	var i := 0
	if o.zor == 4: o.tur = int(p[1]) + 1; o.ui.max_can = 160; o.ui.can = 110
	while o.durum == 5 and i < (int(OS.get_environment("GE_ADET")) if OS.has_environment("GE_ADET") else 14):
		await sn(float(OS.get_environment("GE_ARA")) if OS.has_environment("GE_ARA") else 0.31); await cek("%s_%02d" % [p[0], i]); i += 1
	get_tree().quit()

## promo: girisle birlikte bastan sona, insan gibi secerek: butun hamleler gorunur.
func _git(dugme: int, satir := -1) -> void:      # menude imleci gezdirerek sec
	while o.ui.secili != dugme: await vur(KEY_RIGHT if o.ui.secili < dugme else KEY_LEFT); await sn(0.2)
	await sn(0.3); await vur(KEY_Z)
	if satir < 0: return
	await sn(0.45)
	while o.ui.liste_sec % 3 != satir % 3: await vur(KEY_DOWN); await sn(0.28)
	if satir >= 3: await vur(KEY_RIGHT); await sn(0.28)
	await sn(0.55); await vur(KEY_Z)
func _promo() -> void:
	var gor := ""; var tt := 0.0
	while true:
		await get_tree().process_frame; tt += 1.0 / 60
		var ad := "%d/%d/%d" % [o.durum, o.tur, int(o.son.get("a", -1))]
		if ad != gor: gor = ad; tt = 0.0; print("%.1fs durum=%d tur=%d son=%d can=%d/%d tp=%.0f" % [kare / 60.0, o.durum, o.tur, int(o.son.get("a", -1)), o.ui.can, o.ui.max_can, o.ui.tp])
		if tt > 60.0: print("TAKILDI"); break
		if o.durum != 5: for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		if o.durum == 3 and o.ui.bitti(): await sn(1.1); await vur(KEY_Z)
		elif o.durum == 8 and o.sec_t > 0.8 and o.korkak < 0.0: await vur(KEY_RIGHT); await sn(1.2); await vur(KEY_Z); await sn(0.5)
		elif o.durum in [0, 7] and o.giris_metin != "" and o.giris_harf >= o.giris_metin.length(): await sn(1.15); await vur(KEY_Z)
		elif o.durum == 1:
			await sn(1.3)
			if o.olumsuz: await _rook(); continue
			if o.tur < 5 and o.ui.can <= 70:
				if o.ui.tp >= 50.0 and o.mittens > 0: await _git(1, 2); continue
				if o.esya.water > 0: await _git(2, 0); continue
			match o.tur:
				1, 6: await _git(1, 1)
				2: await _git(2, 3)
				3: await _git(0)
				4: await _git(3)
				5: await _git(1, 2 if o.ui.tp >= 50.0 and o.mittens > 0 else 1)
				7: await _git(4)
				_: await _git(1, 1)
		elif o.durum == 6 and o.son.get("sec", false): await sn(5.0); break
	print("can kaydi: ", log_can); get_tree().quit()
func _rook() -> void:
	while o.ui.secili != 1: await vur(KEY_RIGHT if o.ui.secili < 1 else KEY_LEFT); await sn(0.25)
	await sn(0.4); await vur(KEY_Z); await sn(1.8); await vur(KEY_Z)

## zor: 1-7. turlar + son atak; can bitmez, her turda kac kez vuruldugu yazilir (kacilabilir mi).
func _zor() -> void:
	var r := []
	for i in (6 if o.zor == 4 else 8):
		await durum(1)
		if i == 7: o.olumsuz = true
		else: o.tur = i + 1
		o.ui.secili = 4; await vur(KEY_Z); await durum(5)
		var n := 0; var e := 0.0; var t0 := kare
		while o.durum != 1 and o.durum != 3 and o.durum != 6:
			o.ui.max_can = 9999; o.ui.can = 9999; o.coktu = false
			if o.sah.dokunulmaz > e + 0.3: n += 1
			e = o.sah.dokunulmaz; await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		r.append("%d(%.0fs)" % [n, (kare - t0) / 60.0])
	print("VURUS ", r); get_tree().quit()

## kaybet: promo klibi. Hard -> Coward, 1. turda tas firlatir ve kacar, 2. turda 11 Bishops oynar ve olur.
func _kaybet() -> void:
	TEPKI = 10
	while o.durum != 8 or o.sec_t < 1.4: await get_tree().process_frame
	await vur(KEY_RIGHT); await sn(0.9); await vur(KEY_LEFT); await sn(0.6); await vur(KEY_Z)
	while o.durum != 0: await get_tree().process_frame
	while o.durum == 0:
		if o.giris_metin != "" and o.giris_harf >= o.giris_metin.length(): await sn(0.45); await vur(KEY_Z)
		await get_tree().process_frame
	for i in 2:
		while o.durum != 1:
			if o.durum == 3 and o.ui.bitti(): await sn(0.9); await vur(KEY_Z)
			await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		await sn(1.1)
		if i == 0: await _git(1, 1)
		else: await _git(2, 3)
		while o.durum != 5:
			if o.durum == 3 and o.ui.bitti(): await sn(1.0); await vur(KEY_Z)
			await get_tree().process_frame
		print("%.1fs saldiri %d can=%d" % [kare / 60.0, i + 1, o.ui.can])
		while o.durum == 5:
			if i == 1 and o.saldiri.t > 1.6: kacsin = false; TEPKI = 5
			await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		if o.durum == 6: break
	print("%.1fs KAYBETTI=%s tur=%d" % [kare / 60.0, o.durum == 6, o.tur])
	if o.durum == 6:
		while not o.son.get("sec", false): await get_tree().process_frame
		await sn(3.0)
	print("can kaydi: ", log_can); get_tree().quit()

## tiktok: Hard, 1. tur kacar, 2. tur 11 Bishops ile olur -> "See you in the next video" -> Play again ->
## "Welcome back to Guess the Elo" -> 6. tur yorgunken olur -> Fischer -> Stockfish -> Rook -> 1-0. ISARET satirlari kurgu icin.
static var asama := 0
func _isaret(ad: String) -> void: print("ISARET %s %d" % [ad, Engine.get_frames_drawn()])
func _tiktok() -> void:
	if asama == 1:
		asama = 2; _isaret("tekrar_basla")
		while o.durum != 1: await get_tree().process_frame
		_isaret("tekrar_menu"); await sn(3.2)
		o.tur = 6; o.magnus.yorgun = true; o.ui.max_can = o.YORGUN_CAN[6]; o.ui.can = 40; o.ui.can_yumusak = 40.0
		_izle(); await _sonuna(); return
	asama = 1; TEPKI = 10; _izle()
	while o.durum != 8 or o.sec_t < 1.4: await get_tree().process_frame
	_isaret("zorluk"); await vur(KEY_RIGHT); await sn(0.9); await vur(KEY_LEFT); await sn(0.6); await vur(KEY_Z)
	while o.durum != 0: await get_tree().process_frame
	_isaret("giris")
	while o.durum == 0:
		if o.giris_metin != "" and o.giris_harf >= o.giris_metin.length(): await sn(0.45); await vur(KEY_Z)
		await get_tree().process_frame
	for i in 2:
		while o.durum != 1:
			if o.durum == 3 and o.ui.bitti(): await sn(0.9); await vur(KEY_Z)
			await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		_isaret("menu%d" % (i + 1)); await sn(1.1)
		if i == 0: await _git(1, 1)
		else: await _git(2, 3)
		while o.durum != 5:
			if o.durum == 3 and o.ui.bitti(): await sn(1.0); await vur(KEY_Z)
			await get_tree().process_frame
		_isaret("saldiri%d" % (i + 1))
		while o.durum == 5:
			if i == 1 and o.saldiri.t > 1.6: kacsin = false; TEPKI = 5
			await get_tree().process_frame
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
		if o.durum == 6: break
	_isaret("olum")
	while not o.son.get("sec", false): await get_tree().process_frame
	_isaret("olum_yazi"); await sn(2.6); await vur(KEY_Z)
var _gor := -1
func _izle() -> void:      # her durum degisimini kare numarasiyla yazar
	while is_instance_valid(o):
		if o.durum != _gor: _gor = o.durum; print("DURUM %d tur=%d can=%d kare=%d" % [o.durum, o.tur, o.ui.can, Engine.get_frames_drawn()])
		await get_tree().process_frame
