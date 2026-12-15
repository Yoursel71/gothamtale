extends "res://test/bot.gd"
## Levy'den sonraki son: paywall, sabah, arkadasin adi, okul, rovans. Resim icin GE_RESIM.
func _initialize() -> void:
	DirAccess.remove_absolute("user://hikaye.cfg")
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.tekrar = false
	var hs = load("res://betik/hikaye.gd"); hs.isim = "BAHO"; hs.bitti = ["david", "sloane", "ruben", "magnus"]; hs.zorluk = 1; hs.dost_ad = ""
	change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	if s.hik: s.hik.queue_free(); s.hik = null
	s._kapanis(); await sn(0.5)
	await son_dongu()
	await sn(2.5); s = current_scene; print("baslik e=", s.hik.e if s.hik else -1, " kayit var ", FileAccess.file_exists("user://hikaye.cfg")); quit()
