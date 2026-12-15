extends Node2D
## Butun saldirilarin ortagi: zaman, hasar, siyirma (TP) ve efektle bukulen tas cizimi.
## Alt siniflar: kur(), carpanlar(zaman), _ciz(). Hasar alani carpanlar()'dan gelir; cizimdeki bukulme onu degistirmez.
const Ciz = preload("res://betik/ciz.gd")
signal bitti
var gm := ShaderMaterial.new()
var kutu; var sah
var t := 0.0
var hiz := 1.0                 # satranc saati / kitap / 11 Bishops bunu degistirir
var zorluk := 0                # ayni saldiri tekrar gelince biraz sertlesir
var kisalt := false
var ses
var levy                       # goz isini icin
var son := 0.0
var siyir := 0.0               # bu karede siyirma (TP)
var siyir_guc := 1.0
var siyir_m := 13.0            # siyirma mesafesi
var vurdu := false
var tekler := []               # uyari seridiyle gelenler: t0, y (NAN: henuz nisan almadi), n, b (yari kalinlik), sure

func _ready() -> void:
	gm.shader = load("res://golge/buk.gdshader"); material = gm
func kur() -> void: pass
func carpanlar(_z: float) -> Array: return []      # [a, b, yaricap]
func _ek_siyir() -> void: pass
## Uyari seritleri: [a, b, yari kalinlik, gorunurluk 0..1, tohum]
func seritler(z: float) -> Array:
	var l := []
	for k in tekler:
		if is_nan(k.y): continue
		var g := serit_g(z, k.t0, k.get("sure", 0.85))
		if g > 0.0: l.append([Vector2(590, kutu.position.y + k.y), Vector2(205, kutu.position.y + k.y), k.get("b", 11.0), g, k.n])
	return l
## Guvenli nokta isareti (kutuyla ayni yesil): [merkez, yaricap, gorunurluk] ya da bos
func guvenli(_z: float) -> Array: return []
func serit_g(z: float, t0: float, sure: float) -> float: return clampf((z - t0) / 0.12, 0, 1) * clampf(1.0 - (z - t0 - sure) * 5.0, 0, 1)

func _process(d: float) -> void:
	t += d * hiz
	gm.set_shader_parameter("t", t)
	siyir = 0.0; vurdu = false
	for s in tekler:
		if is_nan(s.y) and t > s.t0:
			var sn: float = s.get("sinir", 44.0)
			s.y = clampf(sah.position.y - kutu.position.y, -sn, sn)
	for c in carpanlar(t):
		var u := uzak(sah.position, c[0], c[1])
		if u < c[2] + sah.R: vurdu = true
		elif u < c[2] + siyir_m: siyir = siyir_guc
	_ek_siyir()
	if t > son: set_process(false); bitti.emit()
	queue_redraw()

func uzak(p: Vector2, a: Vector2, b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))

## Tasi m noktasindan a yonune uzatarak cizer. uz: boy, en: genislik, guc: bukulme, par: parlaklik.
func tas(tex: Texture2D, m: Vector2, a: float, r0: float, uz: float, en: float, n: int, guc: float, par := 1.0, alfa := 1.0) -> void:
	draw_set_transform(m + Vector2.from_angle(a) * r0, a + PI / 2, Vector2.ONE)
	draw_texture_rect(tex, Rect2(-en * 1.1, -uz * 1.60, en * 2.2, uz * 1.65), false, Color(par, guc, (n % 24) / 50.0, alfa))
