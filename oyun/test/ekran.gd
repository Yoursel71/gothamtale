extends SceneTree
## Hikaye ekranlarinin durgun resimleri. GE_RESIM=<klasor>
var s
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; change_scene_to_file("res://ana.tscn"); await sn(3.2); s = current_scene; var h = s.hik; await cek("01_baslik")
	await tus(KEY_Z); await sn(1.6); await cek("02_mod"); await tus(KEY_RIGHT); await sn(0.8); await cek("03_mod2"); await tus(KEY_LEFT); await tus(KEY_Z); await sn(1.2); h.isim = "BAHO"; await cek("04_isim")
	h.onay.emit(); await sn(1.6); await cek("05_zorluk"); await tus(KEY_Z); await sn(1.0)
	var n := 6; var son := ""
	while h.e != 4:
		await process_frame
		if h.e == 3 and h.metin != "" and h.harf >= h.metin.length():
			if h.metin != son: son = h.metin; await cek("%02d_sahne" % n); n += 1
			await tus(KEY_Z)
	await sn(0.8); await cek("%02d_koc" % n); n += 1
	for a in [["david"], ["david", "ruben"], ["david", "ruben", "sloane"]]:
		h.bitti = a; h.koc_i = {1: 1, 2: 1, 3: 3}[a.size()]; await sn(0.8); await cek("%02d_koc" % n); n += 1
	await tus(KEY_RIGHT); await sn(0.8); await cek("%02d_levy" % n); n += 1
	await tus(KEY_LEFT); await tus(KEY_Z); await sn(1.5)
	while h.ders == null:
		await process_frame
		if h.e == 3 and h.metin != "" and h.harf >= h.metin.length(): await cek("%02d_magnus" % n); n += 1; await tus(KEY_Z); await sn(0.2)
	quit()
func tus(k: int) -> void:
	for b in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = b; Input.parse_input_event(e); await process_frame; await process_frame
func sn(x: float) -> void: await create_timer(x).timeout
func cek(ad: String) -> void: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_environment("GE_RESIM") + "/" + ad + ".png")
