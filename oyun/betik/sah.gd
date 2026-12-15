extends Node2D
## Oyuncunun ruhu: kirmizi sah.
const Ciz = preload("res://betik/ciz.gd")
var kutu
var tex: Texture2D = load("res://gorsel/kucuk_k.png")
var yer := Vector2(8, 18)
var aktif := false
var gorunur := 0.0
var dokunulmaz := 0.0
var iz := []
var itki := Vector2.ZERO      # telefonda surukleme: parmagin gittigi yol, sinirli hizla
var ust := -INF               # kaleler yukariyi tutunca sah bunun ustune cikamaz
const R := 3.4
func _process(d: float) -> void:
	gorunur = move_toward(gorunur, 1.0 if aktif else 0.0, d * 4.0)
	dokunulmaz = maxf(0.0, dokunulmaz - d)
	iz.push_front(position); if iz.size() > 7: iz.pop_back()
	if aktif and not kutu.kapaniyor:
		var v := Vector2(_t([KEY_RIGHT, KEY_D]) - _t([KEY_LEFT, KEY_A]), _t([KEY_DOWN, KEY_S]) - _t([KEY_UP, KEY_W]))
		if v.length() > 1.0: v = v.normalized()
		yer += v * (56.0 if _t([KEY_X, KEY_SHIFT]) > 0.0 else 134.0) * d
		if itki != Vector2.ZERO:
			var m := itki.limit_length(210.0 * d); yer += m; itki -= m
		var s: Vector2 = kutu.boy / 2 - Vector2(8, 9)
		yer = yer.clamp(Vector2(-s.x, minf(maxf(-s.y, ust + 6.0), s.y)), s)
	if not kutu.kapaniyor: position = kutu.dunya(yer)      # kutu kapanirken sah yerinde kalip soner
	queue_redraw()
func _t(l: Array) -> float:
	for a in l:
		if Input.is_physical_key_pressed(a): return 1.0
	return 0.0
func _draw() -> void:
	if gorunur <= 0.0: return
	var a := gorunur
	if dokunulmaz > 0.0 and int(dokunulmaz * 14.0) % 2 == 0: a *= 0.35
	for i in [6, 4, 2]:      # hizli giderken soluk iz
		if i < iz.size() and position.distance_to(iz[i]) > 4.0: draw_texture_rect(tex, Rect2(iz[i] - position - Vector2(8, 8.5), Vector2(16, 16)), false, Color(0.9, 0.05, 0.07, a * (0.30 - i * 0.035)))
	draw_set_transform(Vector2.ZERO, (0.0 if kutu.kapaniyor else kutu.rotation * 0.8) + Ciz.h(Ciz.k, 1.0) * 0.07, Vector2(1.0 + Ciz.h(Ciz.k, 2.0) * 0.06, 1.0 + Ciz.h(Ciz.k, 3.0) * 0.06))
	for o in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		draw_texture_rect(tex, Rect2(Vector2(-9, -9.5) + o, Vector2(18, 18)), false, Color(0.16, 0.0, 0.0, a))
	draw_texture_rect(tex, Rect2(-9, -9.5, 18, 18), false, Color(1.0, 0.07, 0.08, a))
