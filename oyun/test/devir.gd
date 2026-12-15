extends "res://test/ekran.gd"
## Magnus yenilmis kayitla devam: ruh verme ve Levy sahnesi yeniden oynar, sonra Levy baslar
func _initialize() -> void:
	var c := ConfigFile.new(); c.set_value("hikaye", "isim", "BAHO"); c.set_value("hikaye", "bitti", ["david", "ruben", "sloane", "magnus"]); c.set_value("hikaye", "zorluk", 2); c.save("user://hikaye.cfg")
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene; var h = s.hik
	await tus(KEY_Z); await sn(1.5); await tus(KEY_Z); await sn(1.6); print("soru ", h.soru, " ", h.sl[0]); await tus(KEY_Z); var son := ""; var t := 0
	while is_instance_valid(h) and t < 4000:
		await process_frame; t += 1
		if is_instance_valid(h) and h.metin != "" and t % 8 == 0:
			if h.metin != son: son = h.metin; print("  ", son.c_escape())
			await tus(KEY_Z)
	await sn(0.5); print("levy: durum ", s.durum, " giris ", s.giris_metin.c_escape(), " zor ", s.zor, " hikayede ", s.hikayede); quit()
