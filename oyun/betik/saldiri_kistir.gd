extends "res://betik/saldiri.gd"
## 8. tur: merdiven mati. Iki kale sirayla bir alt yatayi tutar, sah son yataya kadar itilir; sonra kale o yataydan gecer. KACILMAZ (kullanici istedi).
const YATAY := 5; const ADIM := 0.16
const VAR := [0.35, 1.25, 2.45, 3.45]      # kalelerin 0..3. yatayi tuttugu anlar (sol, sag, sol, sag)
const SOZ := 3.95; const UYAR_T := 5.0; const GEC := 5.95; const V := 620.0
var tex: Texture2D = load("res://gorsel/tas_r.png")
var vurulan := 0; var dedi := false
signal adim                    # kale yere vurdu

func kur() -> void: son = GEC + 1.1
func _yuk() -> float: return kutu.boy.y / YATAY
func _orta(i: float) -> float: return (i - (YATAY - 1) * 0.5) * _yuk()
## Kalenin bulundugu yatay (ara degerli): taraf 0 sol, 1 sag. Henuz gelmediyse -2.
func _yatay(taraf: int, z: float) -> float:
	var y := -2.0
	for i in range(taraf, VAR.size(), 2):
		if z >= VAR[i]: y = lerpf(y, float(i), ease(clampf((z - VAR[i]) / ADIM, 0, 1), 2.4))
	if taraf == 0 and z >= UYAR_T: y = lerpf(y, 4.0, ease(clampf((z - UYAR_T) / ADIM, 0, 1), 2.4))
	return y
func _sinir(z: float) -> float:      # sahin cikamayacagi ust kenar
	var y := -INF
	for k in 2: y = maxf(y, minf(_yatay(k, z), 3.0))
	return _orta(y) + _yuk() * 0.5 if y > -1.0 else -INF
func _bur(z: float) -> float: return -98.0 + maxf(0.0, z - GEC) * V      # son kalenin burnu (kutu icinde)

func _process(d: float) -> void:
	super(d)
	sah.ust = _sinir(t)
	while vurulan < VAR.size() and t >= VAR[vurulan] + ADIM: vurulan += 1; adim.emit()
	if vurulan == 4 and t >= UYAR_T + ADIM: vurulan = 5; adim.emit()
	if not dedi and t >= SOZ: dedi = true; ses.cal("levy_kapan")
func carpanlar(z: float) -> Array:
	if z < GEC: return []
	return [[kutu.dunya(Vector2(_bur(z) - 60.0, _orta(4))), kutu.dunya(Vector2(_bur(z), _orta(4))), 11.0]]
func seritler(z: float) -> Array:
	var g := serit_g(z, UYAR_T, GEC - UYAR_T + 0.1)
	return [[kutu.dunya(Vector2(-98, _orta(4))), kutu.dunya(Vector2(98, _orta(4))), 11.0, g, 3.0]] if g > 0.0 else []

func _draw() -> void:
	var s := _sinir(t)
	if s > -100.0:      # tutulan yataylar: ust uste ince firca izleri, alt kenari yirtik
		for k in 5:
			var p := PackedVector2Array([kutu.dunya(Vector2(-96, -kutu.boy.y * 0.5 + 2)), kutu.dunya(Vector2(96, -kutu.boy.y * 0.5 + 2))])
			for i in 25: p.append(kutu.dunya(Vector2(96.0 - i * 8.0, maxf(s - 1.0 - k * 2.2 + Ciz.h(i * 3.0 + k * 50.0, Ciz.k) * 2.6, -kutu.boy.y * 0.5 + 3.0))))
			draw_colored_polygon(p, Color(0.20, 0.0, 0.01, 0.20))
	for k in 2:
		var y := _yatay(k, t)
		if y <= -1.9: continue
		var yon := 1.0 if k == 0 else -1.0
		var x := -yon * 112.0 + (_bur(t) + 98.0 if k == 0 else 0.0)
		var m: Vector2 = kutu.dunya(Vector2(x - yon * 66.0, _orta(y)))
		var a: float = kutu.rotation + (0.0 if k == 0 else PI)
		var hizli := k == 0 and t > GEC
		if hizli: tas(tex, m - Vector2.from_angle(a) * 46.0, a, 0.0, 84.0, 40.0, 8, 0.9, 1.0, 0.25)
		tas(tex, m, a, 0.0, 96.0 if hizli else 80.0, 40.0, 5 + k * 9, 0.62, 1.0, clampf((y + 1.9) * 1.2, 0, 1))
	draw_set_transform(Vector2.ZERO)
