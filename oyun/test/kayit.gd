extends Node
## Oyunu normal hizda acar ve oyunun icinden kaydeder: yalniz oyunun goruntusu + sesi. Pencere kapaninca biter.
## godot --path oyun res://test/kayit.tscn -- <klasor>
const FPS := 60
var cik := ""; var boru: FileAccess; var ses_d: FileAccess; var ses: AudioEffectCapture
var t0 := 0; var yazilan := 0; var kuyruk := []; var kilit := Mutex.new(); var isaret := Semaphore.new(); var isci := Thread.new(); var dur := false; var atilan := 0
func _ready() -> void:
	cik = OS.get_cmdline_user_args()[0]
	var ag := get_tree(); get_parent().remove_child.call_deferred(self)
	await get_tree().process_frame
	ag.root.add_child(self); ag.change_scene_to_file("res://ana.tscn"); await ag.process_frame; await ag.process_frame
	var b := get_viewport().get_texture().get_image().get_size()
	var p := OS.execute_with_pipe("ffmpeg", ["-v", "quiet", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % [b.x, b.y], "-r", str(FPS), "-i", "pipe:0", "-c:v", "libx264rgb", "-qp", "0", "-preset", "ultrafast", cik + "/g.mkv"])
	boru = p.stdio
	ses = AudioEffectCapture.new(); ses.buffer_length = 2.0; AudioServer.add_bus_effect(0, ses)
	ses_d = FileAccess.open(cik + "/s.raw", FileAccess.WRITE)
	await ag.process_frame; ses.clear_buffer(); t0 = Time.get_ticks_usec(); isci.start(_yaz)
	RenderingServer.frame_post_draw.connect(_kare)
	print("KAYIT BASLADI %s hz=%d" % [b, int(AudioServer.get_mix_rate())])
func _kare() -> void:
	var n := ses.get_frames_available()
	if n > 0: ses_d.store_buffer(ses.get_buffer(n).to_byte_array())
	var hedef := int((Time.get_ticks_usec() - t0) * FPS / 1000000.0) + 1
	if hedef <= yazilan: return
	if hedef % 30 == 0 and FileAccess.file_exists(cik + "/dur"): get_tree().quit()
	var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8)
	kilit.lock(); kuyruk.append([g.get_data(), hedef - yazilan]); var u := kuyruk.size(); kilit.unlock(); isaret.post()
	atilan = maxi(atilan, u); yazilan = hedef
func _yaz() -> void:
	while true:
		isaret.wait()
		kilit.lock(); var q = kuyruk.pop_front(); kilit.unlock()
		if q == null:
			if dur: return
			continue
		for i in q[1]: boru.store_buffer(q[0])
func _exit_tree() -> void:
	if t0 == 0: return
	RenderingServer.frame_post_draw.disconnect(_kare); dur = true; isaret.post(); isci.wait_to_finish()
	boru.close(); ses_d.close(); print("KAYIT BITTI kare=%d sure=%.1f en uzun kuyruk=%d" % [yazilan, yazilan / float(FPS), atilan])
