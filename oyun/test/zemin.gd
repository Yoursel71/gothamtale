extends "res://test/ekran.gd"
## Her dovusun menu, nisan ve yeni saldiri anlari
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(1.0); s = current_scene
	for k in [["david", "T"], ["sloane", "K"], ["ruben", "r"], ["magnus", "G"]]:
		var esk = s.hik; s.remove_child(esk); var h = load("res://betik/hikaye.gd").new(); h.sv = s; s.add_child(h); s.hik = h; h.isim = "BAHO"; h._dovus(k[0], false); await sn(1.2); var d = h.ders
		d.izin = [0, 1, 2, 3, 4]; d.durum = "menu"; h.e = h.E.DERS; h.metin = "* Your move."; h.harf = 30; await sn(0.8); await cek(k[0] + "_1")
		d._nisan(); await sn(0.45); await cek(k[0] + "_2"); d.durdu.emit(); await sn(0.4); h.metin = ""; d.k_ol = 1.0; d.durum = ""; d.oyun = true;  d._at(k[1]); await sn(0.95 if k[1] != "G" else 1.6); await cek(k[0] + "_3"); await sn(0.45); await cek(k[0] + "_4"); d.oyun = false
	quit()
