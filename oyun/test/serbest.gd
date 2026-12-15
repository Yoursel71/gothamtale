extends "res://test/ekran.gd"
## Free Play: rakip secimi, Sloane dovusu ve basliga donus, sonra Levy zorluk ekrani; dokunmatik secim; hikayeden Levy girisi
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	for hedef in [3, 0]:
		var h = s.hik; await tus(KEY_Z); await sn(1.5); await tus(KEY_RIGHT); await sn(0.4); await tus(KEY_Z); await sn(1.6); print("soru ", h.soru, " ", h.sl.size()); await cek("a_rakip")
		if hedef == 3: for i in 4: h.sec = i + 1; h.harf = 40; await sn(0.3); await cek("a_rakip%d" % (i + 1)); if i == 3: h.sec = 0
		if hedef == 3:
			var p := Vector2(288, h._sor_y(3)); print("dokunma 1 (yalniz secer): ", h.has_method("dokun")); for i in 3: await tus(KEY_DOWN)
			print("sec ", h.sec); await tus(KEY_Z); await sn(1.2); await cek("b_zorluk"); await tus(KEY_Z); await sn(2.5); print("ders ", h.ders != null, " ", h.ders.kim if h.ders else ""); await cek("c_sloane")
			h.ders.d_can = 1; h.ders.dost = 9; h.ders.sonuc = ""; var t := 0
			while is_instance_valid(h) and current_scene == s and t < 9000:
				await process_frame; t += 1
				if h.e == h.E.SOR and h.soru == "Good game.": await sn(0.5); await cek("c_son"); print("son soru"); await tus(KEY_DOWN); await tus(KEY_Z); await sn(1.0); print("liste ", h.soru); await tus(KEY_X); await sn(1.5); break
				if t % 12 == 0:
					if h.ders and h.ders.durum == "menu" and h.ders.sec != 3: await tus(KEY_RIGHT)
					else: await tus(KEY_Z)
			await sn(2.5); s = current_scene; print("basliga dondu e=", s.hik.e if s.hik else -1)
		else:
			await tus(KEY_Z); await sn(1.5); print("levy: hik ", s.hik, " durum ", s.durum, " hikayede ", s.hikayede); await cek("d_levy_zorluk")
	s.hikayede = true; s.zor = 0; s._basla(); await sn(4.5); await cek("e_levy"); quit()
