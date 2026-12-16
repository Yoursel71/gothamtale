extends "res://test/ekran.gd"
## Sitedeki ilk ekran: Levy zorluk secimi + Story mode. GE_RESIM=<klasor>
func _initialize() -> void:
	DirAccess.remove_absolute("user://hikaye.cfg")
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.levy_ilk = true; sv.tekrar = false
	change_scene_to_file("res://ana.tscn"); await sn(2.0); s = current_scene
	print("ilk durum SEC? ", s.durum == s.D.SEC, " hik ", s.hik); await cek("1_sec")
	await tus(KEY_DOWN); await sn(0.3); print("asagi: zor ", sv.zor); await tus(KEY_RIGHT); await sn(0.5); print("sag: zor ", sv.zor); await cek("2_story")
	await tus(KEY_LEFT); await sn(0.2); print("sol: zor ", sv.zor); await tus(KEY_UP); await sn(0.2); print("yukari: zor ", sv.zor)
	await tus(KEY_DOWN); await tus(KEY_RIGHT); await sn(0.3); await tus(KEY_Z); await sn(2.0)
	print("story sonrasi hik ", s.hik != null, " e ", s.hik.e if s.hik else -1, " zor ", sv.zor); await cek("3_baslik")
	await tus(KEY_Z); await sn(1.5); await cek("4_mod"); await tus(KEY_Z); await sn(1.5)
	print("mod sonrasi e ", s.hik.e, " (AD=", s.hik.E.AD, ")"); await cek("5_ad")
	sv.levy_ilk = true; change_scene_to_file("res://ana.tscn"); await sn(2.0); s = current_scene
	await tus(KEY_Z); await sn(4.0); print("Hard secildi: durum ", s.durum, " zor ", sv.zor, " GIRIS=", s.D.GIRIS); await cek("6_hard")
	quit()
