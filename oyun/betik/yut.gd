extends Node2D
## Levy tasi yok eder: gozlerinden TASA DOGRU kizil duman cikar, tas oldugu yerde
## dev gibi bozulur ve kuculup erir. Lazer yok, parlama yok.
const Ciz = preload("res://betik/ciz.gd")
const SURE := 0.75
var levy
var t := 9.0
var hedef := Vector2.ZERO      # tasin yeri
var tas: Sprite2D
var gm := ShaderMaterial.new()
var son_k := -1; var son_c := -1
func _ready() -> void:
	gm.shader = load("res://golge/buk.gdshader")
	tas = Sprite2D.new(); tas.material = gm; tas.visible = false
	tas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; add_child(tas)
func basla(ad: String, yer: Vector2, goster := true) -> void:
	hedef = yer; t = 0.0; son_k = -1; tas.texture = load("res://gorsel/tas_%s.png" % ad); tas.visible = goster
	_poz()
func _poz() -> void:
	# saniyede ~11 kez bambaska bir sekle girer
	var o := t / SURE
	var b := lerpf(62.0, 18.0, pow(o, 0.8)) / tas.texture.get_height() * 1.65
	tas.scale = Vector2(b * randf_range(0.9, 1.35), b * randf_range(0.9, 1.25))
	tas.rotation = randf_range(-PI, PI)
	tas.position = hedef + Vector2(randf_range(-9, 9), randf_range(-7, 7)) * (1.0 - o)
	tas.modulate = Color(lerpf(0.80, 0.55, o), 0.9, randf() * 0.46, 1.0)
func _process(d: float) -> void:
	if t > 2.0: return
	t += d
	gm.set_shader_parameter("t", t * 0.6)
	if t >= SURE: tas.visible = false
	elif int(t * 11.0) != son_k: son_k = int(t * 11.0); _poz()
	self_modulate.a = smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.55, 1.3, t))
	if t < 0.09 or int(t * 15.0) != son_c: son_c = int(t * 15.0); queue_redraw()
func _draw() -> void:
	if t > 1.3: return
	var P := PackedVector2Array(); var I := PackedInt32Array(); var C := PackedColorArray()
	var gz: Array = levy.gozler()
	for g in 2:
		var goz: Vector2 = levy.position + gz[g]
		var yol := hedef - goz; var yon := yol.normalized(); var dik := yon.orthogonal()
		for s in 11:      # 0-8: ust uste ince firca izleri (duman), 9-10: videodaki catlak koyu cizgi
			var n := g * 40.0 + s * 7.0; var koyu := s > 8
			var boy := yol.length() * (1.0 if koyu else 1.04 + Ciz.h(n, Ciz.kt) * 0.12) * clampf(t / 0.07, 0, 1)
			var en := 1.1 if koyu else 2.6 + absf(Ciz.h(n + 1.0, Ciz.kt)) * 5.0
			var sol := PackedVector2Array(); var sag := PackedVector2Array()
			for j in 12:
				var o := j / 11.0
				var x := Ciz.h(n + 2.0) * 6.0 * o + sin(o * 5.0 + t * 9.0 + n) * 2.0 * o + Ciz.h(n + j * 3.0, Ciz.kt) * 1.5
				var w := en * lerpf(0.45, 1.25, o) * (1.0 - 0.5 * smoothstep(0.9, 1.0, o))
				var m := goz + yon * (o * boy)
				sol.append(m + dik * (x - w)); sag.append(m + dik * (x + w))
			var r := Color(0.20, 0.0, 0.01, 0.75) if koyu else Color(0.50 + Ciz.h(n + 5.0) * 0.12, 0.0, 0.015, 0.17)
			for j in 12:
				var b := P.size(); P.append(sol[j]); P.append(sag[j]); C.append(r); C.append(r)
				if j < 11: I.append_array([b, b + 1, b + 3, b, b + 3, b + 2])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), I, P, C)
