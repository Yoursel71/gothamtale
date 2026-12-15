extends Node2D
## Lanetli Levy: yuz + farkli hizda donen 3 tahta + karalama yazi + kizil duman (yut.gd).
const Ciz = preload("res://betik/ciz.gd")
const DIZI := "rnbqkbnr"
var yuz: Sprite2D
var gm: ShaderMaterial
var kucuk := {}
var t := 0.0
var taslar: Node2D             # donen tahtalar: yuzun arkasinda, corruption efektiyle
var tgm := ShaderMaterial.new()
var yuz_sayac := 0.0
var son_k := -1; var son_kar := -1.0; var son_iyi := false; var son_dagil := false
var tl := []                   # taslar, dokuya gore sirali: [tahta, yer, doku, kutu, tohum, acik mi]
var tit := []; var tit_k := -1 # her tasin titremesi: saniyede 10 kez hesaplanir
var yuz_hizi := 9.0            # saniyede yuz degisimi (videodan biraz yavas)
var kararma := 0.0
var yuk := 0.0                 # videodaki gibi: yukarida bekler, yarim saniyede asagi suzulur, bekler, cikar
var yuk_h := -14.0
var yuk_say := 1.0
var kac := 0.0                 # FIGHT: yana kacis
var delirme := 0.0
var atil := 0.0                # saldiriya baslarken once gerilir, sonra one atilir
var iyi := false               # final: lanet kalkti, normal coach gorseli
var dagil := 0.0               # final: donen taslar etrafa sacilir
var tahtalar := [              # 5 tahta x 32 tas = 160
	{"c": 23.0, "h": 0.46, "a": 2.3, "s": 80.0, "i": 0.34}, {"c": 20.0, "h": -0.66, "a": 0.9, "s": 120.0, "i": 0.46}, {"c": 17.5, "h": 0.84, "a": 0.2, "s": 0.0, "i": 0.64},
	{"c": 15.0, "h": -1.15, "a": 2.8, "s": 160.0, "i": 0.78}, {"c": 12.8, "h": 1.50, "a": 1.4, "s": 40.0, "i": 0.95}]

func _ready() -> void:
	position = Vector2(466, 108)
	for p in "pnbrqk": kucuk[p] = load("res://gorsel/tas_%s.png" % p)
	tgm.shader = load("res://golge/buk.gdshader"); tgm.set_shader_parameter("ek", 0.75)
	taslar = Node2D.new(); taslar.material = tgm; taslar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	taslar.draw.connect(_tas_ciz); add_child(taslar)
	gm = ShaderMaterial.new(); gm.shader = load("res://golge/levy.gdshader")
	yuz = Sprite2D.new(); yuz.texture = load("res://gorsel/levy.png"); yuz.material = gm
	add_child(yuz)
	_yuz_degis()

func duzel() -> void:
	iyi = true; delirme = 0.0; kararma = 0.0
	yuz.texture = load("res://gorsel/levy_normal.png"); yuz.scale = Vector2(0.58, 0.58); yuz.rotation = 0.0; yuz.position = Vector2(0, 8)
	gm.set_shader_parameter("normal_oran", 1.0); gm.set_shader_parameter("guc", 0.0)
func _yuz_degis() -> void:
	if iyi: return
	var s := randf() * 50.0
	gm.set_shader_parameter("yuz", s)
	yuz.scale = Vector2(0.50 + randf_range(-0.07, 0.06), 0.53 + randf_range(-0.04, 0.06)) * (1.0 + delirme * 0.12)
	yuz.rotation = randf_range(-0.05, 0.05) * (1.0 + delirme * 3.0)
	yuz.position = Vector2(randf_range(-2, 2), 4 + randf_range(-2, 2))

func _process(d: float) -> void:
	t += d
	yuz_sayac += d * yuz_hizi * (1.0 + delirme * 1.5)
	if yuz_sayac >= 1.0: yuz_sayac = 0.0; _yuz_degis()
	for b in tahtalar: b.a += b.h * d * (1.0 + delirme * 2.5)
	gm.set_shader_parameter("k", float(Ciz.kt % 50))
	gm.set_shader_parameter("kararma", kararma)
	yuk_say -= d
	if yuk_say <= 0.0: yuk_say = randf_range(1.2, 2.2); yuk_h = -yuk_h
	yuk = lerpf(yuk, yuk_h, 1.0 - exp(-d * 6.0))
	if iyi: yuk = lerpf(yuk, 0.0, d * 4.0)
	atil = move_toward(atil, 0.0, d * 1.7)
	var at := -sin((1.0 - atil) * PI * 1.5) * atil if atil > 0.0 else 0.0      # + geri, - one
	var o := 1.0 - at * 0.16; scale = Vector2(o, o * (1.0 + at * 0.10))
	position = Vector2(466 + kac + at * 20.0 + sin(t * 2.3) * 1.5, 116 + yuk * 1.25 + sin(t * 1.6) * 2.0)
	tgm.set_shader_parameter("t", t * 1.25)
	if son_k != Ciz.k or son_kar != snappedf(kararma, 0.34) or iyi != son_iyi: son_k = Ciz.k; son_kar = snappedf(kararma, 0.34); son_iyi = iyi; queue_redraw()
	if dagil < 1.0 or not son_dagil: son_dagil = dagil >= 1.0; taslar.queue_redraw()

func gozler() -> Array:
	var r := []
	for x in [-11.0, 11.0]: r.append(yuz.position + Vector2(x, -17).rotated(yuz.rotation))
	return r

func _draw() -> void:
	if iyi: return
	# kara hale
	for i in 7:
		var q := PackedVector2Array()
		for j in 22:
			var a := j * TAU / 22
			q.append(Vector2(cos(a) * 62, sin(a) * 82) * (1.15 - i * 0.11 + Ciz.h(j + i * 30.0, Ciz.k / 2) * 0.05) + Vector2(0, 6))
		draw_colored_polygon(q, Color(0.02, 0.008, 0.008, 0.15))
	# karalama yazi
	var y := Color(0.50, 0.45, 0.43, 0.42 * (1.0 - kararma * 0.6))
	Ciz.karala(self, Vector2(-112, -99), "HOW TO LOSE AT CHESS", 13.0, y, 1.1, 3.0, 0.03)
	Ciz.karala(self, Vector2(-62, -80), "EPISODE 64 MAGNUS", 8.5, Color(y, y.a * 0.8), 0.8, 12.0, 0.05)
	Ciz.karala(self, Vector2(34, 98), "NO DRAWS", 8.0, Color(y, y.a * 0.6), 0.8, 22.0, -0.12)

func _tas_ciz() -> void:
	if dagil >= 1.0: return
	if tl.is_empty():
		for b in tahtalar:
			for ad in ["p", "r", "n", "b", "q", "k"]:
				var tx: Texture2D = kucuk[ad]; var b2 := Vector2(tx.get_size()) * 17.0 / tx.get_height() * 1.55
				for s in [0, 1, 6, 7]:
					for x in 8:
						if ad == (DIZI[x] if s == 0 or s == 7 else "p"): tl.append([b, (Vector2(x, s) - Vector2(3.5, 3.5)) * float(b.c), tx, Rect2(-b2 / 2, b2), float(b.s + s * 8 + x), s < 2])
	if tit_k != Ciz.kt:
		var kk := Ciz.kt; tit_k = kk; tit.clear()
		for q in tl:
			var n: float = q[4]
			tit.append([Vector2(Ciz.h(n, kk), Ciz.h(n + 3.0, kk)) * 1.1, Transform2D(Ciz.h(n, 7.0) * 0.6, Vector2(1.0 + Ciz.h(n, kk) * 0.38, 1.1 + Ciz.h(n + 5.0, kk) * 0.55), Ciz.h(n + 8.0, kk) * 0.75, Vector2.ZERO)])
	var par := 1.0 - kararma * 0.75; var gor := 1.0 - dagil; var ac := 1.0 + dagil * 5.0; var yy := position.y - 108
	var t1 := t * 1.9; var t2 := t * 1.5
	for j in tl.size():
		var q: Array = tl[j]; var b: Dictionary = q[0]
		var v: Vector2 = (q[1] as Vector2).rotated(b.a)
		v += Vector2(sin(v.y * 0.055 + t1), cos(v.x * 0.06 + t2)) * 6.5 + tit[j][0]      # hepsinde ayni bozulma alani
		if absf(v.y + yy) > 112: v.y *= 0.92
		taslar.draw_set_transform_matrix(Transform2D(b.a, v * ac) * (tit[j][1] as Transform2D))
		var i: float = b.i * par
		taslar.draw_texture_rect(q[2], q[3], false, Color((0.94 if q[5] else 0.30) * i, 1.0, fmod(q[4] * 7.0, 50.0) / 50.0, (1.0 if q[5] else 0.9) * gor))      # parlaklik, guc, tohum
	taslar.draw_set_transform(Vector2.ZERO)
