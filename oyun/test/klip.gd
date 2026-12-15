extends "res://test/test.gd"
## Promo kaydi: sahneleri ham kare olarak (<ad>.rgb) ve her karenin konum bilgisini + calan sesleri (<ad>.txt) yazar.
## godot --path oyun --fixed-fps 60 --disable-vsync --audio-driver Dummy res://test/klip.tscn -- <senaryo> <klasor> <tohum> <ad>
## Muzik ve sesler goruntuye katilmaz; araclar/promo.py hepsini kurguda yeniden dizer.
var ad := ""; var ham: FileAccess; var bil: FileAccess; var kay := false; var n := 0; var onayla := 0.0; var okundu := 0.0
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var s := a[0]; cik = a[1]; ad = a[3] if a.size() > 3 else s
	load("res://betik/savas.gd").tekrar = not s.begins_with("sec") and not s.begins_with("hikaye") and s != "david"; load("res://betik/savas.gd").baslik = s.begins_with("hikaye") or s == "david"
	seed(int(a[2]) if a.size() > 2 else 7); load("res://betik/savas.gd").zor = int(OS.get_environment("GE_ZOR"))
	ham = FileAccess.open("%s/%s.rgb" % [cik, ad], FileAccess.WRITE); bil = FileAccess.open("%s/%s.txt" % [cik, ad], FileAccess.WRITE)
	sen = "film"; o = load("res://ana.tscn").instantiate(); add_child(o)
	o.ses.child_entered_tree.connect(_ses); RenderingServer.frame_post_draw.connect(_kare)
	await call("s_" + s)
	kay = false; await get_tree().process_frame
	print("KLIP %s kare=%d" % [ad, n]); get_tree().quit()
func _ses(p: Node) -> void:
	if kay and p is AudioStreamPlayer and p.stream: bil.store_line("S %d %s %.3f %.1f" % [n, p.stream.resource_path.get_file(), p.pitch_scale, p.volume_db])
func _v(p: Vector2) -> String: return "%.1f %.1f" % [(o.ofs.x if o.mobil.acik else 0.0) + p.x * o.scale.x, (o.ofs.y if o.mobil.acik else 0.0) + p.y * o.scale.y]
func _kare() -> void:
	if not kay: return
	if n > 60 * 170: print("SINIR"); get_tree().quit(); return      # takilirsa diski doldurmasin
	var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8)
	if n == 0: bil.store_line("B %d %d" % [g.get_width(), g.get_height()])
	ham.store_buffer(g.get_data())
	bil.store_line("M %d %d %.1f %.2f %d" % [n, mk, o.ses.bogaz.cutoff_hz, o.ses.muzik.volume_db, int(o.ses.muzik.playing)])      # muzik: baslayali kac kare, bogukluk, ses
	bil.store_line("K %d %d %d %d L %s F %s K %s S %s T %s" % [n, o.durum, o.tur, o.ui.can, _v(o.levy.position), _v(o.balik.position), _v(o.kutu.position), _v(o.sah.position), _v(o.firlatma.p) if o.firlatma.has("p") else "-1 -1"])
	n += 1
var mk := -1      # savas muzigi basladigindan beri gecen kare
func _process(d: float) -> void:
	super(d)
	if o and o.ses.muzik.playing: mk += 1
	if o and o.mobil and o.mobil.acik:
		var b := {}
		for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: if basili.get(k, false): b[k] = true
		o.mobil.basili = b
	if o and not o.kaciyor(): for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
	if onayla > 0.0 and o.durum in [0, 3, 7]:      # yazi bitince kendiliginden onayla
		var bt: bool = o.ui.bitti() if o.durum == 3 else o.giris_metin != "" and o.giris_harf >= o.giris_metin.length()
		okundu = okundu + d if bt else 0.0
		if okundu > onayla: okundu = 0.0; vur(KEY_Z)
func _ac() -> void: kay = true
func _bek(d: int) -> void: while o.durum != d: await get_tree().process_frame
func _cev(a: String, v: String) -> String: return OS.get_environment(a) if OS.has_environment(a) else v
func _hemen() -> void:      # menuyu atlayip dogrudan saldiriya
	o.ui.menu_acik = false; o.ui.liste = []; o.durum = 4; o._saldiri()
func s_sal() -> void:      # GE_SAL=ad,zorluk  GE_SURE=sn
	var p := _cev("GE_SAL", "kale,2").split(","); await durum(1); await sn(0.6)
	o.AYAR_DENE = [[p[0], int(p[1]), false]]; o.tur = int(_cev("GE_TUR", "4")); o.ui.can = int(_cev("GE_CAN", "140")); o.ui.can_yumusak = o.ui.can; o.ui.tp = 40.0
	_ac(); await sn(0.2); _hemen(); await _bek(5)
	var t0 := kare
	while o.durum == 5 and (kare - t0) / 60.0 < float(_cev("GE_SURE", "12")): await get_tree().process_frame
	await sn(0.4)
func s_feda() -> void:      # menuden feda, sonra arka arkaya dort feda daha
	onayla = 0.5; await durum(1); await sn(0.8); _ac(); await sn(0.3); o.AYAR_DENE = [["kale", 0, true]]; await _git(1, 1)
	await _bek(5); o.saldiri.t = 999.0; await _bek(1); onayla = 0.0; await sn(0.2); o.durum = 4
	for i in 4: await o._feda()
func s_mitt() -> void:
	await durum(1); o.ui.tp = 80.0; o.ui.can = 40; o.ui.can_yumusak = 40.0; o.magnus.yorgun = false; await sn(0.8); _ac(); await sn(0.3); await _git(1, 2)
	await _bek(3); while not o.ui.bitti(): await get_tree().process_frame
	await sn(0.5); await vur(KEY_Z); await sn(1.6)
func s_lazer() -> void:
	onayla = 0.6; await durum(1); o.ui.tp = 90.0; await sn(0.8); _ac(); o.tur = 2; o._tur_arasi(); await _bek(1); await sn(0.5)
func s_fil11() -> void:
	onayla = 0.7; await durum(1); o.ui.can = int(_cev("GE_CAN", "70")); o.ui.can_yumusak = o.ui.can; await sn(0.8); _ac(); await sn(0.3); o.AYAR_DENE = [[_cev("GE_SAL", "fil"), 3, false]]; await _git(2, 3)
	await _bek(5); await sn(3.0); kacsin = false
	while o.durum != 6 and n < 60 * 40: await get_tree().process_frame
	if o.durum == 6: while not o.son.get("sec", false): await get_tree().process_frame
	await sn(1.5)
func s_ready() -> void:      # GE_ZOR=1: READY, ilk saldiri, butun dugmeleri lazerler
	onayla = 0.6; o.AYAR_DENE = [["kale", 2, true], ["cek", 1, true]]
	while not o.hazir: await get_tree().process_frame
	_ac(); await _bek(5); while o.durum == 5: await get_tree().process_frame
	await _bek(1); await sn(1.2)
func s_fischer() -> void:      # Fischer'in gelisi + son atak (Impossible / True Levy)
	onayla = float(_cev("GE_ONAY", "0.9")); await durum(1); await sn(0.6); o.tur = 8; _ac(); o._fischer()
	await _bek(5); while o.durum == 5 or o.durum == 4: await get_tree().process_frame
	if o.durum == 6: print("OLDU"); await sn(5.0)
	else: await sn(1.0)
func s_kale() -> void:      # final: Rook Sacrifice -> 1-0
	onayla = 0.7; await durum(1); o.tur = 8; o.olumsuz = true; o.kolay_say = 1; o.ui.tp = 100.0; o.ui.can = 24; o.ui.can_yumusak = 24.0
	o.bobby.position = Vector2(104, 122); o.bobby.scale = Vector2(0.50, 0.50); o.bobby.modulate = Color(0.85, 0.9, 1.0, 0.62); o.bobby.z_index = 0; o.bobby.visible = true
	o._menu("* The engine says the rook sac loses.\n* You want to do it anyway."); await sn(0.6); _ac(); await sn(1.6)
	while o.ui.secili != 1: await vur(KEY_RIGHT); await sn(0.25)
	await sn(0.3); await vur(KEY_Z); await sn(1.6); await vur(KEY_Z)
	await _bek(6); await sn(6.0)
func s_stock() -> void:      # VS Stockfish: menude dusunme + GE_TUR saldirisi
	onayla = 0.7; await durum(1); o.tur = int(_cev("GE_TUR", "4")); o.ui.can = int(_cev("GE_CAN", "130")); o.ui.can_yumusak = o.ui.can; o.ui.tp = 60.0
	o.balik.zay_h = (o.tur - 1) / 5.0; await sn(0.5); _ac()
	if OS.has_environment("GE_PON"):
		for i in 5: await sn(0.9); await vur(KEY_RIGHT if i != 3 else KEY_LEFT)
	_hemen(); await _bek(5)
	while o.durum == 5:
		if OS.has_environment("GE_OL") and o.saldiri.t > float(_cev("GE_OL", "12")): kacsin = false
		await get_tree().process_frame
	if o.durum == 6: while not o.son.get("sec", false): await get_tree().process_frame
	await sn(2.0)
func s_stockbas() -> void:      # VS Stockfish acilisi: siyah ekran, muzik patlamasi, ilk menu
	_ac(); await durum(1); await sn(2.5)
func s_sec() -> void:      # zorluk ekrani: hepsini gezer, GE_ZOR'u secer
	while o.durum != 8 or o.sec_t < 0.2: await get_tree().process_frame
	_ac(); await sn(0.9)
	var yol: Array = {0: [], 1: [KEY_RIGHT, KEY_RIGHT], 2: [KEY_LEFT], 3: [KEY_RIGHT], 4: [KEY_LEFT, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_DOWN]}[int(OS.get_environment("GE_ZOR"))]
	for k in yol: await vur(k); await sn(float(_cev("GE_GEZ", "0.8")))
	await sn(0.25); await vur(KEY_Z); await sn(0.1); onayla = 0.5
	while o.durum == 8: await get_tree().process_frame
	await sn(1.5)
func s_portre() -> void:      # GE_MOBIL=1, dikey pencere: telefonda oynanis
	onayla = 0.8; await durum(1); o.tur = int(_cev("GE_TUR", "1")); o.ui.can = int(_cev("GE_CAN", "160")); o.ui.can_yumusak = o.ui.can; o.ui.tp = 60.0; await sn(0.4)
	if OS.has_environment("GE_SAL"): var p := _cev("GE_SAL", "").split(","); o.AYAR_DENE = [[p[0], int(p[1]), false]]
	if o.zor == 4: o.balik.zay_h = (o.tur - 1) / 5.0
	_ac(); await sn(0.8); _hemen(); await _bek(5)
	while o.durum == 5 and n < 60 * int(_cev("GE_SURE", "60")): await get_tree().process_frame
	if o.durum == 6: while not o.son.get("sec", false): await get_tree().process_frame
	await sn(1.5)
func s_lazerli() -> void:      # saldiri biter, kutu kapanir, Levy TP barini lazerler: tek parca (GE_LAZER=1)
	onayla = 0.8; await durum(1); await sn(0.6)
	var p := _cev("GE_SAL", "vezir,3").split(","); o.AYAR_DENE = [[p[0], int(p[1]), p.size() > 2]]; o.tur = 3; o.ui.can = 140; o.ui.can_yumusak = 140.0; o.ui.tp = 82.0
	_ac(); _hemen(); await _bek(5); await _bek(4); await _bek(1); await sn(0.3)
## Hikayenin tamami: baslik, isim, sahneler, koc seciminde isik gezer. GE_KOC=0..2. Resimler: <klasor>/h_*.png
func s_hikaye() -> void:
	while not o.hik or o.hik.e != 1: await get_tree().process_frame
	_ac(); await sn(3.2); await cek("h_00"); await vur(KEY_Z)
	while o.hik.e != 6: await get_tree().process_frame
	await sn(0.15); await cek("h_mod0"); await sn(1.2); await cek("h_mod1"); await vur(KEY_RIGHT); await sn(0.8); await cek("h_mod2"); await vur(KEY_LEFT); await sn(0.6); await vur(KEY_Z); await sn(0.3); await cek("h_mod3")
	if OS.has_environment("GE_MENU"): kay = false; return
	while o.hik.e != 2: await get_tree().process_frame
	await sn(0.8)
	for c in "BAHO":      # oklarla izgaradan
		var h := Vector2i.ZERO
		for y in 4: if o.hik.IZGARA[y].contains(c): h = Vector2i(o.hik.IZGARA[y].find(c), y)
		while o.hik.hc.y != h.y: await vur(KEY_DOWN)
		while o.hik.hc.x != h.x: await vur(KEY_RIGHT)
		await vur(KEY_Z); await sn(0.12)
	await cek("h_01")
	while o.hik.hc != Vector2i(6, 3): await vur(KEY_DOWN if o.hik.hc.y != 3 else KEY_RIGHT)
	await sn(0.4); await vur(KEY_Z)
	var i := 2; var son := ""
	while not "continued" in son:
		await get_tree().process_frame
		if o.hik.kaciyor(): _ders_oyna(); continue
		if o.hik.ders and o.hik.ders.durum != "": await _ders_sec(); continue
		if o.hik.e == 4:
			await sn(0.8); await cek("h_koc0")
			for k in 4: await vur(KEY_RIGHT); await sn(0.12); await cek("h_kocara%d" % (k + 1)); await sn(1.0); await cek("h_koc%d" % (k + 1))
			await vur(KEY_Z); await sn(0.9); await cek("h_kocyok"); await sn(1.0)
			for k in 4: await vur(KEY_LEFT); await sn(0.35)
			await sn(0.6); await vur(KEY_Z); await get_tree().process_frame
		elif o.hik.e == 3 and o.hik.metin != "" and o.hik.metin != son and o.hik.harf >= o.hik.metin.length():
			son = o.hik.metin; print("SOZ ", kare, " ", son.c_escape()); await sn(0.3); await cek("h_%02d" % i); i += 1; await sn(0.7 + son.length() * 0.018); await vur(KEY_Z)
	await sn(0.3)      # sonra oyun basa doner (sahne yeniden yuklenir)

## Yalniz VS David, hikaye atlanir (kisa). GE_SURE sn sonra biter, kayit almaz: resimler h_*.png
func s_david() -> void:
	while not o.hik or o.hik.e != 1: await get_tree().process_frame
	var esk = o.hik; o.remove_child(esk); var hk = load("res://betik/hikaye.gd").new(); hk.sv = o; o.add_child(hk); o.hik = hk; hk.isim = "BAHO"; hk.e = hk.E.SAHNE      # menu bekleyisi karismasin
	hk.ders = load("res://betik/ders.gd").new(); hk.ders.hik = hk; hk.ders.sv = o; hk.add_child(hk.ders); hk.ders.oyna()
	var son := ""; var t0 := kare
	while (kare - t0) / 60.0 < float(_cev("GE_SURE", "150")):
		await get_tree().process_frame
		if hk.kaciyor(): _ders_oyna(); continue
		if hk.ders.durum != "": await _ders_sec(); continue
		if hk.e == 3 and hk.metin != "" and hk.harf >= hk.metin.length():
			son = hk.metin; print("SOZ ", hk.ders.can, " ", hk.ders.d_can, " tp", int(hk.ders.tp), " ", son.c_escape()); await sn(0.1); await vur(KEY_Z)
			if "next lesson" in son: return
## VS David'de oyuncu: yanan siradan cikar; sirayla ogretileni secer, sonra TP varsa Discovery.
var ders_kare := 0; var ders_no := 0
func _ders_oyna() -> void:
	var r = o.hik.ders; var h := r.yer as Vector2; var kac := false; var en := 1e9; var mer := Vector2(96, 60)
	for k in r.tas: if absf((r.yer.x if k.dik else r.yer.y) - (k.s + 0.5) * 24.0) < 16.0: kac = true
	if kac:
		for y in 11: for x in 15:
			var p := Vector2(12 + x * 12.0, 10 + y * 10.0); var c: float = p.distance_to(r.yer) * 0.05 + p.distance_to(mer) * 0.004
			for k in r.tas: if absf((p.x if k.dik else p.y) - (k.s + 0.5) * 24.0) < 17.0: c += 10.0
			if c < en: en = c; h = p
	var f: Vector2 = h - r.yer
	tus(KEY_LEFT, f.x < -2.0); tus(KEY_RIGHT, f.x > 2.0); tus(KEY_UP, f.y < -2.0); tus(KEY_DOWN, f.y > 2.0)
	ders_kare += 1
	if ders_kare % 90 == 70: cek("h_ders%02d" % (ders_kare / 90))
func _ders_sec() -> void:
	var r = o.hik.ders; for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
	await sn(0.8); await cek("h_menu%02d" % ders_no); ders_no += 1
	var hed: int = r.izin[0] if r.izin.size() == 1 else (1 if r.tp >= 40.0 else 0)
	while r.sec != hed: await vur(KEY_RIGHT); await sn(0.15)
	await sn(0.3); await vur(KEY_Z)
	if r.durum == "liste":
		await sn(0.5)
		for k in (2 if r.tp >= 40.0 else 1): await vur(KEY_DOWN); await sn(0.3)
		await cek("h_liste%02d" % ders_no); await sn(0.5); await vur(KEY_Z)
	await sn(0.2)

## 60 sn tek parca: savasin ortasindan baslar, Levy TP barini lazerler, can yavas yavas iner, olunur. GE_LAZER=1 GE_ZOR=0
## Can hedefi zamana gore: kaydin GE_DUS1. saniyesinde tam, GE_DUS2. saniyesinde sifir; bot hedefin ustundeyken kacmaz.
func s_promo60() -> void:
	onayla = 0.75; await durum(1); await sn(0.4)
	o.tur = int(_cev("GE_TUR", "1")); o.ui.can = 160; o.ui.can_yumusak = 160.0; o.ui.tp = 62.0; o.ui.tp_yumusak = 62.0
	_hemen(); await _bek(5); await sn(float(_cev("GE_ONCE", "2.5"))); _ac(); var t0 := n
	var d1 := float(_cev("GE_DUS1", "16")); var d2 := float(_cev("GE_DUS2", "50")); var bekle := 0.0
	while o.durum != 6:
		await get_tree().process_frame
		var t := (n - t0) / 60.0; var hed := 160.0 * clampf(1.0 - (t - d1) / (d2 - d1), 0.0, 1.0)
		kacsin = o.ui.can <= hed + 6.0
		if o.durum == 1:      # menu: insan gibi bir an bakar, FIGHT
			bekle += 1.0 / 60.0
			if bekle > 1.3: bekle = -99.0; o.ui.secili = 0; await vur(KEY_Z)
		elif o.durum != 1 and bekle < 0.0: bekle = 0.0
		if n > 60 * 90: print("UZADI"); break
	print("OLUM kare ", n, " tur ", o.tur)
	while o.son.get("a", 0) < 3: await get_tree().process_frame
	print("MAT kare ", n)
	await sn(2.2)
