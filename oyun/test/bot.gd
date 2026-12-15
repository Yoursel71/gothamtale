extends SceneTree
## Hikayeyi bastan sona oynayan bot, goruntusuz ve hizli. Kullanim: godot --headless --path oyun --fixed-fps 60 -s test/bot.gd
## GE_KIM=sloane: yalniz o dovus. GE_ZORLUK=0..2. GE_TEPKI: kac kare gec gorur. GE_BARIS=1: ACT ile beraberlik. GE_EL: kac kez oynansin
var hn := 0; var s; var basili := {}; var kare := 0; var tarih := []
func _cev(a: String, b: String) -> String: return OS.get_environment(a) if OS.has_environment(a) else b
func tus(k: int, b: bool) -> void:
	if basili.get(k, false) == b: return
	basili[k] = b; var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = b; Input.parse_input_event(e)
func vur(k: int) -> void: tus(k, true); await process_frame; await process_frame; tus(k, false); await process_frame
func sn(x: float) -> void: await create_timer(x).timeout
## GE_RESIM=<klasor>: goruntulu calisirken resim alir
func cek(ad: String) -> void:
	if not OS.has_environment("GE_RESIM"): return
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_environment("GE_RESIM") + "/" + ad + ".png")
func birak() -> void: for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]: tus(k, false)
func tehlike(d) -> Array:      # [kare kumesi, hareketli taslar]
	var q := {}; var h := []
	for k in d.tas:
		if k.t < 0.0: continue
		var n: int = 5 if k.dik else 8; var g: float = -60.0 + (k.t - d.uyari) * 400.0      # tasin gectigi kareler guvenli
		for i in n:
			if k.t > d.uyari and g > i * 24.0 + 44.0: continue
			var b: int = i if k.dik or k.yon > 0 else n - 1 - i; q[Vector2i(k.s, b) if k.dik else Vector2i(b, k.s)] = true
	for y in d.yur:
		if y.t < 0.0: continue
		for i in y.kar.size():
			if y.git and y.ad != "n" and i < y.uzk.size() and y.uz > y.uzk[i] + 18.0: continue
			q[y.kar[i]] = true
		if y.ad != "n" or y.p.y > 0: h.append(y.p)
	for a in d.alan:
		if a.t >= 0.0: for k in a.kar: q[k] = true
	return [q, h]
func oyna(d) -> void:
	tarih.append(tehlike(d)); var tp := int(_cev("GE_TEPKI", "10")); if tarih.size() > tp + 1: tarih.pop_front()
	var t: Array = tarih[0]; var en := 1e9; var hed: Vector2 = d.yer
	for y in 18: for x in 30:
		var p := Vector2(9 + x * 6.0, 9 + y * 6.0); var c: float = p.distance_to(d.yer) * 0.09 + p.distance_to(Vector2(96, 60)) * 0.012
		for dx in [-9, 9]: for dy in [-9, 9]: if t[0].has(Vector2i(int((p.x + dx) / 24.0), int((p.y + dy) / 24.0))): c += 4.0
		for m in t[1]: var u: float = p.distance_to(m); if u < 26.0: c += (26.0 - u) * 0.8
		if not d.piyon.is_empty(): c += p.distance_to(d._mer(d.piyon.k)) * 0.05
		if c < en: en = c; hed = p
	var f: Vector2 = hed - d.yer; tus(KEY_LEFT, f.x < -2.5); tus(KEY_RIGHT, f.x > 2.5); tus(KEY_UP, f.y < -2.5); tus(KEY_DOWN, f.y > 2.5)
func secim(d) -> void:
	birak(); var hd: int = d.izin[0] if d.izin.size() == 1 else (3 if d._razi() and OS.has_environment("GE_BARIS") else (2 if d.can < d.Z.can * 0.4 and d.su > 0 else (1 if d.tp >= 40.0 or OS.has_environment("GE_BARIS") else 0)))
	while d.sec != hd and d.durum == "menu": await vur(KEY_RIGHT)
	await vur(KEY_Z)
	if d.durum == "liste":
		if OS.has_environment("GE_RESIM"): await cek("%s_liste" % d.kim)
		if hd == 1 and OS.has_environment("GE_BARIS"): await vur(KEY_RIGHT)
		elif hd == 1 and d.tp >= 40.0: await vur(KEY_DOWN); await vur(KEY_DOWN)
		await vur(KEY_Z)
	await process_frame
func dovus(hk) -> void:
	var d = hk.ders; var vr := 0; var sal := false; var ilk: int = 0; var ol := 0; var t := 0; var el := []; var sk := 0; var sz := 0
	while is_instance_valid(d) and hk.ders == d:
		await process_frame; t += 1
		if not is_instance_valid(d): break
		if d.oyun:
			if not sal: sal = true; sk = 0; ilk = d.toplam_vurulma; tarih = []
			if OS.has_environment("GE_KAYBET") and d.kim == "arkadas": birak()      # rovansta kacmaz, olur
			else: oyna(d)
			vr = d.toplam_vurulma; sk += 1
			if sk % 47 == 30: cek("h%03d_%s_s%d_%03d" % [hn, d.kim, el.size(), sk])
			continue
		if sal: sal = false; birak(); el.append(vr - ilk); if d.can <= 0: ol += 1
		if d.durum == "nisan":
			if d.nis.x >= d.nis.k - 0.2 or OS.has_environment("GE_KACIR"): await vur(KEY_Z)
			continue
		if d.durum != "":
			if OS.has_environment("GE_RESIM"): await sn(0.6); await cek("h%03d_%s_m%d" % [hn, d.kim, el.size()])
			await secim(d); continue
		if hk.e == 3 and hk.metin != "":
			if _cev("GE_YAZ", "") != "" and hk.harf < 1.0: print("   ", hk.metin.c_escape())
			if OS.has_environment("GE_RESIM") and d.sonuc != "" and hk.harf >= hk.metin.length(): sz += 1; await cek("h%03d_%s_z%02d" % [hn, d.kim, sz])
			await vur(KEY_Z)
		elif OS.has_environment("GE_RESIM") and d.sonuc != "" and t % 14 == 0: sz += 1; await cek("h%03d_%s_z%02d" % [hn, d.kim, sz])
		if t > 60 * 400: print("TAKILDI ", d.kim, " ", hk.metin); quit(); return
	print("DOVUS bitti, saldiri basina vurulma ", el, " olum ", ol, " sure ", t / 60)
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.tekrar = false
	if not OS.has_environment("GE_KIM"): DirAccess.remove_absolute("user://hikaye.cfg")
	change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	if OS.has_environment("GE_KIM"):
		for n in int(_cev("GE_EL", "1")):
			var esk = s.hik; s.remove_child(esk); var hk = load("res://betik/hikaye.gd").new(); hk.sv = s; s.add_child(hk); s.hik = hk; hk.isim = "BAHO"; hk.zorluk = int(_cev("GE_ZORLUK", "1")); hk._dovus(_cev("GE_KIM", ""), _cev("GE_OGRET", "0") == "1"); await process_frame; print(_cev("GE_KIM", ""), " "); await dovus(hk)
		quit(); return
	await vur(KEY_Z); await sn(1.5); await vur(KEY_Z); await sn(1.2); var hk = s.hik; hk.isim = "BAHO"; print("isim ekrani ", hk.e); hk.onay.emit(); await sn(1.2); print("zorluk ", hk.soru, " sec ", hk.sec)
	if _cev("GE_ZORLUK", "1") == "2": await vur(KEY_DOWN)
	await vur(KEY_Z); var sira := []; var son := ""
	while s.hik == hk and is_instance_valid(hk):
		await process_frame
		if not is_instance_valid(hk): break
		if hk.ders: print("-- ", hk.ders.kim, " bitenler ", hk.bitti); await dovus(hk); continue
		if hk.e == 4:
			await sn(0.4)
			if hk.bitti.size() == 1: await vur(KEY_RIGHT)      # once Ruben
			if hk.bitti.size() == 0: await vur(KEY_RIGHT); await vur(KEY_Z); await vur(KEY_LEFT)
			print("koc ", hk.koc_i, " acik ", hk._acik(hk.koc_i)); await vur(KEY_Z); await sn(0.5)
		elif hk.e == hk.E.SOR:
			await sn(0.6); print("SORU ", hk.soru)
			if _cev("GE_ATLA", "") != "": await vur(KEY_DOWN)
			await vur(KEY_Z); await sn(0.5)
		elif hk.e == hk.E.TEL:
			if hk.tel.size() > 0 and hk.t > 0.3: print("   TEL ", hk.tel[-1][0], ": ", str(hk.tel[-1][1]).c_escape()); hn += 1; await cek("h%03d" % hn); await vur(KEY_Z); await sn(0.3)
		elif hk.e == 3 and hk.metin != "":
			if hk.metin != son:
				son = hk.metin; print("   ", son.c_escape()); hn += 1
				if OS.has_environment("GE_RESIM"): await sn(1.6); await cek("h%03d" % hn)
			await vur(KEY_Z)
	print("LEVY: hikayede ", s.hikayede, " zor ", s.zor, " kayit: ", FileAccess.get_file_as_string("user://hikaye.cfg").replace("\n", " ")); await sn(0.5)
	while s.durum == s.D.GIRIS:
		await process_frame
		if s.giris_metin != son: son = s.giris_metin; print("   GIRIS ", son.c_escape())
		await vur(KEY_Z)
	await sn(4.0); print("levy durum ", s.durum, " perde ", s.perde)
	s._son(); await sn(7.0); print("olum secenek ", s.son.get("l")); s._unhandled_input(_tus(KEY_Z)); await sn(3.5); s = current_scene; print("yeniden: durum ", s.durum, " hikayede ", s.hikayede, " tur ", s.tur)
	s.durum = 6; s.son = {"t": 0.0, "p": Vector2.ZERO, "a": 9, "sec": true, "i": 0, "l": ["Continue"]}; s._unhandled_input(_tus(KEY_Z)); await sn(1.0)
	await son_dongu()
	await sn(2.5); s = current_scene; print("baslik e=", s.hik.e, " hikayede ", s.hikayede, " kayit var ", FileAccess.file_exists("user://hikaye.cfg")); quit()
## Levy'den sonrasi: paywall, arkadasin adi, okul sorusu, rovans. GE_SON: 0 born ready, 1 all ready, 2 I'm not. GE_SON2: kaybedince 0 tekrar, 1 pes
func son_dongu() -> void:
	var son := ""
	while current_scene == s and is_instance_valid(s):
		await process_frame
		if current_scene != s or not s.hik: continue
		var h = s.hik
		if h.ders: print("-- ", h.ders.kim, " zorluk ", h.ders.zn); await dovus(h); continue
		if h.e == h.E.AD: await sn(0.6); print("AD ", h.ad_soru); hn += 1; await cek("s%02d_ad" % hn); h.isim = "RIVAL"; h.onay.emit(); await sn(0.5); continue
		if h.e == h.E.SOR:
			await sn(0.6); hn += 1; await cek("s%02d_soru" % hn); h.sec = int(_cev("GE_SON", "1")) if h.soru == "Are you ready?" else int(_cev("GE_SON2", "0")); print("SORU ", h.soru, " -> ", h.sl[h.sec][0]); await vur(KEY_Z); await sn(0.5); continue
		if h.metin != "" or h.e == h.E.TEL:
			if h.metin != son:
				son = h.metin; print("   ", son.c_escape())
				if OS.has_environment("GE_RESIM"): await sn(1.4); hn += 1; await cek("s%02d" % hn)
			await vur(KEY_Z)
func _tus(k: int) -> InputEventKey: var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; return e
