extends Node2D
const Ciz = preload("res://betik/ciz.gd")
var s: Sprite2D
var gm: ShaderMaterial
var normal: Texture2D = load("res://gorsel/magnus.png")
var yorgun_tex: Texture2D = load("res://gorsel/magnus_yorgun.png")
var taban := Vector2(134, 198)
var ez := Vector2.ONE          # kisa tepki (vurus, rok)
var yassi := 0.0               # 1: tas firlatirken yassilir, sonra yavasca uzar (videodaki squish)
var sars := 0.0
var geri := 0.0                # vurulunca geri savrulur
var bak := 0.0                 # -1..1: kutudaki sahi izleyerek yana yatar
var zor_an := false            # can az: omuzlar duser, hizli solur
var t := 0.0
var parlama := Color(1, 1, 1, 0)
var yorgun := false:
	set(v): yorgun = v; s.texture = yorgun_tex if v else normal
var son_k := -1
var bozul := 0.0
var bozul_say := 2.0
var rasgele := Vector2.ONE

func _ready() -> void:
	gm = ShaderMaterial.new(); gm.shader = load("res://golge/portre.gdshader")
	s = Sprite2D.new(); s.texture = normal; s.material = gm; s.centered = false; s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	s.offset = Vector2(-normal.get_width() / 2.0, -normal.get_height())
	add_child(s)

func _process(d: float) -> void:
	sars = move_toward(sars, 0.0, d * 2.5); t += d; geri = lerpf(geri, 0.0, 1.0 - exp(-d * 6.0))
	parlama.a = move_toward(parlama.a, 0.0, d * 1.8)
	ez = ez.lerp(Vector2.ONE, 1.0 - exp(-d * 7.0))
	if Ciz.k != son_k:
		son_k = Ciz.k
		rasgele = Vector2(1.0 + Ciz.h(son_k / 2, 2.0) * 0.03, 1.0 + Ciz.h(son_k / 2, 5.0) * 0.02)
	yassi = lerpf(yassi, 0.0, 1.0 - exp(-d * 2.7))
	var o := Vector2(0.40, 0.60).lerp(Vector2(0.80, 0.37), yassi) * rasgele * ez
	var sol := sin(t * (5.2 if zor_an else 2.1)); o *= Vector2(1.0 - sol * 0.006, (0.97 if zor_an else 1.0) + sol * (0.016 if zor_an else 0.010))      # nefes
	# saga donuk: omuz cizgisi saga dogru yukari yatik, yuz dik kalir
	s.transform = Transform2D(Vector2(o.x, (-0.21 + geri * 0.10) * o.x), Vector2(-bak * 0.045 + geri * 0.16, o.y), Vector2.ZERO)
	position = taban + Vector2(-geri * 13.0 + bak * 2.5, 0) + Vector2(randf_range(-1, 1), randf_range(-0.4, 0.4)) * sars * 9.0
	gm.set_shader_parameter("k", float(Ciz.k % 50)); gm.set_shader_parameter("parlama", parlama)
	# hafif corruption: birkac saniyede bir, cok kisa; hasar alinca da
	bozul = move_toward(bozul, 0.0, d * 4.0); bozul_say -= d
	if bozul_say <= 0.0: bozul_say = randf_range(1.6, 3.4); bozul = randf_range(0.6, 1.0)
	gm.set_shader_parameter("bozul", maxf(bozul, sars))
	gm.set_shader_parameter("guc", 1.0 + sars * 4.0)
