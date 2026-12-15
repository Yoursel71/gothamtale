extends Node2D
## Panel, TP bari, yazilar, menuler. Hepsi kodla, elle cizilmis gibi titreyerek cizilir.
const Ciz = preload("res://betik/ciz.gd")
signal harf_basildi
const DUGME := [["r", "FIGHT"], ["b", "ACT"], ["p", "ITEM"], ["k", "MERCY"], ["n", "DEFEND"]]
const TURUNCU := Color8(214, 118, 28)
const SARI := Color8(255, 232, 70)
const BEYAZ := Color8(240, 226, 224)
var kucuk := {}
var can := 160; var max_can := 160
var can_yumusak := 160.0
var tp := 0.0; var tp_yumusak := 0.0
var menu := 0.0; var menu_acik := false
var secili := 0
var metin := ""; var harf := 0.0; var hiz := 48.0
var liste := []                # alt menu: [ad, aciklama, acik_mi]
var liste_sec := 0
var dusen := []                # harcanan TP parcalari
var sayilar := []              # ucan sayilar
var vurus := 0.0
var karart := 0.0
var son_h := 0; var dur := 0.0      # noktalamada kisa durak
var iz := []
var hop := 0.0                 # panel ziplar (Mittens girip cikarken)
var kirik := []                # kirik parcalar: q (ucgen, merkeze gore), m, p, v, r, w, c, a, kal (TP parcasi mi)
var kir_t := 99.0; var tp_par := false; var topla := -1.0      # topla: 0..1 parcalar geri birlesir
var catlak := 0.0; var yara := 0      # catlak cizgileri 0..1; yara: onceki kirilmalardan kalan izler
const YER_Y := 259.0
var yok := []; var tp_yok := false      # True Levy: lazerle yok edilen dugmeler ve TP bari

func _ready() -> void:
	for p in "pnbrqk": kucuk[p] = load("res://gorsel/kucuk_%s.png" % p)

func yaz(s: String) -> void:
	metin = s; harf = 0.0; son_h = 0; dur = 0.0; liste = []
func bitti() -> bool: return int(harf) >= metin.length()
func tamamla() -> void: harf = metin.length()

func sayi(p: Vector2, s: String, r: Color) -> void:
	sayilar.append({"p": p, "s": s, "r": r, "t": 0.0, "n": randf() * 90})

## Lazer: once catlar, sonra parcalanir. kalici: True Levy, bir daha toplanmaz (Fischer gelene kadar yerde durur).
func tp_catla() -> void:
	catlak = 0.0; create_tween().tween_property(self, "catlak", 1.0, 0.38).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
func tp_kir(vur: Vector2) -> void:
	kirik = kirik.filter(func(p): return not p.kal); var n := 13; var iz_ := []
	for i in n + 1:      # sol, orta, sag kirik noktalari
		var q := _tp_nokta(float(i) / n); var b := 0.0 if i in [0, n] else 5.0
		var f := func(u: float, g: float) -> Vector2: return (q[0] as Vector2).lerp(q[1], u) + Vector2(0, Ciz.h(i * 3.0 + u * 7.0, 91.0 + yara) * g)
		iz_.append([f.call(0.0, b), f.call(0.5 + Ciz.h(i, 77.0 + yara) * 0.28, b * 1.4), f.call(1.0, b)])
	for i in n:
		var dolu := (i + 0.5) / n <= tp / 100.0
		for j in 2:
			for u in [[iz_[i][j], iz_[i][j + 1], iz_[i + 1][j]], [iz_[i + 1][j], iz_[i][j + 1], iz_[i + 1][j + 1]]]:
				var c := (Color8(238, 120, 30) if dolu else Color8(130, 8, 13)).lightened(randf() * 0.16).darkened(randf() * 0.22)
				_parca(u, c, vur, true)
	tp_par = true; topla = -1.0; kir_t = 0.0; yara += 1
func _parca(u: Array, c: Color, vur: Vector2, kal: bool) -> void:
	var m: Vector2 = (u[0] + u[1] + u[2]) / 3.0
	kirik.append({"q": [u[0] - m, u[1] - m, u[2] - m], "m": m, "p": Vector2.ZERO, "v": (m - vur).normalized() * randf_range(50, 190) + Vector2(randf_range(-30, 110), randf_range(-150, -20)), "r": 0.0, "w": randf_range(-11, 11), "c": c, "a": 1.0, "kal": kal})
func tp_topla() -> void:
	if not tp_par: return
	topla = 0.0
	for p in kirik: p.b = p.p; p.br = wrapf(p.r, -PI, PI)
	var t := create_tween(); t.tween_property(self, "topla", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): tp_par = false; topla = -1.0; kirik = kirik.filter(func(p): return not p.kal); vurus = maxf(vurus, 0.2))
## Dugme de ayni sekilde parcalanir.
func dugme_kir(i: int, vur: Vector2) -> void:
	var m := Vector2(185 + i * 49.0, 246); var ks := []
	for v in [Vector2(-20, -13), Vector2(-5, -14), Vector2(8, -13), Vector2(20, -13), Vector2(21, 0), Vector2(20, 13), Vector2(4, 14), Vector2(-8, 13), Vector2(-20, 13), Vector2(-21, 1)]: ks.append(m + v)
	for j in ks.size():
		var a: Vector2 = ks[j]; var b: Vector2 = ks[(j + 1) % ks.size()]; var o := m + Vector2(Ciz.h(j, 3.0), Ciz.h(j, 4.0)) * 3.0
		var a2 := a.lerp(o, 0.35); var b2 := b.lerp(o, 0.35)
		for u in [[a, b, a2], [a2, b, b2]]: _parca(u, TURUNCU.lightened(randf() * 0.15), vur, false)
		_parca([a2, b2, o], Color8(52, 26, 10), vur, false)
	kir_t = 0.0

func tp_harca(m: float) -> void:
	dusen.append({"a": tp, "b": tp - m, "t": 0.0, "v": Vector2(randf_range(14, 26), -50), "p": Vector2.ZERO, "r": 0.0})
	tp -= m; tp_yumusak = tp

func _process(d: float) -> void:
	menu = move_toward(menu, 1.0 if menu_acik else 0.0, d * 6.0)
	can_yumusak = move_toward(can_yumusak, can, d * 130.0)
	tp_yumusak = lerpf(tp_yumusak, tp, 1.0 - exp(-d * 8.0))
	if absf(tp_yumusak - tp) < 0.1: tp_yumusak = tp
	vurus = move_toward(vurus, 0.0, d * 3.0); hop = move_toward(hop, 0.0, d * 3.2)
	kir_t += d; _kirik_isle(d)
	if dur > 0.0: dur -= d
	elif harf < metin.length():
		harf += d * hiz
		if int(harf) != son_h:
			son_h = int(harf)
			if son_h <= metin.length() and metin[son_h - 1] != " ": harf_basildi.emit()
			if son_h < metin.length() and metin[son_h - 1] in ".,!?" and metin[son_h] in " \n": dur = 0.13
	for p in dusen:
		p.t += d; p.v.y += 340 * d; p.p += p.v * d; p.r += d * 3.4
	dusen = dusen.filter(func(p): return p.t < 1.6)
	for s in sayilar: s.t += d
	sayilar = sayilar.filter(func(s): return s.t < 1.1)
	# titreme saniyede 6: arada hicbir sey degismediyse yeniden cizilmez
	var par := not liste.is_empty() and liste.any(func(s): return s.size() > 3)
	var im := [Ciz.k, menu, menu_acik, can_yumusak, can, max_can, snappedf(tp_yumusak, 0.5), int(round(tp)), vurus, karart, secili, int(harf), metin, liste, liste_sec, dusen.size(), sayilar.size(), yok.size(), tp_yok, hop, catlak, topla]
	if par or (not kirik.is_empty() and kir_t < 3.2) or not dusen.is_empty() or not sayilar.is_empty() or im != iz: iz = im; queue_redraw()

func _kirik_isle(d: float) -> void:
	if kirik.is_empty() or (kir_t > 3.2 and topla < 0.0): return
	for p in kirik:
		if topla >= 0.0 and p.kal: p.p = (p.b as Vector2) * (1.0 - topla); p.r = p.br * (1.0 - topla); p.a = move_toward(p.a, 1.0, d * 6.0); continue
		p.v.y += 460.0 * d; p.p += p.v * d; p.r += p.w * d
		if p.m.y + p.p.y > YER_Y and p.v.y > 0.0:      # yere vurur, seker, kalir
			p.p.y = YER_Y - p.m.y; p.v = Vector2(p.v.x * 0.55, -p.v.y * 0.34 if p.v.y > 60.0 else 0.0); p.w *= 0.45
		if not p.kal and kir_t > 1.6: p.a = move_toward(p.a, 0.0, d * 1.4)
	if kir_t > 3.1: kirik = kirik.filter(func(p): return p.a > 0.0)
func _kirik_ciz(kr: Color) -> void:
	if kirik.is_empty(): return
	var P := PackedVector2Array(); var I := PackedInt32Array(); var C := PackedColorArray()
	for p in kirik:
		for i in 3: I.append(P.size()); P.append(p.m + p.p + (p.q[i] as Vector2).rotated(p.r)); C.append(Color(p.c * kr, p.a))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), I, P, C)
## Catlaklar: bir kere kirilan bar izini tasir.
func _catlak_ciz() -> void:
	for n in yara + (1 if catlak > 0.0 and not tp_par else 0):
		if n > 3: break
		var g := catlak if n == yara else 1.0
		for kol in 4:
			var o := 0.55 + Ciz.h(n, 5.0) * 0.25; var u := 0.5; var q := PackedVector2Array(); var yn := 1.0 if kol % 2 else -1.0
			for i in 9:
				if i > g * 8.5: break
				var w := _tp_nokta(clampf(o, 0.01, 0.99)); q.append((w[0] as Vector2).lerp(w[1], clampf(u, 0.0, 1.0)))
				o += yn * (0.026 + absf(Ciz.h(i + kol * 9.0, n + 1.0)) * 0.035); u += Ciz.h(i * 2.0 + kol * 5.0, n + 2.0) * 0.62 + (0.10 if kol > 1 else -0.10)
			if q.size() > 1: draw_polyline(q, Color8(14, 2, 3), 1.8 if n == yara else 1.1)
func _tp_nokta(o: float) -> Array:      # o: 0 alt, 1 ust
	var y := lerpf(228.0, 24.0, o)
	var e := sin(o * 5.0 + 1.0) * 1.5
	return [Vector2(53 + e * 2.0, y + 8), Vector2(78 + e * 1.4, y - 8)]

func _tp_poli(a: float, b: float, tohum: float) -> PackedVector2Array:
	var sol := PackedVector2Array(); var sag := PackedVector2Array()
	var n := maxi(1, int(absf(b - a) * 14))
	for i in n + 1:
		var q := _tp_nokta(lerpf(a, b, float(i) / n))
		sol.append(q[0] + Vector2(Ciz.h(tohum + i, Ciz.k / 2) * 1.2, 0))
		sag.append(q[1] + Vector2(Ciz.h(tohum + i + 50.0, Ciz.k / 2) * 1.2, 0))
	sag.reverse(); sol.append_array(sag)
	return sol

func _tp_ciz(kr: Color) -> void:
	# --- TP ---
	if not tp_par:
		draw_colored_polygon(_tp_poli(-0.01, 1.01, 3.0), Color8(20, 4, 5))
		draw_colored_polygon(_tp_poli(0.0, 1.0, 5.0), Color8(112, 6, 10) * kr)
	var o := clampf(tp_yumusak / 100.0, 0.0, 1.0)
	if o > 0.012 and not tp_par:
		draw_colored_polygon(_tp_poli(0.0, o, 7.0), (Color8(238, 120, 30) if o < 0.995 else Color8(255, 222, 70)) * kr)
		var u := _tp_nokta(o)
		draw_line(u[0], u[1], Color8(255, 236, 190) * kr, 2.0)
	if not tp_par: _catlak_ciz()
	for p in dusen:
		var q := _tp_poli(p.b / 100.0, p.a / 100.0, 9.0)
		var m := Vector2.ZERO
		for v in q: m += v
		m /= q.size()
		for i in q.size(): q[i] = m + (q[i] - m).rotated(p.r) + p.p
		draw_colored_polygon(q, Color(1.0, 0.62, 0.25, clampf(1.8 - p.t, 0, 1)))
	var tt := Transform2D(0.0, Vector2(1.1, 1.25), -0.16, Vector2(14, 66)) * Transform2D(-0.12, Vector2.ZERO)
	Ciz.yazi(self, Vector2(1.5, 2), "TP", 34, Color(0.28, 0.2, 0.2), 4.0, 1.0, tt)
	Ciz.yazi(self, Vector2.ZERO, "TP", 34, BEYAZ * kr, 4.0, 1.0, tt)
	var ys := "%d%%" % int(round(tp))
	var yb := 27.0 if ys.length() < 3 else (22.0 if ys.length() < 4 else 17.0)
	Ciz.yazi(self, Vector2(13, 110), ys, yb, Color(0.28, 0.2, 0.2), 9.0, 1.3)
	Ciz.yazi(self, Vector2(12, 108), ys, yb, BEYAZ * kr, 9.0, 1.3)

func _draw() -> void:
	var kr := Color.WHITE.lerp(Color(0.60, 0.50, 0.50), karart)
	if not tp_yok: _tp_ciz(kr)
	_kirik_ciz(kr)
	# --- panel: hepsi tek parca bukulur ---
	var ust := lerpf(218.0, 198.0, ease(menu, 0.5)) - sin(hop * PI) * 7.0
	var sx := Ciz.h(Ciz.k, 4.0) * vurus * 5.0
	var q := Ciz.bukuk(PackedVector2Array([Vector2(146 + sx, ust + 2), Vector2(425 + sx, ust - 1), Vector2(422 + sx, 263), Vector2(149 + sx, 265)]), 7.0, 0.55)
	draw_colored_polygon(q, Color(0.0, 0.0, 0.0))
	Ciz.firca(self, q, Color8(101, 96, 99) * kr, 3.0, 1.0)
	var by := ust + 19.0
	draw_set_transform(Ciz.egri(Vector2(163 + sx, by + 2)), Ciz.h(Ciz.k, 2.0) * 0.08, Vector2(0.80, 1.1))
	draw_texture_rect(kucuk.k, Rect2(-9, -10, 18, 18), false, Color(0.78, 0.20, 0.20) * kr)
	draw_set_transform(Vector2.ZERO)
	Ciz.yazi(self, Vector2(177 + sx, by + 9), "MAGNUS", 25.2, BEYAZ * kr, 1.0, 1.0, Transform2D.IDENTITY, true)
	Ciz.yazi(self, Vector2(300 + sx, by + 9), "HP", 15, BEYAZ * kr, 2.0, 0.7, Transform2D.IDENTITY, true)
	var c0 := Vector2(319 + sx, by - 1); var bo := Vector2(93, 12)
	draw_colored_polygon(_bar(c0, bo, 0.0, 1.0), Color8(84, 10, 18) * kr)
	var do := clampf(can_yumusak / float(max_can), 0.0, 1.0)
	if do > 0.01: draw_colored_polygon(_bar(c0, bo, 0.0, maxf(do, 0.03)), (Color8(120, 112, 124) if can > 40 else Color8(196, 160, 60)) * kr)
	var cr := (BEYAZ if can > 40 else SARI) if vurus <= 0.0 else Color(1, 0.3, 0.25)
	var tb := Transform2D.IDENTITY
	Ciz.yazi(self, Vector2(346 + sx, by - 4), str(can), 16, cr * kr, 6.0, 1.0, tb, true)
	Ciz.yazi(self, Vector2(373 + sx, by - 4), "/", 16, cr * kr, 7.0, 1.0, tb, true)
	Ciz.yazi(self, Vector2(386 + sx, by - 4), str(max_can), 16, cr * kr, 8.0, 1.0, tb, true)
	# --- dugmeler ---
	if menu > 0.35:
		var ma := smoothstep(0.35, 1.0, menu)
		for i in 5:
			if i in yok: continue
			var m := Vector2(185 + i * 49.0, lerpf(268, 246, ma))
			var r: Color = (SARI if i == secili and menu_acik and liste.is_empty() else TURUNCU)
			if i == secili and not liste.is_empty(): r = SARI.darkened(0.25)
			r.a = ma
			# her dugme kendi yamuklugunda: boyu ve egimi cizimden cizime degisir
			var bb := Vector2(40 + Ciz.h(i, 5.0) * 2.0, 27 + Ciz.h(i + 2.0, Ciz.k / 2) * 2.2)
			var kose := Ciz.kutu(m, bb, Ciz.h(i, Ciz.k / 2) * 5.0)
			for j in 4: kose[j] += Vector2(Ciz.h(i * 4 + j, Ciz.k / 2), Ciz.h(i * 4 + j, 9.0)) * 1.6
			Ciz.firca(self, Ciz.bukuk(kose, 8.0, 0.45, 30.0 + i * 9), r, 1.6, i * 7.0)
			_simge(DUGME[i][0], Ciz.egri(m + Vector2(0, -3.0)), r, i)
			var ad: String = DUGME[i][1]
			Ciz.yazi(self, m + Vector2(-Ciz.en(ad, 10.5) / 2, 11.5), ad, 10.5, r, 30.0 + i * 7, 1.0, tb, true)
	# --- alt serit ---
	if liste.is_empty():
		_metin(metin.substr(0, int(harf)), Vector2(22, 291), 23.5, 51)
	else:
		for i in liste.size():
			var y := 280.0 + (i % 3) * 18.0
			var x := 40.0 + (i / 3) * 132.0
			var r: Color = BEYAZ if liste[i][2] else Color(0.42, 0.38, 0.38)
			var par: bool = liste[i].size() > 3      # parlayan secenek
			if par: r = Color(1.0, 0.86, 0.35).lerp(Color(1, 1, 1), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008))
			if i == liste_sec:
				if liste[i][2]: r = SARI
				draw_set_transform(Vector2(x - 12 + Ciz.h(Ciz.k) * 0.6, y - 5), Ciz.h(Ciz.k, 3.0) * 0.12, Vector2.ONE)
				draw_texture_rect(kucuk.k, Rect2(-8, -8, 16, 16), false, Color(1, 0.1, 0.1))
				draw_set_transform(Vector2.ZERO)
			if par:
				for v in [Vector2(1.5, 0), Vector2(-1.5, 0), Vector2(0, 1.5), Vector2(0, -1.5)]: Ciz.yazi(self, Vector2(x, y) + v, liste[i][0], 20, Color(0.85, 0.30, 0.05, 0.45), i * 11.0, 0.8)
			Ciz.yazi(self, Vector2(x, y), liste[i][0], 20, r, i * 11.0, 0.8)
		_metin(liste[liste_sec][1], Vector2(322, 283), 17, 35, Color(0.62, 0.57, 0.57))
	# --- ucan sayilar ---
	for s in sayilar:
		var b: float = s.t
		var z := 26.0 + 14.0 * maxf(0.0, 1.0 - b * 7.0)
		var v: Vector2 = s.p + Vector2(0, -22.0 * ease(minf(b * 2.0, 1.0), 0.3))
		var r: Color = s.r; r.a = clampf((1.1 - b) * 3.0, 0, 1)
		Ciz.yazi(self, v + Vector2(1.5, 1.5), s.s, z, Color(0, 0, 0, r.a), s.n, 1.4)
		Ciz.yazi(self, v, s.s, z, r, s.n, 1.4)

func _bar(c: Vector2, b: Vector2, u: float, v: float) -> PackedVector2Array:
	# videodaki gibi sol kenari yatik bar
	return Ciz.bukuk(PackedVector2Array([c + Vector2(b.x * u - 2.0 * (1.0 - u), 0), c + Vector2(b.x * v, 0), c + Vector2(b.x * v, b.y), c + Vector2(b.x * u + 2.0, b.y)]), 8.0, 0.35, 70.0)

## Elle cizilmis tas simgeleri (16x16 izgara, dolu cokgen).
const SIMGE := {
	"r": ["3,1 5,1 5,3 7,3 7,1 9,1 9,3 11,3 11,1 13,1 13,5 11,6 11,11 13,13 13,15 3,15 3,13 5,11 5,6 3,5"],
	"b": ["8,0 10,2 9,4 11,6 12,9 10,12 13,13 13,15 3,15 3,13 6,12 4,9 5,5", "!9,4 7,8 8,8 10,5"],
	"p": ["8,2 10,3 10,6 9,7 10,8 9,9 10,12 12,13 12,15 4,15 4,13 6,12 7,9 6,8 7,7 6,6 6,3"],
	"k": ["7,0 9,0 9,2 10,2 10,3 9,3 9,5 12,4 15,6 14,9 12,12 12,15 4,15 4,12 2,9 1,6 4,4 7,5 7,3 6,3 6,2 7,2", "!4,6 6,7 6,10 4,9", "!12,6 10,7 10,10 12,9"],
	"n": ["6,1 8,2 11,3 13,7 13,15 4,15 5,12 8,9 5,9 3,11 1,9 4,4"],
}
func _simge(ad: String, m: Vector2, r: Color, n: int) -> void:
	for yol: String in SIMGE[ad]:
		var oyuk := yol.begins_with("!")
		var q := PackedVector2Array()
		for a in yol.trim_prefix("!").split(" "):
			var v := a.split(",")
			var t := n * 50.0 + q.size() * 3.0
			q.append(m + (Vector2(float(v[0]), float(v[1])) - Vector2(8, 8)) * 0.92 + Vector2(Ciz.h(t, Ciz.k), Ciz.h(t + 1.0, Ciz.k)) * 0.45)
		if Geometry2D.triangulate_polygon(q).is_empty(): continue
		draw_colored_polygon(q, Color(0, 0, 0, r.a) if oyuk else r)

func _metin(s: String, p: Vector2, boy: float, en: int, r := BEYAZ) -> void:
	var sat := ""; var y := p.y
	var tam := metin if liste.is_empty() else s       # sarma tam metne gore: kelime ziplamasin
	var kalan := s.length()
	for par in tam.split("\n"):
		for kel in par.split(" "):
			if sat.length() + kel.length() + 1 > en:
				_satir(sat, p.x, y, boy, r, kalan); kalan -= sat.length() + 1
				y += boy * 1.0; sat = kel
			else: sat = kel if sat == "" else sat + " " + kel
		_satir(sat, p.x, y, boy, r, kalan); kalan -= sat.length() + 1
		y += boy * 1.0; sat = ""

func _satir(s: String, x: float, y: float, boy: float, r: Color, kalan: int) -> void:
	if kalan > 0: Ciz.yazi(self, Vector2(x, y), s.substr(0, kalan), boy, r, y)
