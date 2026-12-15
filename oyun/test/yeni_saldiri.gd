extends SceneTree
## Koclarin kendi saldirilarinin resmi: her birini tek basina oynatir, aralarla resim alir. GE_RESIM=<klasor>
var s
func sn(x: float) -> void: await create_timer(x).timeout
func vur(k: int) -> void:
	for b in [true, false]:
		var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = b; Input.parse_input_event(e); await process_frame; await process_frame
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.tekrar = false
	change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	var l := [["david", "lift"], ["david", "acik"], ["sloane", "renk"], ["sloane", "acmaz"], ["ruben", "iz"], ["ruben", "ziplat"], ["magnus", "zug"], ["magnus", "yildiz"]]
	for e in l:
		var esk = s.hik; s.remove_child(esk); var hk = load("res://betik/hikaye.gd").new(); hk.sv = s; s.add_child(hk); s.hik = hk; hk.isim = "BAHO"; hk.zorluk = 1; hk._dovus(e[0], false)
		var g := 0
		while not hk.ders or hk.ders.durum == "":
			await process_frame; g += 1
			if g % 20 == 0 and hk.metin != "": await vur(KEY_Z)
			if g > 3000: print("TAKILDI ", e); quit(); return
		var d = hk.ders; d.K = d.K.duplicate(); d.K.dalga = [[[0.3, e[1]]]]; d.can = 999; d.durum = ""; d.yer = Vector2(84, 60)
		d._saldiri(0); var t := 0.0; var i := 0
		while not d.oyun: await process_frame
		while d.oyun and t < 7.0:
			await sn(0.2); t += 0.2; i += 1
			if e[1] == "lift" or e[1] == "iz": d.yer = d.yer.move_toward(Vector2(156, 36) if i > 6 else d.yer, 8.0)
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_environment("GE_RESIM") + "/%s_%02d.png" % [e[1], i])
		print(e[1], " bitti t=", t)
		while d.oyun: await process_frame
	quit()
