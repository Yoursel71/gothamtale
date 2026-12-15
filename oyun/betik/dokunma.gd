extends Node2D
## Telefon: elle cizilmis ekran tuslari, dik/yan yerlesim ve mobil ayarlar. Tuslar gercek klavye tusu gibi olay gonderir;
## oyunun geri kalani telefonda oldugunu bilmez. Ilk dokunusta (ya da telefon tarayicisinda hemen) acilir.
const Ciz = preload("res://betik/ciz.gd")
const TURUNCU := Color8(214, 118, 28); const SARI := Color8(255, 232, 70); const BEYAZ := Color8(240, 226, 224)
const BOYLAR := [0.82, 1.0, 1.2]; const BOY_AD := ["Small", "Medium", "Large"]
const YONLER := {KEY_RIGHT: Vector2(1, 0), KEY_DOWN: Vector2(0, 1), KEY_LEFT: Vector2(-1, 0), KEY_UP: Vector2(0, -1)}
static var ayar := {"tuslu": true, "boy": 1, "solak": false, "titre": true}
static var acik := false
var sv                         # savas.gd
var panel := false             # ayarlar ekrani
var parmak := {}               # dokunma no -> "yon" | "ok" | "geri" | "surukle" | "bos"
var basili := {}               # gonderilmis tuslar
var bo := Vector2(960, 540); var oy := Rect2(0, 0, 960, 540); var dik := false; var bir := 540.0
var iz := []

func _ready() -> void:
	var c := ConfigFile.new()
	if c.load("user://mobil.cfg") == OK: for a in ayar: ayar[a] = c.get_value("m", a, ayar[a])
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile") or OS.has_environment("GE_MOBIL"): acik = true
	get_viewport().size_changed.connect(_yerles); _yerles()
func _kaydet() -> void:
	var c := ConfigFile.new()
	for a in ayar: c.set_value("m", a, ayar[a])
	c.save("user://mobil.cfg")

func _yerles() -> void:
	if not acik: return
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	bo = get_viewport_rect().size; dik = bo.y > bo.x * 0.95; bir = minf(bo.x, bo.y)
	var g := 1.0
	if not dik and ayar.tuslu: g = clampf((bo.x - 2.0 * _yb() * 1.06) / 960.0, 0.80, 1.0)      # yanda tuslara yer
	var b := Vector2(960, 540) * g
	oy = Rect2(Vector2((bo.x - b.x) * 0.5, minf((bo.y - b.y) * 0.5, bo.y * 0.11) if dik else (bo.y - b.y) * (0.0 if bo.y > bo.x * 0.68 and ayar.tuslu else 0.4)), b)
	sv.ofs = oy.position; sv.scale = Vector2.ONE * g * 5.0 / 3.0
	iz = []
func _yb() -> float: return bir * 0.36 * BOYLAR[ayar.boy]      # yon tusunun capi
func _yon_m() -> Vector2: return _yan(Vector2(_yb() * 0.54 + bir * (0.03 if dik else 0.0), _alt()))
func _alt() -> float: return (oy.end.y + (bo.y - oy.end.y) * 0.46) if dik else (bo.y - maxf(_yb() * 0.53, _ok_r() * 2.1) if bo.y > bo.x * 0.68 else bo.y * 0.60)
func _yan(p: Vector2) -> Vector2: return Vector2(bo.x - p.x, p.y) if ayar.solak else p
func _ok_r() -> float: return bir * 0.105 * BOYLAR[ayar.boy]
func _ok_m() -> Vector2: return _yan(Vector2(bo.x - _ok_r() * 1.25 - bir * (0.03 if dik else 0.0), _alt() - _ok_r() * (0.75 if dik else 1.15)))
func _geri_m() -> Vector2: return _yan(Vector2(bo.x - _ok_r() * (3.0 if dik else 1.25) - bir * (0.03 if dik else 0.0), _alt() + _ok_r() * (0.75 if dik else 1.15)))
func _ayar_m() -> Vector2: return Vector2(bo.x * 0.5, bo.y - bir * 0.07) if dik else Vector2(bo.x - bir * 0.11, bir * 0.07)
func _bekliyor() -> bool: return sv.durum in [sv.D.MENU, sv.D.LISTE, sv.D.OKU, sv.D.GIRIS, sv.D.KONUS, sv.D.SEC] or (sv.durum == sv.D.HIKAYE and not (sv.hik and sv.hik.ders and (sv.hik.ders.k_ol > 0.0 or sv.hik.ders.durum == "nisan" or (sv.hik.ders.durum == "" and sv.hik.e == sv.hik.E.DERS)))) or (sv.durum == sv.D.SON and sv.son.get("sec", false))
func _satirlar() -> Array:
	var l := [["tuslu", "Controls", "Buttons" if ayar.tuslu else "Swipe"], ["boy", "Button size", BOY_AD[ayar.boy]], ["solak", "D-pad", "Right" if ayar.solak else "Left"], ["titre", "Vibration", "On" if ayar.titre else "Off"]]
	if OS.has_feature("web") and _js("document.fullscreenEnabled?1:0") == 1: l.append(["tam", "Fullscreen", "On" if _js("document.fullscreenElement?1:0") == 1 else "Off"])
	l.append(["kapat", "Back to the game", ""]); return l
func _js(s: String): return JavaScriptBridge.eval(s, true)
func _sat_y(i: int, n: int) -> float: return bo.y * 0.5 + (i - (n - 1) * 0.5) * bir * 0.115

# ---------------------------------------------------------------- dokunus
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and not acik: acik = true; _yerles()
	if not acik: return
	if e is InputEventScreenTouch:
		if e.pressed and OS.has_feature("web") and not sv.tiklandi: return      # ilk dokunus oyunu baslatir
		if e.pressed: _bas(e.index, e.position)
		elif parmak.has(e.index):
			parmak.erase(e.index); _guncelle()
			if not "surukle" in parmak.values(): sv.sah.itki = Vector2.ZERO
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and parmak.has(e.index):
		if parmak[e.index] is String and parmak[e.index] == "bos" and not ayar.tuslu and not panel and sv.kaciyor(): parmak[e.index] = "surukle"      # parmak kutu acilirken konmus
		if parmak[e.index] is String and parmak[e.index] == "surukle": sv.sah.itki += e.relative / sv.scale.x * 1.3
		elif parmak[e.index] is Vector2: parmak[e.index] = e.position - _yon_m(); _guncelle()
		get_viewport().set_input_as_handled()
func _bas(no: int, p: Vector2) -> void:
	parmak[no] = "bos"
	if panel: _panel_bas(p); return
	if _bekliyor() and p.distance_to(_ayar_m()) < bir * 0.085: parmak.clear(); _guncelle(); panel = true; sv.ses.cal("onay"); return
	if ayar.tuslu:
		if p.distance_to(_yon_m()) < _yb() * 0.62 and (sv.kaciyor() or not oy.has_point(p) or _okta(p)): parmak[no] = p - _yon_m(); _guncelle(); return
		if p.distance_to(_ok_m()) < _ok_r() * 1.2: parmak[no] = "ok"; _guncelle(); return
		if p.distance_to(_geri_m()) < _ok_r() * 1.2: parmak[no] = "geri"; _guncelle(); return
	elif sv.kaciyor(): parmak[no] = "surukle"; return
	if oy.has_point(p) or (not ayar.tuslu and not _secim()): sv.dokun((p - oy.position) / sv.scale.x)
func _okta(p: Vector2) -> bool:      # cizili oklardan birinin ustunde mi
	for y in YONLER.values(): if Rect2(_yon_m() + y * _yb() * 0.335, Vector2.ZERO).grow(_yb() * 0.18).has_point(p): return true
	return false
func _secim() -> bool: return sv.durum == sv.D.LISTE or (sv.hik != null and (sv.hik.e in [sv.hik.E.KOC, sv.hik.E.SOR] or (sv.hik.ders != null and sv.hik.ders.durum == "liste")))
func _panel_bas(p: Vector2) -> void:
	var l := _satirlar()
	for i in l.size():
		if absf(p.y - _sat_y(i, l.size())) > bir * 0.055: continue
		sv.ses.cal("onay")
		match l[i][0]:
			"boy": ayar.boy = (ayar.boy + 1) % 3
			"kapat": panel = false
			"tam": _js("(document.fullscreenElement?document.exitFullscreen():document.documentElement.requestFullscreen()).catch(()=>{})")
			var a: ayar[a] = not ayar[a]
		if l[i][0] == "titre": titre(40)
		_kaydet(); _yerles(); return
## Parmaklarin durumunu tus olayina cevirir. Menude tek yon, saldirida sekiz yon.
func _guncelle() -> void:
	var y := {}
	for v in parmak.values():
		if v is Vector2:
			if v.length() < _yb() * 0.10: continue
			var n: Vector2 = v.normalized()
			for k in YONLER:
				if n.dot(YONLER[k]) > (0.40 if sv.kaciyor() else 0.7072): y[k] = true
		elif v == "ok": y[KEY_Z] = true
		elif v == "geri": y[KEY_X] = true
	for k in basili.keys(): if not y.has(k): _olay(k, false); basili.erase(k)
	for k in y: if not basili.has(k): basili[k] = true; _olay(k, true)
func _olay(k: int, b: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = b; Input.parse_input_event(e)
func titre(ms: int) -> void: if acik and ayar.titre: Input.vibrate_handheld(ms)
func _exit_tree() -> void: for k in basili: _olay(k, false)
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT: parmak.clear(); if sv: _guncelle()

# ---------------------------------------------------------------- cizim
func _process(_d: float) -> void:
	if not acik: return
	var im := [Ciz.k, panel, sv.durum, basili.keys(), _bekliyor(), ayar.values()]
	if panel or im != iz: iz = im; queue_redraw()
func _draw() -> void:
	if not acik: return
	for r in [Rect2(-4, -4, bo.x + 8, oy.position.y + 4), Rect2(-4, oy.end.y, bo.x + 8, bo.y - oy.end.y + 4), Rect2(-4, -4, oy.position.x + 4, bo.y + 8), Rect2(oy.end.x, -4, bo.x - oy.end.x + 4, bo.y + 8)]:
		if r.size.x > 4.5 and r.size.y > 4.5: draw_rect(r, Color.BLACK)
	if panel: _panel_ciz(); return
	var sal: bool = sv.kaciyor()
	if ayar.tuslu and (not OS.has_feature("web") or sv.tiklandi):
		var b := _yb()
		for k in YONLER:
			var y: Vector2 = YONLER[k]; var r := _renk(basili.has(k)); var m: Vector2 = _yon_m() + y * b * 0.335
			_cerceve(m, Vector2(b, b) * 0.31, r, 40.0 + y.x * 7 + y.y * 13)
			var d := y.orthogonal()
			draw_colored_polygon(PackedVector2Array([m + y * b * 0.085, m - y * b * 0.06 + d * b * 0.085, m - y * b * 0.06 - d * b * 0.085]), r)
		_yuvarlak(_ok_m(), _ok_r(), _renk(basili.has(KEY_Z), 0.35 if sal else 0.9), "OK", 60.0)
		_yuvarlak(_geri_m(), _ok_r() * 0.86, _renk(basili.has(KEY_X)), "SLOW" if sal else "BACK", 80.0)
	if _bekliyor() and (not OS.has_feature("web") or sv.tiklandi):
		var bb := Vector2(bir * 0.20, bir * 0.075)
		_cerceve(_ayar_m(), bb, Color(0.55, 0.50, 0.50, 0.8), 90.0)
		_orta(_ayar_m(), "OPTIONS", bir * 0.042, Color(0.72, 0.66, 0.66, 0.9), 90.0)
func _renk(b: bool, a := 0.9) -> Color: return SARI if b else Color(TURUNCU, a)
func _duz() -> bool: return sv.durum == sv.D.HIKAYE or sv.bekle_tik      # titrek cizgi yalniz Levy dovusunde
func _cerceve(m: Vector2, b: Vector2, r: Color, n: float) -> void:
	if _duz(): draw_rect(Rect2(m - b * 0.5, b), Color(0, 0, 0, 0.55)); draw_rect(Rect2(m - b * 0.5, b), r, false, bir * 0.0062); return
	var q := Ciz.dalga(Ciz.kutu(m, b, Ciz.h(n, Ciz.k / 2) * b.y * 0.06), n, bir * 0.004, bir * 0.03)
	draw_colored_polygon(q, Color(0, 0, 0, 0.55)); Ciz.firca(self, q, r, bir * 0.0062, n)
func _yuvarlak(m: Vector2, r: float, renk: Color, s: String, n: float) -> void:
	if _duz():
		draw_circle(m, r, Color(0, 0, 0, 0.55)); draw_arc(m, r, 0.0, TAU, 48, renk, bir * 0.0062)
		_orta(m, s, r * (0.95 if s.length() < 3 else 0.62), renk, n); return
	var q := PackedVector2Array()
	for i in 22: q.append(m + Vector2.from_angle(i * TAU / 22) * r * (1.0 + Ciz.h(n + i, Ciz.k) * 0.02 + Ciz.h(n + i / 3) * 0.035))
	draw_colored_polygon(q, Color(0, 0, 0, 0.55)); Ciz.firca(self, q, renk, bir * 0.0062, n)
	_orta(m, s, r * (0.95 if s.length() < 3 else 0.62), renk, n)
func _orta(m: Vector2, s: String, boy: float, r: Color, n: float) -> void:
	Ciz.yazi(self, m + Vector2(-Ciz.en(s, boy) * 0.5, boy * 0.28), s, boy, r, n, 0.0 if _duz() else 0.7)
func _panel_ciz() -> void:
	draw_rect(Rect2(Vector2(-4, -4), bo + Vector2(8, 8)), Color(0, 0, 0, 0.90))
	var l := _satirlar(); var boy := bir * 0.066; var x := bo.x * 0.5 - bir * 0.40
	_orta(Vector2(bo.x * 0.5, _sat_y(-1, l.size())), "MOBILE OPTIONS", boy * 1.05, BEYAZ, 3.0)
	for i in l.size():
		var y := _sat_y(i, l.size()) + boy * 0.28
		Ciz.yazi(self, Vector2(x, y), l[i][1], boy, SARI if l[i][0] == "kapat" else BEYAZ, i * 9.0, 0.0 if _duz() else 0.8)
		Ciz.yazi(self, Vector2(bo.x * 0.5 + bir * 0.40 - Ciz.en(l[i][2], boy), y), l[i][2], boy, TURUNCU, i * 9.0 + 4.0, 0.0 if _duz() else 0.8)
