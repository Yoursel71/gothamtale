extends "res://betik/saldiri.gd"
## 7. tur: Levy'nin bakisi. Serit yanar, sonra gozlerinden videodaki gibi iki catlak koyu kizil cizgi ve aralarinda pus gelir.
## Neon/parlak isin YOK (kullanici "AI gibi" buldu). Arada atlar da gecer.
var UYAR := 0.78; const YAK := 0.34; const SON := 0.45
var bakis := []                # t0, sap (sahin yanina sapma), o (kaynak), y (yon), n
var atlar := []
var tex: Texture2D = load("res://gorsel/tas_n.png")
var duman := Node2D.new()

func _ready() -> void:
	super()
	duman.show_behind_parent = true; add_child(duman)      # ana dugumun efekti buna gecmez

func kur() -> void:
	siyir_guc = 3.5; UYAR = 0.78 - 0.08 * mini(zorluk, 2)
	var n := 6 if kisalt else 12 + zorluk * 3
	var z := 0.15
	for i in n:
		bakis.append({"t0": z, "sap": 0.0, "o": Vector2.ZERO, "y": Vector2.ZERO, "n": i * 7})
		if i >= 3 - zorluk: bakis.append({"t0": z, "sap": [46.0 - 4.0 * zorluk, -46.0 + 4.0 * zorluk][i % 2], "o": Vector2.ZERO, "y": Vector2.ZERO, "n": i * 7 + 3})
		if i >= 7 - 2 * zorluk and i % 2: bakis.append({"t0": z, "sap": [-92.0, 92.0][i / 2 % 2], "o": Vector2.ZERO, "y": Vector2.ZERO, "n": i * 7 + 5})
		if i >= 5 - zorluk and i % 3 == 2: atlar.append({"t0": z + 0.55, "y": [-40.0, 40.0][i / 3 % 2], "n": i * 5})
		z += 0.98 - 0.14 * mini(zorluk, 2)
	son = z + UYAR + 0.35

func _process(d: float) -> void:
	var kar := 0.0
	for a in bakis:
		if a.y == Vector2.ZERO and t >= a.t0:
			var g: Array = levy.gozler()
			a.o = levy.position + (g[0] + g[1]) / 2.0
			var hedef: Vector2 = sah.position + Vector2(0, a.sap)
			a.y = (hedef - a.o).normalized()
		var b: float = t - a.t0 - UYAR
		if b > 0.0 and b < YAK + SON: kar = maxf(kar, 1.0 - clampf((b - YAK) / SON, 0, 1))
	levy.kararma = kar
	super(d); _isinlar()
func _exit_tree() -> void: levy.kararma = 0.0

func seritler(z: float) -> Array:
	var l := []
	for a in bakis:
		if a.y == Vector2.ZERO: continue
		var g := serit_g(z, a.t0, UYAR - 0.06)
		if g > 0.0: l.append([a.o + a.y * 26.0, a.o + a.y * 330.0, 10.0, g, a.n])
	return l
func carpanlar(z: float) -> Array:
	var l := []
	for a in bakis:
		var b: float = z - a.t0 - UYAR
		if a.y != Vector2.ZERO and b > 0.0 and b < YAK: l.append([a.o, a.o + a.y * 480.0, 8.5])
	for a in atlar:
		var x: float = 600.0 - (z - a.t0) * 330.0
		if z > a.t0 and x > 70.0 and x < 470.0: l.append([Vector2(x + 18, kutu.position.y + a.y), Vector2(x + 84, kutu.position.y + a.y), 9.0])
	return l

func _draw() -> void:
	for a in atlar:
		var x: float = 600.0 - (t - a.t0) * 330.0
		if t > a.t0 and x > -130.0: tas(tex, Vector2(x + 96, kutu.position.y + a.y), PI, 0.0, 96.0, 42.0, a.n, 0.92)
	draw_set_transform(Vector2.ZERO)

## Her isin kendi dugumu: sekli saniyede 10 kez hesaplanir, arada yalniz solar (her karede cizmek oyunu kastiriyordu).
func _isinlar() -> void:
	for a in bakis:
		var b: float = t - a.t0 - UYAR
		if a.y == Vector2.ZERO or b < 0.0: continue
		if b > YAK + SON:
			if a.has("dug"): a.dug.queue_free(); a.erase("dug"); a.bit = true
			continue
		if a.has("bit"): continue
		if not a.has("dug"):
			var n := Node2D.new(); n.draw.connect(_isin_ciz.bind(a, n)); duman.add_child(n); a.dug = n; a.kt = -1
		a.dug.modulate.a = 1.0 - smoothstep(YAK * 0.8, YAK + SON, b)
		if a.kt != Ciz.kt or b < 0.07: a.kt = Ciz.kt; a.dug.queue_redraw()
func _isin_ciz(a: Dictionary, n: Node2D) -> void:
	var uz := 480.0 * clampf((t - a.t0 - UYAR) / 0.05, 0.02, 1)
	var P := PackedVector2Array(); var I := PackedInt32Array(); var C := PackedColorArray()
	for i in 5: _yol(a, uz, 0.0, 10.5 + i * 3.6, Color(0.50, 0.03, 0.04, 0.16), a.n + i * 9.0, 3.0, P, I, C)      # pus: ust uste genis, soluk seritler
	for k in [-1.0, 1.0]:      # iki catlak koyu cizgi
		_yol(a, uz, k * 8.5, 2.6, Color(0.30, 0.0, 0.01, 0.85), a.n + k * 31.0, 2.6, P, I, C)
		_yol(a, uz, k * 8.5, 1.0, Color(0.10, 0.0, 0.0, 0.8), a.n + k * 31.0, 2.6, P, I, C)
	RenderingServer.canvas_item_add_triangle_array(n.get_canvas_item(), I, P, C)
func _yol(a: Dictionary, uz: float, kay: float, w: float, r: Color, n: float, puruz: float, P: PackedVector2Array, I: PackedInt32Array, C: PackedColorArray) -> void:
	var dik: Vector2 = (a.y as Vector2).orthogonal()
	for j in 25:
		var m: Vector2 = a.o + a.y * (uz * j / 24.0) + dik * (kay * smoothstep(-0.02, 0.06, j / 24.0) + Ciz.h(n + j, Ciz.kt) * puruz)
		var e := w * (1.0 + Ciz.h(n + j * 3.0, Ciz.kt) * 0.35); var b := P.size()
		P.append(m - dik * e); P.append(m + dik * e); C.append(r); C.append(r)
		if j < 24: I.append_array([b, b + 1, b + 3, b, b + 3, b + 2])
