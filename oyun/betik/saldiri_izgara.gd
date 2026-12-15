extends "res://betik/saldiri.gd"
## 6. tur: kale bataryasi. Kutu 5x3'luk bir tahta; satir ve sutunlar yanar, sonra kaleler hepsini biner. Her vurusta en az bir kare bos kalir.
var UYAR := 0.92; const V := 1250.0; const BOY := 96.0
const KX := 38.0; const KY := 38.0
var tex: Texture2D = load("res://gorsel/tas_r.png")
var vurus := []                # t0, sat [..], sut [..], n

func kur() -> void:
	siyir_guc = 6.0; UYAR = 0.92 - 0.06 * mini(zorluk, 2)
	var n := 4 if kisalt else 8 + zorluk * 2
	var z := 0.1; var g := Vector2i(2, 1)
	for i in n:
		var e := g
		for j in 30:      # guvenli kare: bir oncekine en cok 3 adim
			g = Vector2i(randi() % 5, randi() % 3)
			var u := absi(g.x - e.x) + absi(g.y - e.y)
			if u >= 1 and u <= 3: break
		var sat := []; var sut := []
		for y in 3: if y != g.y: sat.append(y)
		if i < 2: sat = [e.y] if e.y != g.y else sat.slice(0, 1)
		for x in 5: if x != g.x: sut.append(x)
		sut.shuffle(); sut = sut.slice(0, 1 if i < 2 else (2 if i < 5 - zorluk else 3))
		vurus.append({"t0": z, "sat": sat, "sut": sut, "n": i * 9})
		z += (1.22 if i < 5 else 1.10) - 0.08 * mini(zorluk, 2)
	son = z + 0.55

func _yollar(a: Dictionary) -> Array:      # [orta, yon, n]
	var l := []; var m: Vector2 = kutu.position
	for y in a.sat: l.append([m + Vector2(0, (y - 1) * KY), Vector2.LEFT, a.n + y])
	for x in a.sut: l.append([m + Vector2((x - 2) * KX, 0), Vector2.DOWN, a.n + 4 + x])
	return l
func seritler(z: float) -> Array:
	var l := []
	for a in vurus:
		var g := serit_g(z, a.t0, UYAR)
		if g <= 0.0: continue
		for y in _yollar(a):
			var u := 98.0 if y[1] == Vector2.LEFT else 62.0
			l.append([y[0] - y[1] * (u + 26.0), y[0] + y[1] * (u + 8.0), 14.0, g, y[2]])
	return l
func _bur(a: Dictionary, z: float, v: Vector2) -> float: return (-330.0 if v == Vector2.LEFT else -290.0) + (z - a.t0 - UYAR) * V
func carpanlar(z: float) -> Array:
	var l := []
	for a in vurus:
		if z < a.t0 + UYAR or z > a.t0 + UYAR + 0.7: continue
		for y in _yollar(a):
			var b := _bur(a, z, y[1])
			if b > -190.0 and b < 320.0: l.append([y[0] + y[1] * (b - BOY * 0.88), y[0] + y[1] * (b - BOY * 0.08), 11.5])
	return l
func _draw() -> void:
	for a in vurus:
		if t < a.t0 + UYAR or t > a.t0 + UYAR + 0.8: continue
		for y in _yollar(a):
			var b := _bur(a, t, y[1])
			for i in 2: tas(tex, y[0] + y[1] * (b - BOY - (1 - i) * 60.0), (y[1] as Vector2).angle(), 0.0, BOY, 42.0, y[2], 0.85, 1.0, 1.0 if i else 0.25)
	draw_set_transform(Vector2.ZERO)
