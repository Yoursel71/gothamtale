extends Node2D
## chess.com'un gercek bot sekmesi (ekran kaydi gibi asagi kayar, doner) + egik tahta, ikisi de cok karanlik.
const Ciz = preload("res://betik/ciz.gd")
const EN := 196.0          # ekranin ucte biri, sol kenara yapisik
var cek := 0.0             # 1: saldirida sola cekilmis
var cekilsin := false
var tex: Texture2D = load("res://gorsel/bot_sekmesi.png")
var t := 0.0
var zemin := Node2D.new()     # egik tahta: bir kez cizilir, sonra yalniz donup kayar

func _ready() -> void:
	zemin.show_behind_parent = true; add_child(zemin); zemin.draw.connect(_zemin_ciz)
func _zemin_ciz() -> void:
	zemin.draw_rect(Rect2(-900, -900, 1800, 1800), Color8(40, 32, 28))
	for y in range(-13, 12):
		for x in range(-15, 10):
			var ko := (x + y) & 1
			var r := Color8(62, 51, 43) if ko else Color8(43, 35, 30)
			var f := Ciz.h(x * 3.0 + y * 17.0) * 0.012
			zemin.draw_rect(Rect2(x * 34.0, y * 34.0, 34.2, 34.2), r.lightened(f) if f > 0 else r.darkened(-f))
func _process(d: float) -> void:
	t += d
	var a := -0.30 + sin(t * 0.13) * 0.02
	zemin.transform = Transform2D(a, Vector2(415, 130)) * Transform2D(0.0, Vector2(0, fposmod(t * 5.0, 68.0)))
	cek = move_toward(cek, 1.0 if cekilsin else 0.0, d * 2.4)
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var yari := float(tex.get_height())
	var o := EN / 280.0
	var bas := fposmod(t * 124.0, yari * 2.0)       # sayfa asagi kaydirilir: icerik yukari akar
	var dilim := 6.0                                # ince dilimler: hafif dalgali ekran
	var y := -60.0
	var sol := -smoothstep(0.0, 1.0, cek) * 260.0
	var dl := []      # once butun koyu zemin, sonra butun dokular: iki cizimde biter
	while y < 340.0 and cek < 1.0:
		var ky := fposmod(bas + (y + 60.0) / o, yari * 2.0)
		var sut := 0.0 if ky < yari else 280.0
		var yy := fmod(ky, yari)
		var boy := minf(dilim / o, yari - yy)
		var n := (y - 150.0) / 200.0
		# sol kenar hep ekranin kenarinda; bukulme sag kenarda
		var en := EN + 8.0 + n * 20.0 - n * n * 24.0 + sin(y * 0.03 + t * 0.9) * 3.0 + Ciz.h(floorf(y / 18.0), Ciz.k) * 0.5
		dl.append([Transform2D(Vector2(1.0, -0.10), Vector2(0.0, 1.0), Vector2(sol - 4.0, y + 18.0)), Rect2(0, 0, en, boy * o + 0.4), Rect2(sut, yy, 280, boy)])
		y += boy * o
	for q in dl: draw_set_transform_matrix(q[0]); draw_rect(q[1], Color8(31, 25, 23, 190))
	for q in dl: draw_set_transform_matrix(q[0]); draw_texture_rect_region(tex, q[1], q[2], Color(0.66, 0.45, 0.38, 0.24))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# Levy'nin tarafi: videodaki siyah saydam levha. Sol kenari kivrilarak, kesik kesik hareket eder
	var lev := PackedVector2Array()
	var kn := int(t * 10.0); var an := floorf(t * 1.1)
	for j in 24:
		var yy := -20.0 + j * 13.0; var n := (yy - 130.0) / 160.0
		var egri := lerpf(Ciz.h(an), Ciz.h(an + 1.0), smoothstep(0.55, 1.0, fmod(t * 1.1, 1.0)))
		var x := 352.0 + n * n * 26.0 + n * egri * 30.0 + sin(yy * 0.022 + t * 1.3) * 11.0 + sin(yy * 0.06 - t * 2.1) * 4.0
		lev.append(Vector2(x + Ciz.h(j, kn) * 1.6, yy))
	var ic := lev.duplicate()
	for j in ic.size(): ic[j].x += 9.0 + Ciz.h(j * 3.0, kn / 2) * 6.0
	for q: PackedVector2Array in [lev, ic]:
		q.append(Vector2(600, 290)); q.append(Vector2(600, -20))
		draw_colored_polygon(q, Color(0.012, 0.008, 0.010, 0.36))
	# alt serit
	var alt := Ciz.dalga(PackedVector2Array([Vector2(-20, 264), Vector2(600, 264), Vector2(600, 350), Vector2(-20, 350)]), 8.0, 2.2, 18.0, true, Ciz.k / 2)
	draw_colored_polygon(alt, Color8(21, 17, 16))
