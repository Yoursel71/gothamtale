extends Node2D
## ACT > Engine: bir saldiri boyunca Stockfish gidilecek guvenli yeri gosterir. Oyunun gercek hasar alanina bakar.
const CAM := Color(0.36, 0.92, 0.74)
const ZAMAN := [0.08, 0.2, 0.34, 0.5, 0.7]
var s                          # o anki saldiri
var sah; var kutu
var acik := false
var hedef := Vector2.ZERO; var yer := Vector2.ZERO
var say := 0.0; var gor := 0.0; var t := 0.0

func _process(d: float) -> void:
	t += d; say -= d
	var v: bool = acik and is_instance_valid(s)
	var once := gor
	gor = move_toward(gor, 1.0 if v else 0.0, d * 5.0)
	if v and say <= 0.0: say = 0.12; hedef = _bul()      # saniyede ~8 kez
	if gor <= 0.0: yer = hedef
	yer = yer.lerp(hedef, 1.0 - exp(-d * 14.0))
	if gor > 0.0 or v or once > 0.0: queue_redraw()      # gor 0'a indigi karede de cizilir, yoksa soluk son kare ekranda kalir

func _bul() -> Vector2:
	var l := []
	for z in ZAMAN: l.append([s.carpanlar(s.t + z * s.hiz), s.seritler(s.t + z * s.hiz)])
	var ben: Vector2 = sah.position - kutu.position; var en := -INF; var sec := hedef
	var gv: Array = s.guvenli(s.t)
	for y in 5:
		for x in 8:
			var p := Vector2(-84.0 + x * 24.0, -48.0 + y * 24.0) if x < 7 or y > 0 else hedef
			if absf(p.x) > 88.0: continue
			var puan := 24.0
			for i in ZAMAN.size():
				var m: Vector2 = kutu.position + ben.move_toward(p, 134.0 * ZAMAN[i])
				for c in l[i][0]: puan = minf(puan, s.uzak(m, c[0], c[1]) - c[2] - sah.R)
				if i > 2:
					for c in l[i][1]: puan = minf(puan, s.uzak(m, c[0], c[1]) - c[2] - sah.R + 4.0)
			if not gv.is_empty() and gv[2] > 0.0: puan -= (kutu.position + p).distance_to(gv[0]) * 0.5
			puan -= ben.distance_to(p) * 0.04 + p.distance_to(hedef) * 0.03
			if puan > en: en = puan; sec = p
	return sec

func _draw() -> void:
	if gor <= 0.0: return
	var m: Vector2 = kutu.position + yer; var r := Color(CAM, 0.85 * gor); var b := 9.0 + sin(t * 9.0) * 1.2
	var f: Vector2 = m - sah.position
	if f.length() > 16.0:
		var y := f.normalized()
		for i in int((f.length() - 14.0) / 7.0): draw_circle(sah.position + y * (12.0 + i * 7.0), 1.3, Color(CAM, 0.55 * gor))
	for k in 4:      # dort kose: nisan isareti
		var v := Vector2(1 if k % 2 else -1, 1 if k > 1 else -1) * b
		draw_line(m + v, m + v - Vector2(signf(v.x) * 5.0, 0), r, 1.6); draw_line(m + v, m + v - Vector2(0, signf(v.y) * 5.0), r, 1.6)
