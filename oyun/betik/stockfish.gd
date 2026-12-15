extends Node2D
## Stockfish. Gorsel: resmi Stockfish logosundaki balik (araclar/stockfish_kes.py, GPLv3). Lanetli: golge/balik.gdshader. Tur ilerledikce daha cok bozulur (zay_h).
## Degerlendirme cubugu Magnus'un CANINA bakar: beyaz = kalan can. Sayi: 3 vurusluk can kalinca gercek "mat sayisi" (-M3, -M2, -M1).
## arkada: Levy'nin arkasinda siluet (son atak). Degilse tek basina boss.
const Ciz = preload("res://betik/ciz.gd")
const CAM := Color(0.36, 0.92, 0.74)
var levy
var arkada := true
var gor := 0.0                 # gorunurluk
var gor_h := 0.0
var t := 0.0
var oran := 1.0                # oyuncunun cani 0..1
var mat := 9                   # kac vurus sonra olur
var sabit := false             # beraberlik: 0.00'da kilitli
var zay_h := 0.0; var derin_h := 47.0
var oran_c := 0.0; var sok := 0.0; var eski := 1.0      # sok: can birden dusunce cubuk sallanir
var cubuk := Node2D.new()      # iki halde de ekranin sag kenarinda
var atil := 0.0                # saldiriya baslarken one atilma
var derin := 1.0
var govde := Sprite2D.new(); var gm := ShaderMaterial.new()
var yuz_say := 0.0; var zay := 0.0      # zay: 0 saglam .. 1 dagilmis

func _ready() -> void:
	visible = false; gm.shader = load("res://golge/balik.gdshader")
	govde.texture = load("res://gorsel/stockfish.png"); govde.material = gm; govde.scale = Vector2(0.44, 0.50); govde.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(govde); cubuk.z_index = 1; add_child(cubuk); cubuk.draw.connect(_cubuk_ciz)
func gozler() -> Array: return [Vector2(-74, -5), Vector2(-74, -5)]
func _process(d: float) -> void:
	t += d
	gor = move_toward(gor, gor_h, d * 1.6)
	visible = gor > 0.0
	if not visible: derin = 1.0; return
	atil = move_toward(atil, 0.0, d * 2.4); derin = move_toward(derin, derin_h, d * 24.0)
	if oran < eski - 0.02 and not sabit: sok = 1.0
	eski = oran; sok = move_toward(sok, 0.0, d * 2.0)
	oran_c = lerpf(oran_c, 0.5 if sabit else oran, 1.0 - exp(-d * 5.0))
	position = levy.position + (Vector2(-6, -44) if arkada else Vector2(-18, 2)) + Vector2(-atil * 26.0, 0)
	scale = Vector2.ONE * ((1.75 if arkada else 1.0) + atil * 0.14)
	zay = move_toward(zay, zay_h, d * 0.5)
	cubuk.transform = transform.affine_inverse() * Transform2D(Ciz.h(Ciz.kt, 5.0) * 0.05 * sok, Vector2(555 + Ciz.h(Ciz.kt) * 5.0 * sok, 118))
	cubuk.queue_redraw()
	yuz_say += d * (6.5 + zay * 4.0 + atil * 5.0)
	if yuz_say >= 1.0: yuz_say = 0.0; _yuz_degis()
	gm.set_shader_parameter("k", float(Ciz.kt % 50)); gm.set_shader_parameter("guc", 0.62 + zay * 0.50 + atil * 0.45)
	govde.modulate = Color(0.80, 0.80, 0.80, gor) if arkada else Color(1, 1, 1, gor)
	queue_redraw()

func _yuz_degis() -> void:
	gm.set_shader_parameter("yuz", randf() * 50.0)
	govde.scale = Vector2(0.44 + randf_range(-0.03, 0.03), 0.56 + randf_range(-0.05, 0.07))
	govde.rotation = randf_range(-0.05, 0.05) * (1.0 + zay) - atil * 0.10; govde.position = Vector2(randf_range(-2, 2), randf_range(-3, 3))

func _draw() -> void:
	var a := gor
	for i in 7:      # kara hale (Levy'ninki gibi)
		var q := PackedVector2Array()
		for j in 24: q.append(Vector2(cos(j * TAU / 24) * 108, sin(j * TAU / 24) * 64) * (1.15 - i * 0.11 + Ciz.h(j + i * 30.0, Ciz.k / 2) * 0.06) + Vector2(2, 0))
		draw_colored_polygon(q, Color(0.006, 0.018, 0.016, 0.17 * a))
	if arkada: return
	var r := Color(CAM, a)
	Ciz.yazi(self, Vector2(-74, -82), "STOCKFISH", 19.0, r, 4.0, 1.3)
	Ciz.karala(self, Vector2(-14, 80), "ALL FORCED", 10.5, Color(0.40, 0.52, 0.46, 0.42 * a), 0.9, 5.0, 0.04)
	Ciz.yazi(self, Vector2(16, -82), "depth %d" % int(derin), 13.0, Color(CAM, 0.65 * a), 9.0, 1.0)

func _cubuk_ciz() -> void:
	var a := gor; var o := clampf(1.0 - oran_c, 0.02, 0.98); var c := Rect2(0, -78, 9, 160)      # o: koyu kismin payi
	var ky := []      # elle cizilmis gibi titreyen koseler: ust, sinir, alt
	for i in 6: ky.append(Vector2(c.position.x + (c.size.x if i % 2 else 0.0), c.position.y + c.size.y * [0.0, o, 1.0][i / 2]) + Vector2(Ciz.h(i + 60.0, Ciz.k), Ciz.h(i + 70.0, Ciz.k)) * Vector2(3.0, 2.0 if i / 2 != 1 else 0.6))
	var uv := PackedVector2Array(); var ak := Color(0.80, 0.86, 0.78, a).lerp(Color(1.0, 0.25, 0.18, a), maxf(sok, 0.5 + 0.5 * sin(t * 9.0) if mat <= 3 and not sabit else 0.0))
	cubuk.draw_primitive(PackedVector2Array([ky[2], ky[3], ky[5], ky[4]]), PackedColorArray([ak]), uv); cubuk.draw_primitive(PackedVector2Array([ky[0], ky[1], ky[3], ky[2]]), PackedColorArray([Color(0.03, 0.12, 0.10, a)]), uv)
	cubuk.draw_polyline(PackedVector2Array([ky[0], ky[1], ky[5], ky[4], ky[0]]), Color(CAM, a), 1.8)
	cubuk.draw_line(Vector2(-3, 2), Vector2(12, 2), Color(CAM, 0.5 * a), 1.0)      # esitlik cizgisi
	Ciz.yazi(cubuk, Vector2(-20, 98), puan_yazi(), 14.0 + sok * 5.0, Color(0.9, 1.0, 0.96, a) if mat > 3 or sabit else Color(1.0, 0.35, 0.28, a), 14.0, 1.2 + sok * 2.0)
func puan_yazi() -> String:
	if sabit: return "0.00"
	return "-M%d" % mat if mat <= 3 else "%+.2f" % ((oran_c - 0.5) * 14.0)
