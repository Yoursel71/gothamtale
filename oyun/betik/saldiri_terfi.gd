extends "res://betik/saldiri.gd"
## Terfi: piyonlar asagi yurur; son yataya varan vezir olur ve bes yone birden acilir. Yollar once yanar.
const BOY := 42.0; const SONY := 45.0; const V := 1000.0; const UZ := 92.0
const YON := [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(-0.7071, -0.7071), Vector2(0.7071, -0.7071)]
var UYAR := 0.72; var YUR := 118.0
var p_tex: Texture2D = load("res://gorsel/tas_p.png"); var v_tex: Texture2D = load("res://gorsel/tas_q.png")
var l_p := []                  # t0, x, n
var isik := Node2D.new()
var dedi := 0

func _ready() -> void:
	super()
	isik.show_behind_parent = true; add_child(isik); isik.draw.connect(_isik_ciz)

func kur() -> void:
	siyir_guc = 2.6; siyir_m = 15.0
	UYAR = 0.72 - 0.06 * mini(zorluk, 2); YUR = 118.0 + 12.0 * zorluk
	var n := 4 if kisalt else 7 + zorluk
	var z := 0.1; var once := 3
	for i in n:
		var adet := 1 if i < 1 or zorluk == 0 and i % 2 else 2
		var s := [0, 1, 2, 3, 4, 5, 6]; s.erase(once); s.shuffle()
		var a: int = s[0]; once = a
		l_p.append({"t0": z, "x": (a - 3) * 28.0, "n": i * 11})
		if adet > 1:
			var b: int = (a + 3 + randi() % 2) % 7
			l_p.append({"t0": z + (0.0 if zorluk < 2 else 0.16), "x": (b - 3) * 28.0, "n": i * 11 + 5})
		z += 1.45 - 0.13 * mini(zorluk, 2)
	son = z + 146.0 / YUR + UYAR + 0.1

func _var(a: Dictionary) -> float: return a.t0 + (SONY + 100.0) / YUR      # son yataya varis
func _process(d: float) -> void:
	super(d); isik.queue_redraw()
	var v := 0
	for a in l_p: if t >= _var(a): v += 1
	if v > dedi: dedi = v; ses.cal("onay", 0.6)

func seritler(z: float) -> Array:
	var l := []
	for a in l_p:
		var g := serit_g(z, _var(a), UYAR)
		if g <= 0.0: continue
		for j in 5: l.append([kutu.position + Vector2(a.x, SONY), kutu.position + Vector2(a.x, SONY) + YON[j] * 210.0, 8.0, g, a.n + j])
	return l

func carpanlar(z: float) -> Array:
	var l := []
	for a in l_p:
		if z < a.t0: continue
		var b: float = z - _var(a)
		if b < UYAR:      # piyon ya da bekleyen vezir
			var y: float = minf(-100.0 + (z - a.t0) * YUR, SONY)
			if y > -72.0: l.append([kutu.position + Vector2(a.x, y - 8), kutu.position + Vector2(a.x, y + 6), 7.0])
			continue
		var u: float = (b - UYAR) * V
		if u > 420.0: continue
		for y in YON: l.append([kutu.position + Vector2(a.x, SONY) + y * maxf(u - UZ * 0.8, 0.0), kutu.position + Vector2(a.x, SONY) + y * u, 7.0])
	return l

func _draw() -> void:
	for a in l_p:
		if t < a.t0: continue
		var b: float = t - _var(a); var m: Vector2 = kutu.position + Vector2(a.x, SONY)
		if b < 0.0:
			var y: float = -100.0 + (t - a.t0) * YUR
			var zip := absf(sin((t - a.t0) * 9.0)) * 3.0      # yuruyus: hafif ziplama
			tas(p_tex, kutu.position + Vector2(a.x, y + BOY * 0.5 - zip), -PI / 2, 0.0, BOY, 33.0, a.n, 0.62, 1.0, clampf((y + 100.0) / 20.0, 0, 1))
		elif b < UYAR:
			var bu := 1.0 + 0.45 * exp(-b * 9.0)            # patlayarak vezire donusur
			tas(v_tex, m + Vector2(Ciz.h(a.n, t * 40.0) * 2.0, BOY * 0.5), -PI / 2, 0.0, 50.0 * bu, 40.0 * bu, a.n, 0.7, 1.0)
		elif (b - UYAR) * V < 520.0:
			for j in 5:
				var u: float = (b - UYAR) * V
				for i in 2: tas(v_tex, m + YON[j] * (u - UZ - (1 - i) * 40.0), (YON[j] as Vector2).angle(), 0.0, UZ, 38.0, a.n + j * 3, 0.85, 1.0, 1.0 if i else 0.25)
	draw_set_transform(Vector2.ZERO)

func _isik_ciz() -> void:      # donusum ani: elle cizilmis halka
	for a in l_p:
		var b: float = t - _var(a)
		if b < 0.0 or b > 0.4: continue
		var q := PackedVector2Array(); var r := 8.0 + 60.0 * ease(b / 0.4, 0.35)
		for i in 18: q.append(kutu.position + Vector2(a.x, SONY) + Vector2.from_angle(i * TAU / 18) * (r + Ciz.h(i, Ciz.kt) * 3.0))
		Ciz.cizgi(isik, q, Color(1.0, 0.85, 0.35, 1.0 - b / 0.4), 2.0)
