extends Node
## Dokunma testi: GE_MOBIL=1 ile. Olaylar gercek dokunus olarak gonderilir, sonuclar yazilir.
var o; var m
func _tik(i: int, p: Vector2, b: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = b; get_viewport().push_input(e, true)
func _kay(i: int, p: Vector2, r: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; get_viewport().push_input(e, true)
func _b(t: float) -> void: await get_tree().create_timer(t).timeout
func _yaz(ad: String, dogru: bool) -> void: print("%s  %s" % ["GECTI" if dogru else "KALDI", ad])
func _ready() -> void:
	load("res://betik/savas.gd").tekrar = true; seed(3)
	o = load("res://ana.tscn").instantiate(); add_child(o); await _b(4.0); m = o.mobil
	m.ayar.tuslu = true; m._yerles()
	var y: Vector2 = m._yon_m(); var r: float = m._yb() * 0.33
	_tik(0, y + Vector2(r, 0), true); await _b(0.1); _yaz("menude sag", m.basili.keys() == [KEY_RIGHT] and o.ui.secili == 1)
	_kay(0, y - Vector2(r, 0), Vector2(-2 * r, 0)); await _b(0.1); _yaz("kaydirinca sol", m.basili.keys() == [KEY_LEFT] and o.ui.secili == 0)
	_tik(0, y, false); await _b(0.1); _yaz("birakinca bos", m.basili.is_empty())
	o._eylem("defend")
	while o.durum != o.D.OKU: await get_tree().process_frame
	await _b(0.3); _tik(0, m._ok_m(), true); _tik(0, m._ok_m(), false); await _b(0.2)
	while o.durum != o.D.SALDIRI:
		_tik(0, m._ok_m(), true); await _b(0.05); _tik(0, m._ok_m(), false); await _b(0.3)
	await _b(0.6)
	var a: Vector2 = o.sah.yer
	_tik(0, y + Vector2(r, 0), true); await _b(0.15); var hz: float = (o.sah.yer - a).x; _yaz("saldirida sag (%.0f)" % hz, hz > 5)
	_kay(0, y + Vector2(-r, -r), Vector2.ZERO); await _b(0.02); _yaz("capraz", m.basili.has(KEY_LEFT) and m.basili.has(KEY_UP) and m.basili.size() == 2)
	_tik(1, m._geri_m(), true); await _b(0.02); _yaz("ikinci parmak yavas", m.basili.has(KEY_X) and m.basili.size() == 3)
	if OS.get_cmdline_user_args().size(): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	_tik(1, m._geri_m(), false); _tik(0, y, false); await _b(0.05); _yaz("hepsi birakildi", m.basili.is_empty())
	m.ayar.tuslu = false; m._yerles(); a = o.sah.yer
	_tik(0, Vector2(300, 300), true); _kay(0, Vector2(340, 300), Vector2(40, 0)); await _b(0.3); _yaz("surukleme %s" % (o.sah.yer - a), (o.sah.yer - a).x > 15)
	_tik(0, Vector2(340, 300), false); await _b(0.05); _yaz("surukleme bitti", m.parmak.is_empty())
	get_tree().quit()
