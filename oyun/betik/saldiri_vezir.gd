extends "res://betik/saldiri.gd"
## 3. tur: 12 vezirlik halka 4 kez kapanir. Guvenli yer halkanin tam ortasidir; merkez her seferinde yer degistirir.
## Son kapanista halka acilmaz, sahi icinde tutarak gezdirir. Disarida donen buyuk vezirler koselere siginmayi engeller.
const ACIK := 150.0
const DAR := 23.0              # kapaliyken uclarin merkeze uzakligi
var BEK := 0.95; const KAPAN := 0.42; const TUT := 0.26; const AC := 0.50
var tex: Texture2D = load("res://gorsel/tas_q.png")
var halka := []                # t0, m0 (onceki merkez), m, tut, d (donus), n

func kur() -> void:
	siyir_guc = 2.6; BEK = 0.95 - 0.13 * mini(zorluk, 2)
	var n := 3 if kisalt else 4 + zorluk
	var z := 0.1; var m := Vector2.ZERO
	for i in n:
		var e := m
		# yeni merkez: uzak ama yetisilir
		for j in 20:
			m = Vector2(randf_range(-58, 58), randf_range(-27, 27))
			if m.distance_to(e) > 38.0 and m.distance_to(e) < 84.0: break
		if i == 0: m = Vector2.ZERO
		var tut := TUT if i < n - 1 else 3.3 + zorluk * 0.6
		halka.append({"t0": z, "m0": e, "m": m, "tut": tut, "d": 1.0 if i % 2 else -1.0, "n": i * 13})
		z += BEK + KAPAN + tut + AC
	son = z + 0.05

func _su_an(z: float) -> Array:      # [merkez, uc uzakligi, aci, n, aciklik 0..1]
	for h in halka:
		var b: float = z - h.t0
		var top: float = BEK + KAPAN + h.tut + AC
		if b < 0.0 or b >= top: continue
		var m: Vector2 = (h.m0 as Vector2).lerp(h.m, smoothstep(0.0, 0.45, b))
		var r := ACIK
		if b > BEK: r = lerpf(ACIK, DAR, pow(clampf((b - BEK) / KAPAN, 0, 1), 1.7))
		var k: float = b - BEK - KAPAN
		if h.tut > 1.0 and k > 0.0:      # gezdirme: yavas baslar
			var g: float = minf(k, h.tut)
			m += (Vector2(sin(g * 1.35) * 46.0 * h.d, sin(g * 2.1) * 17.0) * smoothstep(0.0, 0.8, g)).clamp(-Vector2(62, 30) - m, Vector2(62, 30) - m)
		if k > h.tut: r = lerpf(DAR, ACIK, smoothstep(0.0, 1.0, (k - h.tut) / AC))
		return [kutu.position + m, r, b * 0.55 * h.d + h.n, h.n, (r - DAR) / (ACIK - DAR)]
	return []

func guvenli(z: float) -> Array:
	for h in halka:
		var b: float = z - h.t0
		if b > 0.0 and b < BEK + KAPAN: return [kutu.position + h.m, 15.0, clampf(b / 0.15, 0, 1) * clampf((BEK + KAPAN - b) / 0.25, 0, 1)]
	return []
func carpanlar(z: float) -> Array:
	var l := []; var s := _su_an(z)
	if s.is_empty(): return l
	for i in 12:
		var v := Vector2.from_angle(s[2] + i * TAU / 12)
		l.append([s[0] + v * (s[1] + 12.0), s[0] + v * (s[1] + 50.0), 6.0])
		var w := Vector2.from_angle(-s[2] * 0.7 + (i + 0.5) * TAU / 12)
		l.append([s[0] + w * (s[1] * 1.12 + 66.0), s[0] + w * (s[1] * 1.12 + 120.0), 8.0])
	return l

func _draw() -> void:
	var s := _su_an(t)
	if s.is_empty(): return
	var gir := clampf(t / 0.6, 0, 1) * clampf((son - t) / 0.35, 0, 1)
	for i in 12:
		var w := -float(s[2]) * 0.7 + (i + 0.5) * TAU / 12
		tas(tex, s[0], w + PI, -(float(s[1]) * 1.12 + 136.0), 82.0, 58.0, int(s[3]) + i * 5 + 3, 0.55, 0.82, gir)
	for i in 12:
		var a: float = s[2] + i * TAU / 12
		tas(tex, s[0], a + PI, -(float(s[1]) + 58.0), 58.0, 40.0, int(s[3]) + i * 5, 0.60, 1.0, gir)
	draw_set_transform(Vector2.ZERO)
