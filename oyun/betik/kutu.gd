extends Node2D
## Yesil savas kutusu: donerek acilir, egik durur, duzelir; sonunda egilip donerek kuculur.
const Ciz = preload("res://betik/ciz.gd")
var boy := Vector2(196, 123)
var olcek := Vector2.ZERO
var aci := 0.0
var oyna := 0.0                # 0..1: saldirida hafifce egilip kayar
var oynasin := false
var kapaniyor := false
var kay := Vector2.ZERO        # kapanirken panele dogru yol
const PANEL := Vector2(286, 238)
var t := 0.0
var son_k := -1; var son_o := Vector2.ZERO
const YER := Vector2(302, 118)
func _ready() -> void: position = YER; visible = false
func _process(d: float) -> void:
	oyna = move_toward(oyna, 1.0 if oynasin else 0.0, d * 1.6)
	t = t + d if oyna > 0.0 else 0.0
	rotation = aci + sin(t * 1.5) * 0.055 * oyna
	position = YER + Vector2(sin(t * 1.15) * 6.0, sin(t * 1.9) * 4.5) * oyna + kay
	if visible and (son_k != Ciz.k or son_o != olcek): son_k = Ciz.k; son_o = olcek; queue_redraw()
func ac() -> void:
	kapaniyor = false; kay = Vector2.ZERO
	visible = true; olcek = Vector2(0.04, 0.04); aci = -2.9; rotation = aci
	var tw := create_tween()
	tw.tween_property(self, "olcek", Vector2(0.50, 0.95), 0.26).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(self, "aci", -0.82, 0.26).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "olcek", Vector2(1.03, 0.97), 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "aci", -0.24, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.42)
	tw.tween_property(self, "aci", 0.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "olcek", Vector2.ONE, 0.28)
	await tw.finished
	oynasin = true
func kapa() -> void:
	# videodaki gibi: once geriye yatar, sonra saat yonunde tam tur atarken kuculur; en sonda alttaki panele girip kaybolur
	oynasin = false; kapaniyor = true
	var tw := create_tween()
	tw.tween_property(self, "aci", -0.32, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "aci", TAU + 0.9, 0.86).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(self, "olcek", Vector2(0.10, 0.10), 0.86).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(self, "kay", PANEL - YER, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN).set_delay(0.24)
	await tw.finished
	visible = false; aci = 0.0

func dunya(v: Vector2) -> Vector2: return position + (v * olcek).rotated(rotation)
func _draw() -> void:
	# videodaki cizgi: uzun yumusak dalgalar, koseler sivri, kalinligi degisen yesil firca
	var p := Ciz.kutu(Vector2.ZERO, boy * olcek)
	var q := PackedVector2Array(); var g := clampf(olcek.x, 0.25, 1.0)
	for i in 4:
		var a := p[i]; var b := p[(i + 1) % 4]; var n := maxi(2, int(a.distance_to(b) / 6.0)); var dik := (b - a).normalized().orthogonal()
		var f1 := Ciz.h(i, Ciz.k) * 1.4 + i * 2.0; var f2 := Ciz.h(i + 7.0, Ciz.k) * 1.4
		for j in n:
			var o := float(j) / n; var l := o * a.distance_to(b)
			var y := (sin(l * 0.052 + f1) * 2.1 + sin(l * 0.12 + f2) * 1.0) * g * smoothstep(0.0, 0.08, o) * smoothstep(1.0, 0.92, o)
			q.append(a.lerp(b, o) + dik * (y + Ciz.h(i * 40.0 + j, Ciz.k) * 0.35))
	draw_colored_polygon(q, Color(0.040, 0.028, 0.026, 0.78))
	Ciz.firca(self, q, Color8(34, 214, 40), 2.9 * lerpf(0.7, 1.0, g), 5.0)
