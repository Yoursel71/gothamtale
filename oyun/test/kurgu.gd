extends Node
## Dikey promo kurgusu: araclar/promo.py'nin yazdigi kare listesini (json) cizer, ham goruntuyu ffmpeg'e verir.
## godot --path oyun --fixed-fps 60 --disable-vsync res://test/kurgu.tscn -- <liste.json> <ham klasoru> <cikti.mp4> [tek kare png klasoru]
const Ciz = preload("res://betik/ciz.gd")
const B := Vector2i(1080, 1920)
const KOD := """shader_type canvas_item; render_mode unshaded;
uniform sampler2D kl : filter_linear, repeat_disable; uniform vec4 src; uniform vec2 kb; uniform vec2 hb; uniform float gain = 1.0; uniform float yirt = 0.0; uniform float bulan = 0.0; uniform float ab = 0.0; uniform float al = 1.0; uniform float k = 0.0; uniform float kz = 0.0; uniform float gri = 0.0;
float h(vec2 n){ return fract(sin(dot(n, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); return mix(mix(h(i), h(i+vec2(1,0)), f.x), mix(h(i+vec2(0,1)), h(i+vec2(1,1)), f.x), f.y); }
vec3 al_(vec2 u){      // keskin piksel: buyutunce bulanmaz, kenarlari esit kalir
	if (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) return vec3(0.0);
	vec2 p = u * kb; vec2 o = hb / (src.zw * kb); vec2 s = floor(p - 0.5) + 0.5; vec2 f = clamp((p - s - 0.5) * max(o, 1.0) + 0.5, 0.0, 1.0);
	return texture(kl, (s + f) / kb).rgb; }
void fragment(){
	vec2 u = src.xy + UV * src.zw; vec3 c;
	if (bulan > 0.0){ c = vec3(0.0); float t = h(UV * 913.0) * 6.28; for (int i = 0; i < 40; i++){ float r = sqrt((float(i) + 0.5) / 40.0) * bulan; float a = float(i) * 2.39996 + t; c += texture(kl, clamp(u + vec2(cos(a), sin(a) * kb.x / kb.y) * r, vec2(0.0), vec2(1.0))).rgb; } c /= 40.0; }
	else c = vec3(al_(u + vec2(ab, 0)).r, al_(u).g, al_(u - vec2(ab, 0)).b);
	c = c * gain; { float mk = max(c.r, max(c.g, c.b)); if (mk > 0.78) c *= (0.78 + 0.22 * (1.0 - exp(-(mk - 0.78) / 0.22))) / mk; }
	c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))), gri); c = mix(c, c * vec3(1.25, 0.62, 0.60), kz);
	float a = al;
	if (yirt > 0.0){ vec2 p = UV * hb; float q = (n2(p / 46.0 + k * 7.3) * 0.65 + n2(p / 15.0 + k * 3.1) * 0.35) * 46.0 * yirt; vec2 d = min(p, hb - p); if (mod(yirt, 1.0) > 0.4) d.x = 999.0; a *= step(q, min(d.x, d.y)); }
	COLOR = vec4(c, a); }"""
class Yz extends Node2D:
	var o := {}
	func _draw() -> void:
		if o.is_empty(): return
		var sat: PackedStringArray = str(o.m).split("\n"); var b: float = o.b; var r := Color(o.r); var ar := b * 0.92; var en := 0.0
		for s in sat: en = maxf(en, Ciz.en(s, b))
		var y0 := -ar * (sat.size() - 1) * 0.5 + b * 0.30
		if o.get("kutu", 0):
			var bo := Vector2(en + b * 0.9, ar * sat.size() + b * 0.42); var q := Ciz.dalga(Ciz.kutu(Vector2(b * 0.02, 0), bo, b * 0.10), float(o.n), b * 0.045, b * 0.5)
			draw_colored_polygon(q, Color(0.01, 0.005, 0.008, 0.93)); Ciz.cizgi(self, q, Color(o.get("kr", "e8dcdc")), b * 0.045)
		for i in sat.size():
			var s := sat[i]; var n := int(o.get("har", 9999)); var once := 0
			for z in i: once += sat[z].length()
			var tam := s; s = s.substr(0, maxi(0, n - once)); if s == "": continue
			var x := -(Ciz.en(tam, b) if not o.get("sol", 0) else en) * 0.5; var p := Vector2(x, y0 + i * ar)
			if not o.get("kutu", 0):
				var g := b * 0.065
				for d in [Vector2(-g, -g), Vector2(g, -g), Vector2(-g, g), Vector2(g, g), Vector2(0, -g * 1.3), Vector2(0, g * 1.3), Vector2(-g * 1.3, 0), Vector2(g * 1.3, 0), Vector2(0, g * 2.2)]: Ciz.yazi(self, p + d, s, b, Color(0.01, 0.0, 0.005), float(o.n) + i * 40.0, float(o.j))
			Ciz.yazi(self, p, s, b, r, float(o.n) + i * 40.0, float(o.j))
var sv := SubViewport.new(); var liste: Array; var f := -1; var K := {}; var havuz := {"k": [], "y": [], "r": [], "s": []}; var boru; var levy; var balik; var lk := Node2D.new(); var bk := Node2D.new(); var cik := ""; var png := ""; var gol := Shader.new(); var ht := {}; var tex := {}; var hamk := ""; var png_k := []
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0])); liste = j.kareler; hamk = a[1]; cik = a[2]; png = a[3] if a.size() > 3 else ""
	if a.size() > 4: for s in a[4].split(","): png_k.append(int(s))
	Ciz.hazirla(); gol.code = KOD; seed(5)
	sv.size = B; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; sv.disable_3d = true; sv.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(sv)
	var z := ColorRect.new(); z.color = Color.BLACK; z.size = B; z.z_index = -10; sv.add_child(z)
	levy = load("res://betik/levy.gd").new(); lk.add_child(levy); sv.add_child(lk); levy.yuz.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var g2 = load("res://betik/levy.gd").new(); g2.visible = false; add_child(g2); balik = load("res://betik/stockfish.gd").new(); balik.levy = g2; balik.arkada = false; balik.gor = 1.0; balik.gor_h = 1.0; bk.add_child(balik); sv.add_child(bk)
	if png == "":
		var p := OS.execute_with_pipe("ffmpeg", ["-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1080x1920", "-r", "60", "-i", "pipe:0", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "medium", "-crf", j.get("crf", "20"), "-maxrate", "14M", "-bufsize", "28M", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv", "-g", "60", "-an", cik])
		boru = p.stdio
	await get_tree().process_frame; await get_tree().process_frame
	RenderingServer.frame_post_draw.connect(_yaz); f = 0; _kur()
func _al(tur: String, i: int) -> Node:
	var h: Array = havuz[tur]
	while h.size() <= i:
		var n: Node
		match tur:
			"k": n = ColorRect.new(); n.material = ShaderMaterial.new(); n.material.shader = gol
			"y": n = Yz.new()
			"r": n = ColorRect.new()
			"s": n = Sprite2D.new()
		sv.add_child(n); h.append(n)
	return h[i]
func _dok(ad: String, no: int) -> ImageTexture:
	var a := "%s/%d" % [ad, no]
	if ht.has(a): return ht[a]
	if not K.has(ad):
		var bo := [960, 540]
		for s in FileAccess.get_file_as_string("%s/%s.txt" % [hamk, ad]).split("\n"): if s.begins_with("B "): bo = [int(s.split(" ")[1]), int(s.split(" ")[2])]; break
		var fa := FileAccess.open("%s/%s.rgb" % [hamk, ad], FileAccess.READ); K[ad] = [fa, bo[0], bo[1], fa.get_length() / (bo[0] * bo[1] * 3)]
	var q: Array = K[ad]; var by: int = q[1] * q[2] * 3; q[0].seek(clampi(no, 0, q[3] - 1) * by)
	var t := ImageTexture.create_from_image(Image.create_from_data(q[1], q[2], false, Image.FORMAT_RGB8, q[0].get_buffer(by))); ht[a] = t; return t
func _kur() -> void:      # bu karenin butun katmanlari
	var t := f / 60.0; Ciz.k = int(t * 6.0); Ciz.kt = int(t * 10.0)
	var say := {"k": 0, "y": 0, "r": 0, "s": 0}; lk.visible = false; bk.visible = false
	if ht.size() > 40: ht.clear()
	var z := 0
	for o in liste[f]:
		z += 4
		match o.t:
			"k":
				var n: ColorRect = _al("k", say.k); say.k += 1; var tx := _dok(o.ad, int(o.no)); var m: ShaderMaterial = n.material
				n.position = Vector2(o.h[0], o.h[1]); n.size = Vector2(o.h[2], o.h[3]); n.pivot_offset = n.size / 2; n.rotation = o.get("a", 0.0); n.z_index = z; n.visible = true
				m.set_shader_parameter("kl", tx); m.set_shader_parameter("kb", Vector2(tx.get_size())); m.set_shader_parameter("hb", n.size); m.set_shader_parameter("src", Vector4(o.s[0], o.s[1], o.s[2], o.s[3])); m.set_shader_parameter("k", float(Ciz.k % 50))
				for p in [["gain", 1.0], ["yirt", 0.0], ["bulan", 0.0], ["ab", 0.0], ["al", 1.0], ["kz", 0.0], ["gri", 0.0]]: m.set_shader_parameter(p[0], float(o.get(p[0], p[1])))
			"y":
				var n: Yz = _al("y", say.y); say.y += 1; n.o = o; n.position = Vector2(o.x, o.y); n.scale = Vector2.ONE * float(o.get("sc", 1.0)); n.rotation = float(o.get("a", 0.0)); n.modulate.a = float(o.get("al", 1.0)); n.z_index = z; n.visible = true; n.queue_redraw()
			"r":
				var n: ColorRect = _al("r", say.r); say.r += 1; n.position = Vector2(o.h[0], o.h[1]); n.size = Vector2(o.h[2], o.h[3]); n.color = Color(Color(o.r), float(o.al)); n.z_index = z; n.visible = true
			"s":
				var n: Sprite2D = _al("s", say.s); say.s += 1
				if not tex.has(o.ad): tex[o.ad] = load("res://gorsel/%s.png" % o.ad)
				n.texture = tex[o.ad]; n.position = Vector2(o.x, o.y); n.scale = Vector2.ONE * float(o.sc); n.rotation = float(o.get("a", 0.0)) + Ciz.h(Ciz.k, o.x) * 0.04 * float(o.get("j", 1.0)); n.modulate = Color(Color(o.get("r", "ffffff")), float(o.get("al", 1.0))); n.z_index = z; n.visible = true
			"L":
				lk.visible = true; lk.z_index = z; lk.scale = Vector2.ONE * float(o.sc); lk.position = Vector2(o.x, o.y) - Vector2(466, 116) * float(o.sc); lk.rotation = 0.0; lk.modulate.a = float(o.get("al", 1.0)); levy.delirme = float(o.get("d", 0.0)); levy.kararma = float(o.get("ka", 0.0)); levy.yuz_hizi = float(o.get("hz", 9.0))
				var iy: bool = int(o.get("iyi", 0)) == 1
				if iy and not levy.iyi: levy.duzel(); levy.dagil = 1.0
				elif not iy and levy.iyi: levy.iyi = false; levy.dagil = 0.0; levy.yuz.texture = load("res://gorsel/levy.png"); levy.gm.set_shader_parameter("normal_oran", 0.0); levy.gm.set_shader_parameter("guc", 1.0); levy._yuz_degis()
			"F":
				bk.visible = true; bk.z_index = z; bk.scale = Vector2.ONE * float(o.sc); bk.position = Vector2(o.x, o.y) - Vector2(448, 118) * float(o.sc); bk.modulate.a = float(o.get("al", 1.0)); balik.zay_h = float(o.get("zay", 0.3)); balik.cubuk.visible = int(o.get("cubuk", 0)) == 1
	for tur in say: for i in range(say[tur], havuz[tur].size()): havuz[tur][i].visible = false
func _process(_d: float) -> void: pass
func _yaz() -> void:
	if f < 0: return
	if png != "":
		if f in png_k: sv.get_texture().get_image().save_png("%s/k_%05d.png" % [png, f])
	else:
		var g := sv.get_texture().get_image(); g.convert(Image.FORMAT_RGB8); boru.store_buffer(g.get_data())
	f += 1
	if f % 300 == 0: print("kare ", f, "/", liste.size())
	if f >= liste.size():
		RenderingServer.frame_post_draw.disconnect(_yaz); f = -1
		if boru: boru.close()
		print("KURGU bitti ", liste.size()); get_tree().quit(); return
	_kur.call_deferred()
