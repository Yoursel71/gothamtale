extends "res://betik/saldiri.gd"
## 4. tur: filler capraz keser. Once gri seritler yanar, sonra filler o yoldan ucar. Son dalgalar iki yonlu kafes.
var UYAR := 0.80; const V := 900.0; const BOY := 92.0
const D1 := Vector2(-0.7071, 0.7071); const D2 := Vector2(-0.7071, -0.7071)      # sag ustten / sag alttan
var tex: Texture2D = load("res://gorsel/tas_b.png")
var dalga := []                # t0, yon, hiza (sahin uzerinden gecen), kay, n, l (carpanlar yol ofsetleri)

func kur() -> void:
	siyir_guc = 5.0; UYAR = 0.80 - 0.09 * mini(zorluk, 2)
	var n := 5 if kisalt else 9 + zorluk * 2
	var z := 0.1
	if zorluk >= 2: _rasgele(n, z); return
	for i in n:
		var cift := i >= 4 - zorluk and i % 2 == 0
		var tas_n := 3 if i < 2 else 5
		dalga.append({"t0": z, "y": D1 if i % 2 == 0 else D2, "o": NAN, "n": i * 11, "k": tas_n, "a": (62.0 if cift else 54.0) - 4.0 * mini(zorluk, 2), "g": 0.05})
		if cift: dalga.append({"t0": z, "y": D2, "o": NAN, "n": i * 11 + 6, "k": tas_n, "a": 62.0 - 4.0 * mini(zorluk, 2), "g": 0.05})
		z += (1.12 if not cift else 1.35) - 0.20 * mini(zorluk, 2)
	son = z + 0.75

## Ezberlenemeyen hal: yon, aralik, kayma ve tempo her dalgada rastgele. Bazen hemen ardindan tek nisanli fil gelir.
func _rasgele(n: int, z: float) -> void:
	for i in n:
		var cift := i >= 2 and randf() < 0.5
		var ar := randf_range(48.0, 58.0) if not cift else randf_range(54.0, 62.0)
		var y := D1 if randf() < 0.5 else D2
		for k in (2 if cift else 1):
			# kay: seritler bazen sahin tam ustunden, bazen yanindan gecer; yerinde durmak da kacmak da garanti degil
			dalga.append({"t0": z, "y": y if k == 0 else (D2 if y == D1 else D1), "o": NAN, "kay": [0.0, 0.0, 0.5, -0.3, 0.3][randi() % 5] * ar, "n": i * 11 + k * 6, "k": 5, "a": ar, "g": randf_range(0.0, 0.08)})
		if i >= 1 and not cift and randf() < 0.55:
			dalga.append({"t0": z + 0.46, "y": D1 if randf() < 0.5 else D2, "o": NAN, "n": i * 11 + 9, "k": 1, "a": ar, "g": 0.0})
			z += 0.22
		z += (1.16 if cift else 0.92) * randf_range(0.82, 1.15)
	son = z + 0.75

func _process(d: float) -> void:
	for a in dalga:
		if is_nan(a.o) and t >= a.t0: a.o = (sah.position - kutu.position).dot((a.y as Vector2).orthogonal()) + float(a.get("kay", 0.0))
	super(d)

func _yollar(a: Dictionary) -> Array:      # her filin gectigi dogru: [orta nokta]
	var l := []; var dik: Vector2 = (a.y as Vector2).orthogonal()
	for j in int(a.k): l.append(kutu.position + dik * (float(a.o) + (j - int(a.k) / 2) * float(a.a)))
	return l

func seritler(z: float) -> Array:
	var l := []
	for a in dalga:
		if is_nan(a.o): continue
		var g := serit_g(z, a.t0, UYAR)
		if g <= 0.0: continue
		var j := 0
		for m in _yollar(a):
			l.append([m - a.y * 135.0, m + a.y * 135.0, 11.0, g, a.n + j]); j += 1
	return l

func _yol(a: Dictionary, z: float, j: int) -> float: return -330.0 + (z - a.t0 - UYAR - j * float(a.g)) * V      # burnun konumu
func carpanlar(z: float) -> Array:
	var l := []
	for a in dalga:
		if is_nan(a.o) or z < a.t0 + UYAR or z > a.t0 + UYAR + 1.1: continue
		var j := 0
		for m in _yollar(a):
			var b := _yol(a, z, j); j += 1
			if b > -200.0 and b < 330.0: l.append([m + a.y * (b - BOY * 0.86), m + a.y * (b - BOY * 0.12), 9.5])
	return l

func _draw() -> void:
	for a in dalga:
		if is_nan(a.o) or t < a.t0 + UYAR or t > a.t0 + UYAR + 1.3: continue
		var j := 0
		for m in _yollar(a):
			var b := _yol(a, t, j); j += 1
			for i in 2:      # bir soluk iz + fil
				tas(tex, m + a.y * (b - BOY - (1 - i) * 46.0), (a.y as Vector2).angle(), 0.0, BOY, 42.0, int(a.n) + j * 5, 0.85, 1.0, 1.0 if i else 0.28)
	draw_set_transform(Vector2.ZERO)
