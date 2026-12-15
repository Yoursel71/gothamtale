extends "res://test/bot.gd"
## Kayittan devam: Levy bitmis, "I'm not" denmis. Basliktan Story -> Continue -> dogrudan okul.
func _initialize() -> void:
	var c := ConfigFile.new(); c.set_value("hikaye", "isim", "BAHO"); c.set_value("hikaye", "bitti", ["david", "sloane", "ruben", "magnus", "levy"]); c.set_value("hikaye", "zorluk", 1); c.set_value("hikaye", "dost", "RIVAL"); c.save("user://hikaye.cfg")
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.tekrar = false
	change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	await vur(KEY_Z); await sn(1.5); await vur(KEY_Z); await sn(1.5)
	var hk = s.hik; print("soru ", hk.soru, " siradaki ", hk._siradaki()); await vur(KEY_Z); await sn(1.0)
	print("rovans ", hk.rovans, " durum ", s.durum)
	await son_dongu()
	await sn(2.5); s = current_scene; print("baslik e=", s.hik.e if s.hik else -1, " kayit var ", FileAccess.file_exists("user://hikaye.cfg")); quit()
