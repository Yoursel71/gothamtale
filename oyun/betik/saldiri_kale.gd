extends "res://betik/saldiri.gd"
## 1. tur: once tek kale(ler) sagdan sola hizla gecer, sonra kale cicekleri acilip kapanarak akar.
## Parlak ic kaleler yakar. Buyuk yari saydam dis kaleler yakmaz, TP verir.
var tex: Texture2D = load("res://gorsel/tas_r.png")      # orijinal chess.com kalesi
var cicek := []

func kur() -> void:
	var n := 1 + mini(zorluk, 2)
	for i in n: tekler.append({"t0": 0.15 + i * 0.95, "y": NAN, "n": i * 5})
	var bas := 0.15 + n * 0.95 + 0.25
	var ad := 9 + mini(zorluk, 3)
	if kisalt: ad = int(ceil(ad * 0.55))
	var ar := 0.80 - 0.05 * mini(zorluk, 2)      # cicekler siklasir
	for i in ad:
		# ilk uc cicek duz gelir, sonrakiler yukari asagi kayar
		var y := 0.0 if i < 3 else sin(i * 1.9) * (17.0 + 4.0 * zorluk)
		cicek.append({"t0": bas + i * ar, "y": y, "f": i * PI, "n": i, "d": (1.0 if i % 2 == 0 else -1.0) * 0.55, "a0": i * 0.37})
	if zorluk > 0:      # ciceklerin arasindan nisanli tek kaleler
		for i in (1 if kisalt else 2): tekler.append({"t0": bas + 2.0 + i * 5.2, "y": NAN, "n": i * 5 + 3})
	son = bas + (ad - 1) * ar + 5.1

func carpanlar(z: float) -> Array:
	var l := []
	for s in tekler:
		var x := _tek_x(s, z)
		if not is_nan(s.y) and x < 640 and x > -80: l.append([Vector2(x - 42, kutu.position.y + s.y), Vector2(x + 52, kutu.position.y + s.y), 13.0])
	for c in cicek:
		var m := _cicek_m(c, z)
		if m.x > 520 or m.x < 100: continue
		var o := _acik(c, z)
		var r0 := lerpf(2, 9, o); var uz := lerpf(17, 47, o)
		for i in 8:
			var v := Vector2.from_angle(_cicek_a(c, z) + i * TAU / 8)
			l.append([m + v * (r0 + uz * 0.10), m + v * (r0 + uz * 0.74), 4.6])     # yalniz tasin ortasi
	return l

func _ek_siyir() -> void:      # soluk dis kalelere yakin durmak TP verir
	for c in cicek:
		var m := _cicek_m(c, t)
		if m.x > 620 or m.x < 100: continue
		var o := _acik(c, t)
		for i in 8:
			var w := Vector2.from_angle(_cicek_a(c, t) + (i + 0.5) * TAU / 8)
			if uzak(sah.position, m + w * lerpf(14, 44, o), m + w * lerpf(36, 104, o)) < 10.0: siyir = maxf(siyir, 0.5)

func _tek_x(s: Dictionary, z: float) -> float: return 660.0 - maxf(0.0, z - s.t0 - 0.42) * 1500.0
func _cicek_m(c: Dictionary, z: float) -> Vector2: return Vector2(610.0 - maxf(0.0, z - c.t0) * 104.0, kutu.position.y + c.y)
func _cicek_a(c: Dictionary, z: float) -> float: return c.a0 + (z - c.t0) * c.d
func _acik(c: Dictionary, z: float) -> float:
	var s := 0.5 - 0.5 * cos((z - c.t0) * TAU / 1.25 + c.f)
	return s * s * (3.0 - 2.0 * s)

func _draw() -> void:
	for s in tekler:
		if is_nan(s.y): continue
		var x := _tek_x(s, t)
		if x < 660 and x > -140: tas(tex, Vector2(x + 62, kutu.position.y + s.y), PI, 0.0, 112.0, 46.0, s.n, 0.85)
	for c in cicek:
		var m := _cicek_m(c, t)
		if m.x > 605 or m.x < -130: continue
		var o := _acik(c, t)
		var gir := clampf((600.0 - m.x) / 60.0, 0, 1)
		for i in 8:
			tas(tex, m, _cicek_a(c, t) + (i + 0.5) * TAU / 8, lerpf(10, 40, o), lerpf(34, 62, o), lerpf(30, 38, o), c.n * 7 + i * 5 + 9, lerpf(0.45, 1.0, o), 0.80, 0.36 * gir)
		for i in 8:
			tas(tex, m, _cicek_a(c, t) + i * TAU / 8, lerpf(1, 6, o), lerpf(20, 45, o), lerpf(17, 23, o), c.n * 5 + i * 3, lerpf(0.35, 1.0, o), 1.0, gir)
	draw_set_transform(Vector2.ZERO)
