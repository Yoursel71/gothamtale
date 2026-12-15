extends SceneTree
## Atin inis karesinde duran sah vurulmali, cikis karesinde duran vurulmamali.
func _initialize() -> void:
	change_scene_to_file("res://ana.tscn"); await create_timer(0.5).timeout
	var s = current_scene; var D = load("res://betik/ders.gd"); var h = load("res://betik/hikaye.gd").new()
	h.sv = s; s.add_child(h); s.hik = h; s.durum = s.D.HIKAYE; h.isim = "BAHO"; h.e = h.E.DERS
	for adim in [1, 2, 3]:
		for nerede in ["inis", "baska"]:
			var vur := 0
			for i in 40:
				var d = D.new(); d.hik = h; d.sv = s; d.kur("ruben", 1); h.add_child(d); d.oyun = true; d.can = 99999
				d._yuru("n", Vector2i(3, -2), adim); await process_frame
				var son = null
				while not d.yur.is_empty():
					var y = d.yur[0]
					if y.kar.size() > 0 and nerede == "inis": d.yer = d._mer(y.kar[-1])
					elif y.kar.size() > 0: d.yer = d._mer(Vector2i((y.kar[-1].x + 3) % 7, 3 - y.kar[-1].y))
					await process_frame
				vur += int(d.toplam_vurulma > 0); d.queue_free()
			print("adim %d %s: 40 denemede %d vurus" % [adim, nerede, vur])
	quit()
