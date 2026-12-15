extends "res://betik/saldiri.gd"
## Stockfish: HIC DURMAZ. Katmanlar ust uste biner:
##   ok     : numarali "en iyi hamle" oklari; sira hic kesilmez, biri vururken yenileri cizilir
##            4. turdan sonra bazilari yolun yarisinda "daha iyi hamle" bulur: isaret degisir, yeniden sahi hedefler (!)
##   hayalet: gidecegin yeri tahmin eder, oraya vezir indirir. Yon degistiren kurtulur
##   cubuk  : degerlendirme cubugu kutudan gecer. Koyu kismi yakar, beyaz kismi guvenli; beyaz kismin boyu oyuncunun cani kadar
##   zug    : ZUGZWANG. Duran vurulur, kipirdayan kurtulur
## Her yeni ok ve hayaletten once _yol_var() kacis yolu kalip kalmadigina bakar: zor ama her zaman cikisi olan bir saldiri.
const CAM := Color(0.36, 0.92, 0.74)
const V := 1300.0; const BOY := 88.0
const YON := [Vector2(-1, 0), Vector2(0, 1), Vector2(-0.7071, 0.7071), Vector2(-0.7071, -0.7071), Vector2(0, -1), Vector2(1, 0)]
const TAS := {0: "r", 1: "r", 2: "b", 3: "b", 4: "q", 5: "q"}
const SAH_V := 134.0           # sah.gd: yurume hizi
const CUB_V := 118.0; const CUB_X := 128.0; const CUB_E := 8.0
const ZUG_UYAR := 1.05; const ZUG_SUR := 0.62
## tek basina boss: [sure, ok araligi, ok uyarisi, hayalet (ilk, aralik), cubuk (ilk, aralik), zug anlari]
const BOSS := [
	[24.0, 0.38, 0.92, [], [4.5, 3.0], []],
	[27.0, 0.38, 0.90, [2.0, 1.6], [9.0, 3.2], []],
	[30.0, 0.38, 0.88, [11.0, 1.6], [2.5, 3.0], [6.0, 13.0, 20.5]],
	[34.0, 0.40, 0.86, [1.0, 1.05], [5.0, 2.8], [10.0, 21.0]],
	[37.0, 0.36, 0.88, [2.5, 1.4], [6.0, 2.9], [5.0, 14.5, 25.0]],
	[46.0, 0.37, 0.88, [3.5, 1.45], [5.0, 3.0], [9.0, 18.0, 27.0, 36.0]]]
var ok := []                   # t0, tv (vurus ani), m, y, no, tip, yen (yeniden hedefleyecek mi), degis
var hay := []                  # t0, tv, m, yol (cizgi icin sahin yeri), n
var cub := []                  # t0, yon (+1 saga), ters (beyaz ustte), s (sinirin salinimi)
var zug := []                  # baslangic anlari
var tex := {}
var ust := Node2D.new()
var tek := false               # VS Stockfish
var oran := 1.0                # oyuncunun cani 0..1
var donuk := -1.0              # son turun sonu: her sey havada donar
var UYAR := 0.85; var ADIM := 0.42
var ok_z := 0.15; var ok_no := 0; var hay_z := INF; var hay_ar := 2.0; var hay_n := 0
var dur_say := 0.0; var eski := Vector2.ZERO; var hizi := Vector2.ZERO

func _ready() -> void:
	super()
	add_child(ust); ust.draw.connect(_ust_ciz)

func kur() -> void:
	for p in "rbq": tex[p] = load("res://gorsel/tas_%s.png" % p)
	siyir_guc = 2.6; eski = sah.yer
	if tek:
		var b: Array = BOSS[clampi(zorluk, 0, 5)]
		son = b[0] * (0.6 if kisalt else 1.0); ADIM = b[1]; UYAR = b[2]
		if b[3].size(): hay_z = b[3][0]; hay_ar = b[3][1]
		if b[4].size():
			var z: float = b[4][0]
			while z < son - 4.6: _cubuk_ekle(z); z += b[4][1]
		for z in b[5]: if z < son - 2.5: zug.append(z)
	else:      # Levy'nin yaninda: kisa ama araliksiz
		UYAR = 1.0 - 0.05 * mini(zorluk, 3); ADIM = 0.54 - 0.04 * mini(zorluk, 3)
		son = (9.5 if kisalt else 16.0) + zorluk * 0.8
		if zorluk > 0: hay_z = 3.0; hay_ar = 2.9 - 0.3 * zorluk
		if zorluk > 1: _cubuk_ekle(4.2)

func _cubuk_ekle(z: float) -> void:
	var n := cub.size()
	cub.append({"t0": z, "yon": 1.0 if n % 4 in [1, 2] else -1.0, "ters": n % 2 == 1, "s": n * 2.1})

# ---------------------------------------------------------------- akis
func _process(d: float) -> void:
	if donuk >= 0.0:      # "0.00": taslar havada asili kalir
		donuk += d; ust.queue_redraw(); siyir = 0.0; vurdu = false
		if donuk > 1.9: set_process(false); bitti.emit()
		return
	# sahin hizi: hayalet buna bakar, zugzwang durani bununla bulur
	var v: Vector2 = (sah.yer - eski) / maxf(d, 0.001); eski = sah.yer
	hizi = hizi.lerp(v, 1.0 - exp(-d * 16.0))
	dur_say = 0.0 if v.length() > 20.0 else dur_say + d
	if tek and zorluk >= 5 and t > 31.0: ADIM = lerpf(0.37, 0.28, clampf((t - 30.0) / 14.0, 0, 1))      # son tur gittikce hizlanir
	if t >= ok_z and t < son - UYAR * 0.4: _ok_yeni()
	for a in ok.filter(func(x): return x.yen and t > x.t0 + UYAR * 0.36): _ok_degis(a)
	if t >= hay_z and t < son - 1.3: _hay_yeni()
	ok = ok.filter(func(a): return t < a.tv + 0.65); hay = hay.filter(func(a): return t < a.tv + 0.5)
	if tek and zorluk >= 5 and not kisalt and t + d * hiz > son:
		donuk = 0.0; if ses: ses.cal("sah_catla")
		return
	super(d)
	for z in zug:
		if t > z + ZUG_UYAR and t < z + ZUG_UYAR + ZUG_SUR and dur_say > 0.13: vurdu = true
	ust.queue_redraw()

func _ok_yeni() -> void:
	ok_z = t + ADIM
	var p: Vector2 = sah.yer; var en := {}
	for i in 5:      # once en acimasiz hamle; cikis birakmiyorsa bir sonrakine bakar
		var y := randi() % 6; var m := p
		match ok_no % 3:
			1: m = _sinir(p + hizi * UYAR / hiz * 0.75)
			2: m = p + (-p.normalized() if p.length() > 24.0 else Vector2.from_angle(randf() * TAU)) * 34.0
		if i > 1: m = Vector2(randf_range(-80, 80), randf_range(-44, 44))
		var a := {"t0": t, "tv": t + UYAR, "m": m, "y": YON[y], "no": ok_no % 9 + 1, "tip": TAS[y], "yen": tek and zorluk >= 3 and ok_no % 5 == 3, "degis": false}
		if _yol_var(a, {}): en = a; break
	if en.is_empty(): ok_z = t + 0.12; return
	ok.append(en); ok_no += 1

## Daha iyi hamle: ok vurmadan once yon degistirir. Kacis birakmiyorsa vazgecer.
func _ok_degis(a: Dictionary) -> void:
	a.yen = false
	var y := randi() % 6; var b := a.duplicate(); b.m = sah.yer; b.y = YON[y]; b.tip = TAS[y]; b.t0 = t; b.degis = true
	ok.erase(a)
	if _yol_var(b, {}):
		ok.append(b)
		if ses: ses.cal("siyir", 1.5)
	else: ok.append(a)

func _hay_yeni() -> void:
	hay_z = t + hay_ar
	var p: Vector2 = sah.yer
	for i in 3:
		var m := _sinir(p + hizi.limit_length(SAH_V) * [0.62, 0.40, 0.2][i])
		var a := {"t0": t, "tv": t + 0.72 * hiz, "m": m, "yol": p, "n": hay_n}
		if _yol_var({}, a): hay.append(a); hay_n += 1; return

func _sinir(p: Vector2) -> Vector2: return p.clamp(Vector2(-88, -50), Vector2(88, 50))

## Yeni tehlike eklenirse sahin yuruyerek kurtulabilecegi bir yol kaliyor mu: kaba izgarada adim adim yayilma.
const AD := 0.14
const KOMSU := [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
func _yol_var(yo: Dictionary, yh: Dictionary) -> bool:
	var oo := ok.duplicate(); if not yo.is_empty(): oo.append(yo)
	var hh := hay.duplicate(); if not yh.is_empty(): hh.append(yh)
	var g := SAH_V * AD * 0.94; var nx := 10; var ny := 6
	var ox := -g * (nx - 1) / 2.0; var oy := -50.0; var gy := 100.0 / (ny - 1)
	var acik := {Vector2i(clampi(roundi((sah.yer.x - ox) / g), 0, nx - 1), clampi(roundi((sah.yer.y - oy) / gy), 0, ny - 1)): true}
	for j in range(1, 11):
		var z := t + j * AD * hiz
		var teh := []      # o anda kapali olan yollar
		for a in oo: if z > a.tv + 0.02 and z < a.tv + 0.34: teh.append([a.m - a.y * 240.0, a.m + a.y * 240.0, 14.0])
		for a in hh: if z > a.tv - 0.03 and z < a.tv + 0.28: teh.append([a.m, a.m, 24.0])
		for c in cub:
			var k := _cubuk(c, z)
			if not k.is_empty(): teh.append([k[0], k[1], CUB_E + 7.0])
		var yeni := {}
		for h: Vector2i in acik:
			for y: Vector2i in KOMSU:
				var q := h + y
				if q.x < 0 or q.y < 0 or q.x >= nx or q.y >= ny or yeni.has(q): continue
				var p := Vector2(ox + q.x * g, oy + q.y * gy); var iyi := true
				for s in teh:
					if uzak(p, s[0], s[1]) < s[2]: iyi = false; break
				if iyi: yeni[q] = true
		if yeni.is_empty(): return false
		acik = yeni
	return true

# ---------------------------------------------------------------- hasar
## Cubugun koyu kismi, kutuya gore: [ust, alt, x, sinir]
func _cubuk(c: Dictionary, z: float) -> Array:
	var b: float = z - c.t0 - 0.75
	if b < 0.0: return []
	var x: float = (-CUB_X + b * CUB_V / hiz) * c.yon
	if absf(x) > CUB_X: return []
	var bey := lerpf(37.0, 60.0, clampf(oran, 0, 1))      # beyaz: oyuncunun payi
	var s := lerpf(61.0 - bey, 61.0 - bey - 24.0, 0.5 + 0.5 * sin(b * 1.5 + c.s))
	return [Vector2(x, -s + CUB_E), Vector2(x, 84), x, -s] if c.ters else [Vector2(x, -84), Vector2(x, s - CUB_E), x, s]

func seritler(z: float) -> Array:
	var l := []
	for a in ok:
		var g := clampf((z - a.t0) / 0.10, 0, 1) * clampf(1.0 - (z - a.tv) * 6.0, 0, 1)
		if g > 0.0: l.append([kutu.position + a.m - a.y * 160.0, kutu.position + a.m + a.y * 160.0, 9.0, g * (1.0 if a.tv - z < ADIM else 0.38), a.no * 7.0])
	for a in hay:
		if z < a.tv: l.append([kutu.position + a.m - Vector2(0.1, 0), kutu.position + a.m + Vector2(0.1, 0), 16.0, 0.0, 3.0])      # cizilmez; yalniz yardim ve test icin
	return l
func _bur(a: Dictionary, z: float) -> float: return -240.0 + (z - a.tv) * V
func carpanlar(z: float) -> Array:
	var l := []
	for a in ok:
		if z < a.tv or z > a.tv + 0.5: continue
		var b := _bur(a, z)
		if b < 330.0: l.append([kutu.position + a.m + a.y * (b - BOY * 0.86), kutu.position + a.m + a.y * (b - BOY * 0.10), 8.5])
	for a in hay:
		if z > a.tv and z < a.tv + 0.20: l.append([kutu.position + a.m - Vector2(0, 5), kutu.position + a.m + Vector2(0, 5), 14.0])
	for c in cub:
		var k := _cubuk(c, z)
		if not k.is_empty(): l.append([kutu.position + k[0], kutu.position + k[1], CUB_E - 1.5])
	return l
## Test botu icin: su an ya da az sonra hareket etmek gerekiyor mu
func kipirda(z: float) -> bool: return zug.any(func(a): return z > a + ZUG_UYAR - 0.25 and z < a + ZUG_UYAR + ZUG_SUR)

# ---------------------------------------------------------------- cizim
func _draw() -> void:
	for a in ok:
		if t < a.tv or t > a.tv + 0.6: continue
		var b := _bur(a, t)
		for i in 3: tas(tex[a.tip], kutu.position + a.m + a.y * (b - BOY - (2 - i) * 44.0), (a.y as Vector2).angle(), 0.0, BOY, 42.0, int(a.no) * 7 + int(a.tv * 10.0), 0.85, 1.0, [0.12, 0.28, 1.0][i])
	for a in hay:      # yukaridan inen vezir
		var b: float = t - a.tv
		if b < -0.12 or b > 0.45: continue
		var y := minf(b / 0.12, 0.0) * 260.0; var ez := 1.0 - 0.30 * (smoothstep(0.0, 0.05, b) - smoothstep(0.05, 0.2, b))
		for i in 2: tas(tex.q, kutu.position + a.m + Vector2(0, 17.0 + y * (1.0 + 0.35 * (1 - i))), -PI / 2, 0.0, 44.0 * ez, 38.0 / ez, a.n * 5 + 2, 0.85, 1.0, (1.0 if i else 0.25) * (1.0 - smoothstep(0.24, 0.45, b)))
	draw_set_transform(Vector2.ZERO)

## Titreyen dolu parca (3 ya da 4 kose).
func _dort(p: Array, n: float, g: float, r: Color) -> void:
	var q := PackedVector2Array(p)
	for i in q.size(): q[i] += Vector2(Ciz.h(i + n, Ciz.k), Ciz.h(i + n + 40.0, Ciz.k)) * g
	ust.draw_primitive(q, PackedColorArray([r]), PackedVector2Array())

func _ust_ciz() -> void:
	var K: Vector2 = kutu.position
	for a in zug:
		var b: float = t - a
		if b < 0.0 or b > ZUG_UYAR + ZUG_SUR + 0.2: continue
		var v: bool = b > ZUG_UYAR and b < ZUG_UYAR + ZUG_SUR
		var g := clampf(b / 0.15, 0, 1) * clampf((ZUG_UYAR + ZUG_SUR + 0.2 - b) / 0.2, 0, 1)
		var q := Ciz.dalga(PackedVector2Array([K + Vector2(-94, -57), K + Vector2(94, -57), K + Vector2(94, 57), K + Vector2(-94, 57)]), 12.0, 2.4, 16.0)
		ust.draw_colored_polygon(q, Color(0.95, 0.10, 0.07, 0.26 * g) if v else Color(CAM, 0.10 * g * (0.6 + 0.4 * sin(t * 18.0))))
		var boy := 25.0 + (4.0 if v else 0.0); var ya := "ZUGZWANG"
		Ciz.yazi(ust, K + Vector2(-Ciz.en(ya, boy) / 2, -68), ya, boy, Color(1.0, 0.25, 0.18, g) if v else Color(CAM, g), 3.0, 2.4)
		Ciz.yazi(ust, K + Vector2(-Ciz.en("do not stand still", 13) / 2, 76), "do not stand still", 13, Color(0.85, 0.95, 0.9, 0.8 * g), 8.0, 1.2)
	for c in cub: _cubuk_ciz(c, K)
	for a in hay: _hay_ciz(a, K)
	for a in ok: _ok_ciz(a, K)
	if donuk >= 0.0: Ciz.yazi(ust, K + Vector2(-Ciz.en("0.00", 40) / 2, -70), "0.00", 40, Color(0.9, 1.0, 0.96, clampf((donuk - 0.35) * 4.0, 0, 1)), 2.0, 1.6)

func _cubuk_ciz(c: Dictionary, K: Vector2) -> void:
	var b: float = t - c.t0
	if b < 0.0: return
	var k := _cubuk(c, t)
	if k.is_empty():      # uyari: girecegi kenarda soluk hali yanip soner, beyaz kismi yerini belli eder
		if b > 0.8: return
		k = _cubuk(c, c.t0 + 0.76)
		if k.is_empty(): return
		k[2] = -106.0 * c.yon
	var g := clampf(b / 0.2, 0, 1) * (0.42 + 0.18 * sin(t * 22.0) if b < 0.75 else 1.0)
	var x: float = k[2]; var s: float = k[3]
	var koyu := Color(0.02, 0.11, 0.09, g); var ak := Color(0.86, 0.92, 0.84, g)
	var u := Vector2(x, -78) + K; var o := Vector2(x, s) + K; var a := Vector2(x, 78) + K; var w := Vector2(CUB_E, 0); var n: float = c.s * 10.0
	_dort([u - w, u + w, o + w, o - w], n, 1.6, ak if c.ters else koyu); _dort([o - w, o + w, a + w, a - w], n + 4.0, 1.6, koyu if c.ters else ak)
	Ciz.cizgi(ust, Ciz.dalga(PackedVector2Array([u - w, u + w, a + w, a - w]), n, 1.2, 14.0), Color(CAM, 0.9 * g), 1.6)
	# koyu kisimda dikenler: burasi yakar
	var by := s + 10.0 if c.ters else -72.0; var bt := 74.0 if c.ters else s - 8.0
	while by < bt:
		for yan in [-1.0, 1.0]:
			var m := K + Vector2(x + yan * CUB_E, by); var uz := 4.5 + absf(Ciz.h(by + n, Ciz.kt)) * 4.5
			_dort([m - Vector2(0, 3), m + Vector2(yan * uz, 0), m + Vector2(0, 3)], by + yan, 0.8, Color(CAM, 0.8 * g))
		by += 11.0

func _hay_ciz(a: Dictionary, K: Vector2) -> void:
	var b := clampf((t - a.t0) / (a.tv - a.t0), 0, 1)
	if t > a.tv + 0.05: return
	var m: Vector2 = K + a.m; var g := clampf(b * 6.0, 0, 1)
	# tahmin cizgisi: sahin oldugu yerden gidecegi yere
	var f: Vector2 = a.m - a.yol
	for i in int(f.length() / 7.0): ust.draw_circle(K + a.yol + f.normalized() * (i * 7.0), 1.4, Color(CAM, 0.55 * g))
	ust.draw_set_transform(m, Ciz.h(a.n, Ciz.kt) * 0.18, Vector2(1.0 + Ciz.h(a.n + 1.0, Ciz.kt) * 0.18, 1.0 + Ciz.h(a.n + 2.0, Ciz.kt) * 0.18))
	ust.draw_texture_rect(sah.tex, Rect2(-10, -10.5, 20, 20), false, Color(CAM, 0.75 * g))
	ust.draw_set_transform(Vector2.ZERO)
	var h := PackedVector2Array(); var r := lerpf(46.0, 17.0, ease(b, 0.6))
	for i in 18: h.append(m + Vector2.from_angle(i * TAU / 18) * (r + Ciz.h(i + a.n * 3.0, Ciz.k) * 1.6))
	Ciz.cizgi(ust, h, Color(1.0, 0.22, 0.16, 0.9 * g) if b > 0.6 else Color(CAM, 0.8 * g), 1.8)

func _ok_ciz(a: Dictionary, K: Vector2) -> void:      # chess.com'un "en iyi hamle" oku: elle cizilmis gibi titrer
	if t > a.tv + 0.05: return
	var g := clampf((t - a.t0) / 0.12, 0, 1); var yakin: bool = a.tv - t < ADIM
	var r := Color(CAM, g * (0.80 if yakin else 0.30))
	if a.degis: r = Color(0.98, 0.80, 0.30, g * 0.85)      # hardal: sonradan bulunan hamle
	var y: Vector2 = a.y; var dik := y.orthogonal(); var m: Vector2 = K + a.m
	var kuy := m - y * 62.0; var uc := m + y * lerpf(-50.0, 46.0, ease(g, 0.4)); var n: float = a.no * 9.0
	_dort([kuy + dik * 3.0, uc + dik * 3.0, uc - dik * 3.0, kuy - dik * 3.0], n, 2.4, r); _dort([uc + dik * 9.0, uc + y * 16.0, uc - dik * 9.0], n + 5.0, 2.4, r)
	ust.draw_circle(kuy, 7.5, Color(0.03, 0.10, 0.09, g)); ust.draw_arc(kuy, 7.5, 0, TAU, 20, r, 1.4)
	Ciz.yazi(ust, kuy + Vector2(-3.4, 5.0), "!" if a.degis else str(a.no), 16.0, Color(0.9, 1.0, 0.96, g), a.no * 3.0, 0.7)
