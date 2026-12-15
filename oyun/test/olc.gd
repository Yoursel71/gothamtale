extends Node
## Her dugumun _process ve _draw suresini olcer (masaustu). Kullanim: ... res://test/olc.tscn
var o; var n := 0; var top := {}
func _ready() -> void:
	load("res://betik/savas.gd").tekrar = true; seed(3)
	o = load("res://ana.tscn").instantiate(); add_child(o)
	await get_tree().create_timer(4.0).timeout
	_rapor("menu"); await get_tree().create_timer(0.1).timeout
	o._eylem("defend"); 
	while o.durum != 3: await get_tree().process_frame
	o.onay.emit()
	while o.durum != 5: await get_tree().process_frame
	await get_tree().create_timer(4.5).timeout
	_rapor("saldiri"); await get_tree().create_timer(0.3).timeout; get_tree().quit()
func _rapor(ad: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + ad + ".png")
	var P := Performance
	print("== %s  surec %.2f ms  cizim cagrisi %d  nesne %d  ucgen %d  fps %d" % [ad, P.get_monitor(P.TIME_PROCESS) * 1000, P.get_monitor(P.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), P.get_monitor(P.RENDER_TOTAL_OBJECTS_IN_FRAME), P.get_monitor(P.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Engine.get_frames_per_second()])
	for c in o.get_children():
		if not c.get_script(): continue
		var t0 := Time.get_ticks_usec()
		for i in 50: c._process(0.0001)
		var t1 := Time.get_ticks_usec()
		print("   %-28s islem %.3f ms" % [c.get_script().resource_path.get_file(), (t1 - t0) / 50000.0])
