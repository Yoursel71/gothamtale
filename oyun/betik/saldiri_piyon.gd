extends "res://betik/saldiri.gd"
## 5. tur: piyon yagmuru. Sira sira iner, her sirada bosluk var. Kizaran piyon durur, titrer ve satrancdaki gibi CAPRAZ alir.
## kolay: Fischer'dan sonraki tur; seyrek ve yavas.
const BOY := 40.0
var kolay := false
var tex: Texture2D = load("res://gorsel/tas_p.png")
var l_p := []                  # t0, x, v, n, av (capraz alan mi), yon (NAN: daha secmedi)

func kur() -> void:
	siyir_guc = 1.5; siyir_m = 16.0
	var sira := 7 if kisalt else (9 if kolay else 13 + zorluk * 2)
	var ara := 0.95 if kolay else 0.80
	var v := 72.0 if kolay else 96.0
	var g := 3.0                                  # bosluk sutunu (0..6)
	for i in sira:
		g = clampf(g + [-2.0, -1.0, 1.0, 2.0][randi() % 4], 0, 6)
		for x in 7:
			if absf(x - g) < (1.6 if kolay else 0.6): continue
			if randf() < (0.35 if kolay else 0.12): continue
			l_p.append({"t0": 0.1 + i * ara + (x % 2) * 0.10, "x": (x - 3) * 28.0 + randf_range(-2, 2), "v": v, "n": i * 7 + x * 3, "av": false, "yon": NAN})
		if not kolay and i >= 2 and i % 2 == 0:      # avci: bosluk tarafinda durur
			l_p.append({"t0": 0.1 + i * ara + 0.35, "x": (clampf(g + (2 if g < 3 else -2), 0, 6) - 3) * 28.0, "v": v * 1.25, "n": i * 5 + 1, "av": true, "yon": NAN})
	son = 0.1 + sira * ara + 190.0 / v

const DUR_Y := -34.0; const BEK := 0.62; const CV := 330.0
func _dur_t(a: Dictionary) -> float: return a.t0 + (DUR_Y + 110.0) / a.v
func _process(d: float) -> void:
	for a in l_p:
		if a.av and is_nan(a.yon) and t >= _dur_t(a): a.yon = 1.0 if sah.position.x > kutu.position.x + a.x else -1.0
	super(d)

func _yer(a: Dictionary, z: float) -> Vector2:      # piyonun ayagi (kutu merkezine gore)
	var y: float = -110.0 + (z - a.t0) * a.v
	if not a.av or z < _dur_t(a): return Vector2(a.x, y)
	var b: float = z - _dur_t(a) - BEK
	if b < 0.0 or is_nan(a.yon): return Vector2(a.x, DUR_Y)
	return Vector2(a.x, DUR_Y) + Vector2(a.yon, 1.0).normalized() * b * CV

func seritler(z: float) -> Array:
	var l := []
	for a in l_p:
		if not a.av or is_nan(a.yon): continue
		var g := serit_g(z, _dur_t(a), BEK)
		if g > 0.0:
			var p: Vector2 = kutu.position + Vector2(a.x, DUR_Y - BOY * 0.4)
			l.append([p, p + Vector2(a.yon, 1.0).normalized() * 150.0, 11.0, g, a.n])
	return l

func carpanlar(z: float) -> Array:
	var l := []
	for a in l_p:
		if z < a.t0: continue
		var p := _yer(a, z)
		if p.y < -62.0 or p.y > 112.0: continue
		var m: Vector2 = kutu.position + p
		l.append([m + Vector2(0, -BOY * 0.68), m + Vector2(0, -BOY * 0.18), 6.5])
	return l

func _draw() -> void:
	for a in l_p:
		if t < a.t0: continue
		var p := _yer(a, t)
		if p.y > 260.0: continue
		var gir := clampf((p.y + 110.0) / 22.0, 0, 1)
		var bek: bool = a.av and t > _dur_t(a) and t < _dur_t(a) + BEK
		var m: Vector2 = kutu.position + p + (Vector2(Ciz.h(a.n, t * 40.0), 0) * 3.0 if bek else Vector2.ZERO)
		var en := 33.0 * (1.15 if a.av else 1.0)
		tas(tex, m, -PI / 2, 0.0, BOY * (1.15 if a.av else 1.0), en, a.n, 0.95 if a.av else 0.62, 0.55 if bek and int(t * 14.0) % 2 else 1.0, gir)
	draw_set_transform(Vector2.ZERO)
