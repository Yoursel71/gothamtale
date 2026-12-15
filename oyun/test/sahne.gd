extends "res://test/ekran.gd"
## Koc konusmalari, acilis sahneleri ve kapanisin resimleri. GE_RESIM=<klasor>
func _initialize() -> void:
	DirAccess.remove_absolute("user://hikaye.cfg"); var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.5); s = current_scene; var h = s.hik; h.isim = "BAHO"; await tus(KEY_Z); await sn(0.6)
	var n := 1
	for a in ["david", "sloane", "ruben", "magnus", "duello", "mat", "reklam"]:
		h._kes(a); h.gm.set_shader_parameter("isik", 1.0); h._soz((h.KOC_SOZ[n - 1] % "BAHO") if n < 4 else "* ...", 1.0); await sn(2.2); await cek("%02d_%s" % [n, a]); n += 1; h.onay.emit()
	h.kapanis(); var son := ""; var t := 0
	while t < 1500 and son != "* The end.":
		await process_frame; t += 1
		if h.metin != "" and h.e == 3 and h.harf >= h.metin.length():
			if h.metin != son: son = h.metin; await cek("%02d_son" % n); n += 1
			await tus(KEY_Z)
	quit()
