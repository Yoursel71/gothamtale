shader_type canvas_item;
render_mode unshaded;
// Levy'nin yuzu: her "yuz" degisiminde baska turlu uzar, ezilir, kirmiziya boyanir.
uniform float yuz = 0.0;
uniform float k = 0.0;
uniform float guc = 1.0;
uniform float kararma = 0.0;   // 1: kara siluet
uniform float normal_oran = 0.0;
float h(float n){ return fract(sin(n * 91.7) * 43758.5453); }
float g(float x, float s){ float i = floor(x); float f = fract(x); f = f*f*(3.0-2.0*f); return mix(h(i+s), h(i+1.0+s), f) - 0.5; }
float n2(vec2 p, float s){           // iki yonlu gurultu: yuzun her parcasi ayri yone kayar
	vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); i.x += s;
	return mix(mix(h(i.x + i.y*57.0), h(i.x + 1.0 + i.y*57.0), f.x), mix(h(i.x + (i.y+1.0)*57.0), h(i.x + 1.0 + (i.y+1.0)*57.0), f.x), f.y) - 0.5;
}
varying vec4 vc;
const float PAY = 1.6;        // kopan parcalar icin yuzun etrafinda bos alan
void vertex(){ vc = COLOR; VERTEX *= PAY; UV = (UV - 0.5) * PAY + 0.5; }
void fragment(){
	vec2 u = UV;
	float s = yuz * 17.0;
	// dikey esneme: bazi bolgeler uzar, bazilari ezilir
	u.y += g(u.y * 4.0, s) * 0.13 * guc;
	// yatay: satir satir kayma + yuzun eni degisir
	float en = 1.0 + g(u.y * 3.0, s + 40.0) * 0.60 * guc;
	u.x = 0.5 + (u.x - 0.5) * en + g(u.y * 6.0, s + 9.0) * 0.10 * guc;
	// bir gozun buyumesi
	vec2 goz = vec2(h(s + 2.0) > 0.5 ? 0.64 : 0.35, 0.36);
	vec2 d = (u - goz) * vec2(1.0, 1.35);
	u -= (u - goz) * 0.45 * smoothstep(0.20, 0.0, length(d)) * guc * h(s + 3.0);
	// corruption: gozler egrilir, agiz surulur, cene kayar
	float ic = smoothstep(1.05, 0.75, UV.y);
	u += vec2(n2(UV * vec2(2.6, 3.4), s + 11.0), n2(UV * vec2(2.8, 3.0), s + 71.0)) * vec2(0.21, 0.17) * guc * ic;
	u += vec2(n2(UV * vec2(6.0, 8.0), s + 131.0), n2(UV * vec2(7.0, 6.0), s + 191.0)) * vec2(0.085, 0.07) * guc * ic;
	u.x += g(u.y * 22.0, k * 3.1) * 0.018 * guc;
	vec4 c = texture(TEXTURE, u);
	if (u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) c.a = 0.0;
	float l = dot(c.rgb, vec3(0.35, 0.5, 0.15));
	l = clamp((l - 0.12) * 1.35, 0.0, 1.0);
	l = floor(l * 7.0 + g(u.y * 40.0 + u.x * 31.0, k) * 0.7 + 0.5) / 7.0;
	vec3 lanet = mix(vec3(0.03, 0.01, 0.015), vec3(0.55, 0.06, 0.05), smoothstep(0.0, 0.42, l));
	lanet = mix(lanet, vec3(1.0, 0.43, 0.30), smoothstep(0.38, 0.72, l));
	lanet = mix(lanet, vec3(1.0, 0.80, 0.70), smoothstep(0.80, 1.0, l));
	vec3 r = mix(lanet, c.rgb, normal_oran);
	r = mix(r, vec3(mix(1.0, 0.22, kararma), 0.0, 0.01) * (0.12 + l), smoothstep(0.0, 0.6, kararma));
	float alt = smoothstep(0.98, 0.66 + g(u.x * 9.0, s + k) * 0.16, UV.y);
	float yuz_a = step(0.4, c.a * alt + g(u.x*70.0+u.y*90.0, k) * 0.35 * (1.0 - alt));
	// yuzden geriye dogru kopan koyu, tirtikli parcalar
	float iz = 0.0;
	vec2 yon = vec2(0.055 * (h(s + 8.0) > 0.35 ? 1.0 : -1.0), -0.020 + 0.03 * h(s + 6.0));
	for (int i = 1; i <= 6; i++){
		vec2 q = u - yon * float(i);
		float sinir = n2(vec2(q.x * 7.0, q.y * 26.0), s + floor(k * 0.5) * 13.0) + 0.5;
		if (q.x > 0.0 && q.x < 1.0 && q.y > 0.0 && q.y < 0.93 && sinir > 0.26 + float(i) * 0.085) iz = max(iz, step(0.5, texture(TEXTURE, q).a) * (1.0 - float(i) * 0.09));
	}
	yuz_a = mix(yuz_a, smoothstep(0.3, 0.7, c.a), normal_oran); iz *= 1.0 - normal_oran;
	vec3 izr = mix(vec3(0.035, 0.012, 0.014), vec3(0.20, 0.015, 0.015), step(0.12, n2(u * vec2(9.0, 30.0), s + 3.0)));
	COLOR = vec4(mix(izr, r, yuz_a) * vc.rgb, max(yuz_a, iz * 0.92) * vc.a);
}
