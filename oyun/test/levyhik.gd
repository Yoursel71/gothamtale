extends "res://test/ekran.gd"
## Hikayeden Levy dovusune girince ilk turlar: durum ve can izlenir (sah kacmaz)
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.0); s = current_scene
	s.hik.queue_free(); s.remove_child(s.hik); s.hik = null; s.hikayede = true; s.zor = 3; s._giris(); var son := ""; var t := 0
	while t < 60 * 100:
		await process_frame; t += 1
		if not is_instance_valid(s): print("%.1f SAHNE YENILENDI tekrar=%s zor=%s hikayede=%s" % [t / 60.0, sv.tekrar, sv.zor, sv.hikayede]); s = null; await sn(1.0); s = current_scene; son = ""; if s == null: break
		var m := "d=%d can=%s tur=%s %s" % [s.durum, s.ui.can, s.tur, (s.giris_metin if s.durum in [0, 8] else str(s.ui.metin)).c_escape()]
		if m != son: son = m; print("%.1f %s" % [t / 60.0, m])
		if t % 20 == 0: await tus(KEY_Z)
	quit()
