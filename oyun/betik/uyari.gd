extends Node2D
## Tasin gececegi yolu gosteren titrek gri bant (videodaki gri serit). Her aciyla calisir: saldiri.seritler().
const Ciz = preload("res://betik/ciz.gd")
var s
var vardi := false; var say := 0.0
func _process(_d: float) -> void:
	var v := is_instance_valid(s)
	say += _d
	if (v and say > 0.045) or v != vardi: say = 0.0; queue_redraw()      # saniyede ~20: her karede hesaplamak kastiriyordu
	vardi = v
func _draw() -> void:
	if not is_instance_valid(s): return
	var gv: Array = s.guvenli(s.t)
	if not gv.is_empty() and gv[2] > 0.0:
		var c := PackedVector2Array()
		for i in 18: c.append(gv[0] + Vector2.from_angle(i * TAU / 18) * (gv[1] + Ciz.h(i, Ciz.k) * 1.3))
		draw_colored_polygon(c, Color(0.13, 0.84, 0.16, 0.07 * gv[2])); Ciz.cizgi(self, c, Color(0.13, 0.84, 0.16, 0.50 * gv[2]), 1.3)
	for k in s.seritler(s.t):
		var g: float = k[3]
		if g <= 0.0: continue
		var y: Vector2 = (k[1] - k[0]).normalized().orthogonal() * float(k[2])
		var q := Ciz.dalga(PackedVector2Array([k[0] - y, k[1] - y, k[1] + y, k[0] + y]), k[4] + 2.0, 2.6, 15.0)
		draw_colored_polygon(q, Color(0.62, 0.55, 0.55, 0.26 * g))
		Ciz.cizgi(self, q, Color(0.8, 0.7, 0.7, 0.4 * g), 1.0)
