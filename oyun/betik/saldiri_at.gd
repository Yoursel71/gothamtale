extends "res://betik/saldiri.gd"
## 2. tur: tek atlar, sonra giderek sikilasan at surusu, sonda uc dev at.
## Surunun icinde hep bir tunel vardir; yavasca yer degistirir. Sah onu izlerse hasar almaz.
const V := 430.0               # surunun hizi
const ARA := 0.235             # iki sutun arasi
const VD := 470.0              # dev atin hizi
const BOY := 92.0
const BOY_D := 178.0
var tex: Texture2D = load("res://gorsel/tas_n.png")
var atlar := []                # t0, y (kutu merkezine gore), n, e (egim), o (olcek), nis (sahi hedefler)

func kur() -> void:
	siyir_guc = 1.6; siyir_m = 19.0
	# 1) isinma: tek atlar, her ikincisi nisanli
	var z := 0.1
	for i in (4 if kisalt else 6):
		atlar.append({"t0": z, "y": NAN if i % 2 == 0 else [-34.0, 30.0, 4.0][i / 2 % 3], "n": i * 5, "e": 0.0, "o": 1.0})
		atlar.append({"t0": z + 0.2, "y": [-95.0, 98.0][i % 2] + randf_range(-12, 12), "n": i * 5 + 2, "e": randf_range(-0.4, 0.4), "o": 1.0})
		z += 0.46
	# 2) suru
	z += 0.55
	var say := 12 if kisalt else 24 + zorluk * 3
	var g := 8.0; var h := -26.0; var bek := 2
	var yari := 30.0 - 3.0 * mini(zorluk, 2); var kay := 11.0 + 2.0 * mini(zorluk, 2)      # tunel daralir ve hizlanir
	for k in say:
		if absf(h - g) > 1.0: g = move_toward(g, h, kay)
		else:
			bek -= 1
			if bek <= 0:
				bek = 1; var e := h
				while absf(h - e) < 42.0: h = randf_range(-40, 40)
		var sik := clampf(0.40 + k * 0.07, 0.0, 1.0)
		for j in range(-6, 7):
			var y := j * 24.0 + (12.0 if k % 2 else 0.0) + randf_range(-3, 3)
			var disari := absf(y) > 78.0          # kutunun disindakiler yalniz gorsel
			if absf(y - g) < yari or randf() > sik * (0.75 if disari else 1.0): continue
			atlar.append({"t0": z + k * ARA + randf_range(-0.04, 0.04), "y": y, "n": k * 7 + j + 6, "e": randf_range(-0.28, 0.28) if disari else randf_range(-0.07, 0.07), "o": randf_range(0.92, 1.12)})
	z += say * ARA + 0.95
	# 3) uc dev at: serit yolu gosterir
	for i in (2 if kisalt else 3):
		tekler.append({"t0": z, "y": NAN, "n": i * 7 + 3, "b": 24.0, "sure": 0.95, "sinir": 34.0}); z += 1.45
	son = z + 0.75

func _process(d: float) -> void:
	for a in atlar:
		if is_nan(a.y) and t >= a.t0: a.y = clampf(sah.position.y - kutu.position.y, -50, 50)
	super(d)

func _x(a: Dictionary, z: float) -> float: return 600.0 - (z - a.t0) * V           # burun
func _dx(s: Dictionary, z: float) -> float: return 600.0 - (z - s.t0 - 0.50) * VD
func _dy(s: Dictionary, z: float) -> float: return s.y + sin((z - s.t0) * 5.0) * 5.0

func carpanlar(z: float) -> Array:
	var l := []
	var ky: float = kutu.position.y
	for a in atlar:
		if is_nan(a.y) or absf(a.y) > 82.0: continue
		var x := _x(a, z)
		if x > 470.0 or x < 70.0: continue
		var v: Vector2 = Vector2.from_angle(a.e) * BOY * a.o; var m := Vector2(x, ky + a.y)
		l.append([m + v * 0.18, m + v * 0.88, 8.5])
	for s in tekler:
		if is_nan(s.y): continue
		var x := _dx(s, z)
		if x > 560.0 or x < -60.0: continue
		var y := ky + _dy(s, z)
		l.append([Vector2(x + 30, y), Vector2(x + BOY_D - 16, y), 18.0])
	return l

func _draw() -> void:
	var ky: float = kutu.position.y
	for a in atlar:
		if is_nan(a.y): continue
		var x := _x(a, t)
		if x > 620.0 or x < -130.0: continue
		var v: Vector2 = Vector2.from_angle(a.e) * BOY * a.o
		tas(tex, Vector2(x, ky + a.y) + v, v.angle() + PI, 0.0, v.length(), 40.0 * a.o, a.n, 0.92)
	for s in tekler:
		if is_nan(s.y): continue
		var x := _dx(s, t)
		if x < 640.0 and x > -260.0: tas(tex, Vector2(x + BOY_D, ky + _dy(s, t)), PI, 0.0, BOY_D, 84.0, s.n, 0.80)
	draw_set_transform(Vector2.ZERO)
