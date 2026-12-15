extends "res://betik/saldiri.gd"
## En passant: piyon sahin YANINDAKI yataydan kosup gecer, yaninda durur, sonra capraz alir.
## Kosarken yakmaz gibi gorunur ama yakar; asil tehlike durduktan sonraki caprazdir.
var UYAR := 0.42; var BEK := 0.50; const KOS := 560.0; const CV := 430.0; const BOY := 42.0
var tex: Texture2D = load("res://gorsel/tas_p.png")
var l_p := []                  # t0, yan (1: sagdan), s (ust/alt yatay), x, y (NAN: nisan yok), yon (ZERO: secmedi), n
var yazi := Node2D.new()

func _ready() -> void:
	super()
	add_child(yazi); yazi.draw.connect(_yazi_ciz)

func kur() -> void:
	siyir_guc = 3.0; siyir_m = 16.0
	UYAR = 0.42 - 0.04 * mini(zorluk, 2); BEK = 0.50 - 0.05 * mini(zorluk, 2)
	var n := 5 if kisalt else 9 + zorluk
	var z := 0.15
	for i in n:
		var yan := 1.0 if i < 2 or randf() < 0.5 else -1.0
		var s := 1.0 if randf() < 0.5 else -1.0
		l_p.append({"t0": z, "yan": yan, "s": s, "x": NAN, "y": NAN, "yon": Vector2.ZERO, "n": i * 7})
		if zorluk > 0 and i >= 2 and i % 2 == 0:      # iki yandan birden
			l_p.append({"t0": z + 0.12, "yan": -yan, "s": -s, "x": NAN, "y": NAN, "yon": Vector2.ZERO, "n": i * 7 + 3})
		z += 1.22 - 0.12 * mini(zorluk, 2)
	son = z + 1.0

func _bas(a: Dictionary) -> float: return 250.0 * a.yan      # kosunun basladigi x
func _dur(a: Dictionary) -> float: return a.t0 + UYAR + absf(_bas(a) - a.x) / KOS
func _process(d: float) -> void:
	for a in l_p:
		if is_nan(a.x):
			if t >= a.t0:
				var p: Vector2 = sah.position - kutu.position
				a.x = clampf(p.x + a.yan * 27.0, -88.0, 88.0)
				a.y = p.y + a.s * 27.0
				if absf(a.y) > 50.0: a.s = -a.s; a.y = p.y + a.s * 27.0      # kutunun disina dusen yatay: obur yan
		elif a.yon == Vector2.ZERO and t >= _dur(a):
			var f: Vector2 = sah.position - kutu.position - Vector2(a.x, a.y)
			a.yon = Vector2(1.0 if f.x > 0.0 else -1.0, 1.0 if f.y > 0.0 else -1.0).normalized()
	super(d); yazi.queue_redraw()

func _yer(a: Dictionary, z: float) -> Vector2:      # piyonun ortasi (kutu merkezine gore)
	var b: float = z - _dur(a)
	if b < 0.0: return Vector2(_bas(a) - a.yan * maxf(0.0, z - a.t0 - UYAR) * KOS, a.y)
	if b < BEK or a.yon == Vector2.ZERO: return Vector2(a.x, a.y)
	return Vector2(a.x, a.y) + a.yon * (b - BEK) * CV

func seritler(z: float) -> Array:
	var l := []
	for a in l_p:
		if is_nan(a.x): continue
		var g := serit_g(z, a.t0, UYAR + 0.12)
		if g > 0.0: l.append([kutu.position + Vector2(a.yan * 150.0, a.y), kutu.position + Vector2(a.x, a.y), 9.0, g, a.n])
		if a.yon == Vector2.ZERO: continue
		g = serit_g(z, _dur(a), BEK)
		if g > 0.0: l.append([kutu.position + Vector2(a.x, a.y), kutu.position + Vector2(a.x, a.y) + a.yon * 170.0, 10.5, g, a.n + 2])
	return l

func carpanlar(z: float) -> Array:
	var l := []
	for a in l_p:
		if is_nan(a.x) or z < a.t0 + UYAR: continue
		var p := _yer(a, z)
		if absf(p.x) > 170.0 or absf(p.y) > 130.0: continue
		l.append([kutu.position + p + Vector2(0, -7), kutu.position + p + Vector2(0, 9), 7.0])
	return l

func _draw() -> void:
	for a in l_p:
		if is_nan(a.x) or t < a.t0 + UYAR: continue
		var p := _yer(a, t)
		if absf(p.x) > 330.0 or absf(p.y) > 260.0: continue
		var b: float = t - _dur(a)
		var bek := b > 0.0 and b < BEK
		var m: Vector2 = kutu.position + p + (Vector2(Ciz.h(a.n, t * 40.0), 0) * 2.6 if bek else Vector2.ZERO)
		var ez := 1.0 - 0.30 * clampf(1.0 - b * 9.0, 0, 1) if b > 0.0 else 1.0      # ani fren: ezilir
		if b > BEK or b < 0.0:      # hiz izi
			var y: Vector2 = a.yon if b > BEK else Vector2(-a.yan, 0.0)
			tas(tex, m + Vector2(0, BOY * 0.5) - y * 24.0, -PI / 2, 0.0, BOY, 32.0, a.n, 0.6, 1.0, 0.28)
		tas(tex, m + Vector2(0, BOY * 0.5), -PI / 2, 0.0, BOY * ez, 34.0 / ez, a.n, 0.85 if b > BEK else 0.5, 0.55 if bek and int(t * 14.0) % 2 else 1.0)
	draw_set_transform(Vector2.ZERO)

func _yazi_ciz() -> void:
	for a in l_p:
		if a.yon == Vector2.ZERO: continue
		var b: float = t - _dur(a)
		if b < 0.0 or b > BEK + 0.15: continue
		Ciz.yazi(yazi, kutu.position + Vector2(a.x - 26.0, a.y - 27.0), "en passant", 12.0, Color(1.0, 0.62, 0.34, clampf((BEK + 0.15 - b) * 6.0, 0, 1)), a.n, 1.2)
