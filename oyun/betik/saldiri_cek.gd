extends "res://betik/saldiri.gd"
## Sah cekme: her dalga sahi o anki yerinde tehdit eder. Kale: satir + sutun. Fil: iki capraz. Vezir: hepsi.
## At: L karelerine iner; yerinde duran kurtulur (satrancdaki gibi).
var UYAR := 0.74; const V := 1150.0; const BOY := 92.0; const KARE := 25.0
const CAP1 := Vector2(-0.7071, 0.7071); const CAP2 := Vector2(-0.7071, -0.7071)
const INIS := 0.24             # atlarin yerde kaldigi sure
var dalga := []                # t0, tip, o (NAN: henuz nisan almadi), n, u (uyari suresi)
var tex := {}
var yazi := Node2D.new()

func _ready() -> void:
	super()
	add_child(yazi); yazi.draw.connect(_yazi_ciz)      # ana dugumun efekti buna gecmez

func kur() -> void:
	for p in "rbnq": tex[p] = load("res://gorsel/tas_%s.png" % p)
	siyir_guc = 4.0; UYAR = 0.74 - 0.06 * mini(zorluk, 2)
	var n := 5 if kisalt else 9 + zorluk
	var z := 0.15; var once := ""
	for i in n:
		var l := ["r", "b", "n"] if zorluk < 2 or i < 2 else ["r", "b", "n", "n", "q"]
		l.erase(once); once = l[randi() % l.size()]
		var u := UYAR + (0.20 if once == "q" else 0.0)
		dalga.append({"t0": z, "tip": once, "o": Vector2(NAN, NAN), "n": i * 9, "u": u})
		z += u + 0.46 - 0.05 * mini(zorluk, 2)
	son = z + 0.45

func _process(d: float) -> void:
	for a in dalga:
		if is_nan(a.o.x) and t >= a.t0: a.o = sah.position - kutu.position
	super(d); yazi.queue_redraw()

func _yonler(tip: String) -> Array:
	match tip:
		"r": return [Vector2.LEFT, Vector2.DOWN]
		"b": return [CAP1, CAP2]
		"q": return [Vector2.LEFT, Vector2.DOWN, CAP1, CAP2]
	return []
func _kareler(a: Dictionary) -> Array:      # atin gidebildigi 8 kare; kutunun disindakiler atlanir
	var l := []
	for v in [Vector2(1, 2), Vector2(2, 1), Vector2(2, -1), Vector2(1, -2), Vector2(-1, -2), Vector2(-2, -1), Vector2(-2, 1), Vector2(-1, 2)]:
		var p: Vector2 = a.o + v * KARE
		if absf(p.x) < 104.0 and absf(p.y) < 68.0: l.append(kutu.position + p)
	return l
func _yar(a: Dictionary) -> float: return 7.5 if a.tip == "q" else 10.0

func seritler(z: float) -> Array:
	var l := []
	for a in dalga:
		if is_nan(a.o.x): continue
		var g := serit_g(z, a.t0, a.u)
		if g <= 0.0: continue
		var j := 0
		for y in _yonler(a.tip):
			l.append([kutu.position + a.o - y * 175.0, kutu.position + a.o + y * 175.0, _yar(a), g, a.n + j]); j += 1
		if a.tip == "n":
			for p in _kareler(a): l.append([p - Vector2(9, 0), p + Vector2(9, 0), 9.0, g, a.n + j]); j += 1
	return l

func _bur(a: Dictionary, z: float) -> float: return -330.0 + (z - a.t0 - a.u) * V
func carpanlar(z: float) -> Array:
	var l := []
	for a in dalga:
		var b: float = z - a.t0 - a.u
		if is_nan(a.o.x) or b < 0.0 or b > 0.7: continue
		var u := _bur(a, z)
		if u < 360.0:
			for y in _yonler(a.tip): l.append([kutu.position + a.o + y * (u - BOY * 0.86), kutu.position + a.o + y * (u - BOY * 0.12), _yar(a) - 0.5])
		if a.tip == "n" and b < INIS:
			for p in _kareler(a): l.append([p + Vector2(0, -7), p + Vector2(0, 7), 9.0])
	return l

func _draw() -> void:
	for a in dalga:
		var b: float = t - a.t0 - a.u
		if is_nan(a.o.x) or b < -0.14 or b > 0.8: continue
		if a.tip == "n":
			var dus := clampf(-b / 0.14, 0, 1); var j := 0      # yukaridan iner, sonra solar
			for p in _kareler(a):
				tas(tex.n, p + Vector2(0, 17.0 - dus * 120.0), -PI / 2, 0.0, 40.0 * (1.0 - 0.22 * smoothstep(0.0, 0.06, b) * (1.0 - smoothstep(0.06, 0.2, b))), 34.0, a.n + j * 5, 0.75, 1.0, 1.0 - smoothstep(INIS, INIS + 0.18, b)); j += 1
			continue
		if b < 0.0: continue
		var k := 0
		for y in _yonler(a.tip):
			for i in 2: tas(tex[a.tip], kutu.position + a.o + y * (_bur(a, t) - BOY - (1 - i) * 52.0), y.angle(), 0.0, BOY, 42.0, a.n + k * 5, 0.85, 1.0, 1.0 if i else 0.25)
			k += 1
	draw_set_transform(Vector2.ZERO)

func _yazi_ciz() -> void:
	for a in dalga:
		var b: float = t - a.t0
		if is_nan(a.o.x) or b > a.u: continue
		var s := "CHECK!"; var boy := 21.0 + 9.0 * maxf(0.0, 1.0 - b * 8.0)
		Ciz.yazi(yazi, kutu.position + Vector2(-Ciz.en(s, boy) / 2, -70.0), s, boy, Color(1.0, 0.36, 0.24, clampf((a.u - b) * 6.0, 0, 1)), a.n, 1.6)
