extends "res://test/ekran.gd"
## Gece eklenenlerin resimleri: kapi calma, ACT berabere sayaci, "Do you know how to play?", solak telefon, hikayeden Levy'ye giris
func yeni(kim: String):
	if s.hik: var e = s.hik; s.remove_child(e); e.queue_free()
	var h = load("res://betik/hikaye.gd").new(); h.sv = s; s.add_child(h); s.hik = h; h.isim = "BAHO"; s.durum = s.D.HIKAYE
	if kim != "": h._dovus(kim, true, false); await sn(1.5)
	return h
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.0); s = current_scene
	var h = await yeni("magnus"); var d = h.ders; d.izin = [0, 1, 2, 3, 4]; d.yarida = true; d.d_can = 70
	for i in 4:
		d.kapi = i; d._tur(8 + i); await sn(1.6); print("kapi ", i, ": ", h.metin.c_escape()); await cek("a_kapi%d" % i)
	d.dost = 3; d.durum = "menu"; d.sec = 1; await tus(KEY_Z); await sn(0.4); for i in 3: await tus(KEY_DOWN)
	await sn(0.5); print("liste sec ", d.l_sec, " ", d.liste.size()); await cek("b_act")
	h = await yeni("")
	h._sor("Do you know how to play?", [["Teach me", "David explains the buttons."], ["I know this", "Straight to the fight."]]); await sn(1.6); await cek("c_sor")
	s.mobil.acik = true
	for so in [false, true]:
		s.mobil.ayar.solak = so; await sn(0.4); await cek("d_solak%d" % int(so))
		h = await yeni("ruben"); h.ders.izin = [0, 1, 2, 3, 4]; h.ders.durum = "menu"; h.metin = "* Your move."; h.e = h.E.DERS; h.harf = 30; await sn(0.5); await cek("e_dovus_solak%d" % int(so))
		h = await yeni(""); h._sor("Who do you want to play?", [["David", ""], ["Sloane", ""], ["Ruben", ""]], 0, true); await sn(1.2)
	s.mobil.panel = true; await sn(0.4); await cek("e_panel"); s.mobil.panel = false
	s.mobil.acik = false; s.mobil.ayar.solak = false
	s.remove_child(s.hik); s.hik = null; s.hikayede = true; s.zor = 3; s._giris(); var son := ""; var n := 0; var t := 0
	while t < 3600 and n < 26:
		await process_frame; t += 1
		var m: String = s.giris_metin if s.durum in [s.D.GIRIS, s.D.KONUS] else str(s.ui.get("metin"))
		if m != son and m != "": son = m; print("LEVY ", s.durum, " ", m.c_escape()); await sn(1.3); await cek("f_levy%02d" % n); n += 1
		if t % 30 == 0: await tus(KEY_Z)
	quit()
