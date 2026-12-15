extends "res://test/ekran.gd"
## Hikayenin son sahnesi durgun resim
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.0); s = current_scene
	s.remove_child(s.hik); var h = load("res://betik/hikaye.gd").new(); h.sv = s; s.add_child(h); s.hik = h; h.isim = "BAHO"; s.durum = s.D.HIKAYE
	s.hikayede = true; s._kapanis(); await process_frame; h = s.hik; var son := ""; var n := 0; var t := 0
	while is_instance_valid(h) and t < 60 * 60:
		await process_frame; t += 1
		if not is_instance_valid(h): break
		if h.e == h.E.SAHNE and h.metin != "" and h.harf >= h.metin.length() and h.metin != son: son = h.metin; print("%.1f %s | %s" % [t / 60.0, son.c_escape(), s.ses.calan]); await cek("b_son%02d" % n); n += 1; await tus(KEY_Z)
	print("bitti ", t / 60.0); quit()
