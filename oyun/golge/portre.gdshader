shader_type canvas_item;
render_mode unshaded;
// Portre temiz kalir (yuz bozulmaz); yalniz kenarlari hafif titrer. Egim ve yassilma magnus.gd'de.
uniform float k = 0.0;
uniform float guc = 1.0;
uniform vec4 parlama : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float bozul = 0.0;    // 0..1: arada bir gelen kisa, hafif corruption (Levy'ninkinden cok az)
float h(float n){ return fract(sin(n * 91.7) * 43758.5453); }
float n2(vec2 p, float s){           // iki yonlu gurultu: yuzun her parcasi ayri yone kayar
	vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); i.x += s;
	return mix(mix(h(i.x + i.y*57.0), h(i.x + 1.0 + i.y*57.0), f.x), mix(h(i.x + (i.y+1.0)*57.0), h(i.x + 1.0 + (i.y+1.0)*57.0), f.x), f.y) - 0.5;
}
varying vec4 vc;
float g(float x, float s){ float i = floor(x); float f = fract(x); f = f*f*(3.0-2.0*f); return mix(h(i+s), h(i+1.0+s), f) - 0.5; }
void vertex(){ vc = COLOR; }
void fragment(){
	vec2 u = UV;
	u.x += g(u.y * 6.0, floor(k * 0.5) * 7.0) * 0.016 * guc;
	u.y += g(u.x * 5.0, floor(k * 0.5) * 5.0 + 3.0) * 0.010 * guc;
	float ks = k * 3.0;
	u += vec2(n2(UV * vec2(3.0, 4.0), ks), n2(UV * vec2(3.0, 3.0), ks + 41.0)) * vec2(0.10, 0.06) * bozul;
	float serit = n2(vec2(0.5, UV.y * 9.0), ks + 9.0);
	u.x += (serit > 0.22 ? 0.07 : (serit < -0.25 ? -0.05 : 0.0)) * bozul;
	vec4 c = texture(TEXTURE, u);
	if (u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) c.a = 0.0;
	c.rgb = mix(c.rgb, parlama.rgb, parlama.a);
	float alt = 1.0 - smoothstep(0.90, 1.0, UV.y);
	COLOR = vec4(c.rgb * vc.rgb, smoothstep(0.35, 0.65, c.a) * alt * vc.a);
}
