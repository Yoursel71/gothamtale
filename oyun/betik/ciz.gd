extends RefCounted
## Elle cizilmis gorunum: titrek cizgi, titrek harf, karalama yazi. Koordinatlar 576x324.

static var k := 0          # cizgiler saniyede 6 kez yeniden cizilir
static var kt := 0         # taslarin cursed sekli: saniyede 10
static var font: FontFile

static func h(a: float, b: float = 0.0) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0) * 2.0 - 1.0

static func hazirla() -> void:
	if font: return
	font = load("res://font/VT323-Regular.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.hinting = TextServer.HINTING_NONE

## Kose noktalarini alir, aralara titreyen noktalar ekler.
static func dalga(p: PackedVector2Array, tohum: float, genlik: float, adim := 13.0, kapali := true, kare := -1) -> PackedVector2Array:
	var q := PackedVector2Array()
	var kk := float(k if kare < 0 else kare)
	var n := p.size() if kapali else p.size() - 1
	for i in n:
		var a := p[i]; var b := p[(i + 1) % p.size()]
		var m := maxi(1, int(a.distance_to(b) / adim))
		for j in m:
			var s := tohum + i * 31.0 + j * 7.0
			var sabit := Vector2(h(s), h(s, 3.0)) * genlik             # kalici egrilik
			var titre := Vector2(h(s, kk), h(s + 9.0, kk)) * genlik * 0.45
			q.append(a.lerp(b, float(j) / m) + sabit + titre)
	if not kapali: q.append(p[p.size() - 1])
	return q

static func cizgi(c: CanvasItem, q: PackedVector2Array, renk: Color, kal: float, kapali := true) -> void:
	var p := q.duplicate()
	if kapali: p.append(q[0])
	c.draw_polyline(p, renk, kal)
	var r := PackedVector2Array()      # ikinci, biraz kaymis gecis: kalem izi
	for i in p.size(): r.append(p[i] + Vector2(h(i * 3.1, k), h(i * 5.7, k)) * kal * 0.35)
	c.draw_polyline(r, renk, kal * 0.6)

## Kalinligi degisen firca cizgisi (panel ve savas kutusu).
static func firca(c: CanvasItem, q: PackedVector2Array, renk: Color, kal: float, tohum := 0.0) -> void:
	var P := PackedVector2Array(); var I := PackedInt32Array()
	for i in q.size():
		var a := q[i]; var b := q[(i + 1) % q.size()]
		var w := kal * (1.0 + h(tohum + floorf(i / 2.0), k) * 0.30)
		_parca(P, I, a, b, w)
		var n := P.size()      # yuvarlak eklem
		for j in 8: P.append(a + SEKIZ[j] * w * 0.5)
		for j in range(1, 7): I.append_array([n, n + j, n + j + 1])
	_bas(c, P, I, renk)

## Cok sayida kisa cizgi tek seferde basilir (tarayicida her ayri cizim pahali).
const SEKIZ := [Vector2(1, 0), Vector2(0.7071, 0.7071), Vector2(0, 1), Vector2(-0.7071, 0.7071), Vector2(-1, 0), Vector2(-0.7071, -0.7071), Vector2(0, -1), Vector2(0.7071, -0.7071)]
static func _parca(P: PackedVector2Array, I: PackedInt32Array, a: Vector2, b: Vector2, w: float) -> void:
	var y := (b - a).normalized().orthogonal() * w * 0.5; var n := P.size()
	P.append(a + y); P.append(b + y); P.append(b - y); P.append(a - y)
	I.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
static func _bas(c: CanvasItem, P: PackedVector2Array, I: PackedInt32Array, renk: Color) -> void:
	if not I.is_empty(): RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(), I, P, PackedColorArray([renk]))

## Panelin tamamini tek parca buken yavas dalga. Icindeki her sey ayni dalgaya uyar.
static var _ek := -1; static var _ea := 0.0; static var _eb := 0.0; static var _ed := 0.0
static func egri(p: Vector2) -> Vector2:
	if _ek != k: _ek = k; _ea = 2.0 + h(k, 1.0) * 0.9; _eb = 0.6 + h(k, 2.0) * 0.8; _ed = 1.3 + h(k, 3.0)
	return p + Vector2(sin(p.y * 0.075 + _ed) * 1.8 + sin(p.x * 0.03 + _eb) * 1.2, sin(p.x * 0.047 + _ea) * 1.9 + sin(p.x * 0.019 + _eb) * 2.2)
static func egim(x: float) -> float: return (egri(Vector2(x + 4, 0)).y - egri(Vector2(x - 4, 0)).y) / 8.0

## Koseleri araliklarla bolup egri()'den gecirir.
static func bukuk(p: PackedVector2Array, adim := 7.0, puruz := 0.5, tohum := 0.0) -> PackedVector2Array:
	var q := PackedVector2Array()
	for i in p.size():
		var a := p[i]; var b := p[(i + 1) % p.size()]; var m := maxi(1, int(a.distance_to(b) / adim))
		for j in m:
			var t := tohum + i * 19.0 + j * 5.0
			q.append(egri(a.lerp(b, float(j) / m)) + Vector2(h(t, k), h(t + 3.0, k)) * puruz)
	return q

static func kutu(m: Vector2, b: Vector2, egim := 0.0) -> PackedVector2Array:
	return PackedVector2Array([m + Vector2(-b.x + egim, -b.y) / 2, m + Vector2(b.x + egim, -b.y) / 2, m + Vector2(b.x - egim, b.y) / 2, m + Vector2(-b.x - egim, b.y) / 2])

static func en(s: String, boy: float) -> float:
	return s.length() * boy * 0.44

## Her harfi ayri ayri egik ve dalgali basar.
static func yazi(c: CanvasItem, p: Vector2, s: String, boy: float, renk: Color, tohum := 0.0, jit := 1.0, taban := Transform2D.IDENTITY, bukme := false) -> void:
	var x := p.x
	var fs := int(round(boy * 5.0 / 3.0))      # ekrandaki gercek boyda bas: pikseller duzgun kalsin
	var o := boy / fs
	var oj := boy / 16.0
	for i in s.length():
		var ch := s[i]
		if ch != " ":
			var a := tohum + i * 5.3
			var y := p.y + sin(x * 0.045 + tohum + k * 0.22) * boy * 0.055 * jit + (h(a) * 0.7 + h(a, k) * 0.35) * jit * oj * 0.7
			var t := Transform2D((h(a, 1.0) * 0.05 + h(a, k) * 0.03) * jit, Vector2(o * (1.0 + h(a, 2.0) * 0.05 * jit), o * (1.0 + h(a, 4.0) * 0.09 * jit)), h(a, 6.0) * 0.10 * jit, Vector2(x, y))
			if bukme:
				var e := egim(x)
				t = Transform2D(t.x + Vector2(0, e) * t.x.x, t.y, egri(Vector2(x, y)))
			c.draw_set_transform_matrix(taban * t)
			c.draw_char(font, Vector2.ZERO, ch, fs, renk)
			c.draw_char(font, Vector2(fs * 0.02, 0.0), ch, fs, renk)
		x += boy * 0.44
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

# --- karalama harfler (cizgi cizgi, 0..4 x 0..6) ---
const HARF := {
	"A": ["0,6 2,0 4,6", "1,4 3,4"], "B": ["0,6 0,0 3,1 0,3 4,5 0,6"], "C": ["4,1 1,0 0,3 1,6 4,5"], "D": ["0,0 0,6 4,4 3,1 0,0"],
	"E": ["4,0 0,0 0,6 4,6", "0,3 3,3"], "F": ["4,0 0,0 0,6", "0,3 3,3"], "G": ["4,1 1,0 0,3 1,6 4,5 4,3 2,3"], "H": ["0,0 0,6", "4,0 4,6", "0,3 4,3"],
	"I": ["2,0 2,6"], "J": ["3,0 3,5 1,6 0,4"], "K": ["0,0 0,6", "4,0 0,3 4,6"], "L": ["0,0 0,6 4,6"], "M": ["0,6 0,0 2,3 4,0 4,6"], "N": ["0,6 0,0 4,6 4,0"],
	"O": ["2,0 0,2 1,6 3,6 4,2 2,0"], "P": ["0,6 0,0 4,1 3,3 0,3"], "R": ["0,6 0,0 4,1 0,3 4,6"], "S": ["4,0 0,1 4,4 3,6 0,5"], "T": ["0,0 4,0", "2,0 2,6"],
	"U": ["0,0 0,5 2,6 4,5 4,0"], "V": ["0,0 2,6 4,0"], "W": ["0,0 1,6 2,2 3,6 4,0"], "Y": ["0,0 2,3 4,0", "2,3 2,6"], "6": ["4,0 0,3 1,6 4,5 3,3 0,4"], "4": ["3,6 3,0 0,4 4,4"],
	"0": ["2,0 0,2 1,6 3,6 4,2 2,0"], "1": ["1,1 2,0 2,6"], "9": ["4,3 1,3 1,0 4,1 4,6"], "!": ["2,0 2,4", "2,5 2,6"],
}
static func karala(c: CanvasItem, p: Vector2, s: String, boy: float, renk: Color, kal: float, tohum: float, aci := 0.0) -> void:
	var o := boy / 6.0
	var yon := Vector2.from_angle(aci); var dik := yon.orthogonal()
	var x := 0.0
	var P := PackedVector2Array(); var I := PackedInt32Array()
	for i in s.length():
		if HARF.has(s[i]):
			var ol := o * (1.0 + h(tohum + i, 8.0) * 0.28)
			for yol: String in HARF[s[i]]:
				for tur in 2:
					var q := PackedVector2Array()
					for n in yol.split(" "):
						var v := n.split(",")
						var d := Vector2(float(v[0]) * 0.9, float(v[1])) * ol
						var t := tohum + i * 13.0 + q.size() * 3.0 + tur * 71.0
						d += Vector2(h(t) + h(t, k) * 0.8, h(t, 2.0) + h(t + 4.0, k) * 0.8) * o * 0.75
						d.y += sin((x + d.x) * 0.06 + tohum) * boy * 0.3
						q.append(p + yon * (x + d.x) - dik * d.y)
					for j in q.size() - 1: _parca(P, I, q[j], q[j + 1], kal * (1.0 if tur == 0 else 0.6))
		x += o * (5.2 if s[i] != " " else 3.6)
	_bas(c, P, I, renk)
