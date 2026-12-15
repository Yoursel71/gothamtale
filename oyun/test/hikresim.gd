extends "res://test/ekran.gd"
## Koc ekranindaki Levy, Levy'nin donusu ve siyah ekran yazilari
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.0); s = current_scene
	var esk = s.hik; s.remove_child(esk); var h = load("res://betik/hikaye.gd").new(); h.sv = s; s.add_child(h); s.hik = h; h.isim = "BAHO"
	h.bitti = ["david", "sloane"]; h._kocu_kur(); h._parla(1.0); await sn(1.0); h.e = h.E.KOC; h.koc_i = 4; h.harf = 60; await sn(0.8); await cek("b_koc"); h.kacir = 2.0; h.harf = 60; await sn(0.1); await cek("b_koc2"); h.gm.set_shader_parameter("koc", 0.0); h._kes("mat"); await sn(0.3); await cek("b_mat")
	h._kes("magnus"); h._soz("* Magnus: \"Do not accept that.\"", 1.0); await sn(1.5); await cek("b_magnus"); h.resim.visible = false
	var d = load("res://betik/ders.gd").new(); d.hik = h; d.sv = s; h.ders = d; d.kur("magnus", 1); h.add_child(d); d.show_behind_parent = true; d.gor = 1.0; d.bar_a = 0.0; d.ruh = Color(1, 0.12, 0.1); d.ben = load("res://gorsel/hikaye/magnus_yuz.png"); d.gor = 1.0; d.devir(); var n := 0
	for i in 400:
		await sn(0.1)
		if not is_instance_valid(d) or d.gor <= 0.0: break
		if h.metin != "" and h.harf >= h.metin.length(): if n >= 3: await cek("c_levy%02d" % n)
		if h.metin != "" and h.harf >= h.metin.length(): n += 1; h.onay.emit()
		if d.deli and i % 3 == 0: await cek("d_deli%03d" % i)
	await cek("e_son"); quit()
