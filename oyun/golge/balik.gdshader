shader_type canvas_item;
render_mode unshaded;
// Lanetli Stockfish: levy.gdshader'in aynisi gibi ezilir, uzar, yirtilir; renkleri hasta yesil. Goz kizil DEGIL: ifade resimdeki catik kas; yuz az bozulur ki okunsun.
uniform float yuz = 0.0;
uniform float k = 0.0;
uniform float guc = 1.0;
const vec2 GOZ = vec2(0.107, 0.466);
float h(float n){ return fract(sin(n * 91.7) * 43758.5453); }
float g(float x, float s){ float i = floor(x); float f = fract(x); f = f*f*(3.0-2.0*f); return mix(h(i+s), h(i+1.0+s), f) - 0.5; }
float n2(vec2 p, float s){
	vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); i.x += s;
	return mix(mix(h(i.x + i.y*57.0), h(i.x + 1.0 + i.y*57.0), f.x), mix(h(i.x + (i.y+1.0)*57.0), h(i.x + 1.0 + (i.y+1.0)*57.0), f.x), f.y) - 0.5;
}
varying vec4 vc;
const float PAY = 1.7;
void vertex(){ vc = COLOR; VERTEX *= PAY; UV = (UV - 0.5) * PAY + 0.5; }
void fragment(){
	vec2 u = UV; float s = yuz * 17.0;
	float yz = smoothstep(0.50, 0.20, length((UV - GOZ) * vec2(2.2, 1.0)));      // yuz: 1, govde: 0
	float gc = guc * (1.0 - 0.72 * yz);
	// govde boyunca kalinlasir, incelir, dalgalanir
	u.y = 0.5 + (u.y - 0.5) * (1.0 + g(u.x * 4.0, s + 40.0) * 0.70 * guc) + g(u.x * 5.0, s + 9.0) * 0.22 * gc;
	u.x += g(u.x * 5.0, s) * 0.10 * gc;
	// goz buyur
	vec2 d = (u - GOZ) * vec2(2.7, 1.0);
	u -= (u - GOZ) * 0.62 * smoothstep(0.34, 0.0, length(d)) * (0.45 + 0.55 * h(s + 3.0)) * min(guc, 1.0);
	// corruption
	u += vec2(n2(UV * vec2(6.0, 2.6), s + 11.0), n2(UV * vec2(6.0, 2.8), s + 71.0)) * vec2(0.09, 0.26) * gc;
	u += vec2(n2(UV * vec2(16.0, 7.0), s + 131.0), n2(UV * vec2(15.0, 6.0), s + 191.0)) * vec2(0.035, 0.11) * gc;
	u.y += g(u.x * 34.0, k * 3.1) * 0.035 * gc;
	float serit = n2(vec2(0.5, UV.y * 8.0), s + floor(k * 0.5) * 9.0);
	u.x += (serit > 0.30 ? 0.06 : (serit < -0.32 ? -0.05 : 0.0)) * gc;
	vec4 c = texture(TEXTURE, u);
	if (u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) c.a = 0.0;
	float l = clamp((dot(c.rgb, vec3(0.35, 0.5, 0.15)) - 0.20) * 1.45, 0.0, 1.0);
	l *= 1.0 - 0.45 * smoothstep(0.45, 0.85, u.y) * (1.0 - yz);      // karni karanlik
	l += 0.20 * yz * smoothstep(0.10, 0.30, l);      // yuz acilir, kas simsiyah kalir
	l = floor(l * 5.0 + g(u.y * 30.0 + u.x * 61.0, k) * 0.8 + 0.5) / 5.0;
	vec3 r = mix(vec3(0.012, 0.028, 0.024), vec3(0.04, 0.22, 0.17), smoothstep(0.0, 0.40, l));
	r = mix(r, vec3(0.26, 0.55, 0.40), smoothstep(0.38, 0.68, l));
	r = mix(r, vec3(0.74, 0.88, 0.66), smoothstep(0.76, 1.0, l));
	float e = length((u - GOZ) * vec2(2.7, 1.0)) + g(u.x * 60.0 + u.y * 40.0, k) * 0.02;
	float ak = dot(c.rgb, vec3(0.35, 0.5, 0.15));      // goz aki soluk sari, bebegi siyah
	float ic = step(e, 0.066);
	r = mix(r, mix(vec3(0.66, 0.62, 0.30), vec3(0.96, 0.94, 0.70), step(0.66, ak)), ic * step(0.47, ak));
	r = mix(r, vec3(0.008, 0.010, 0.009), step(ak, 0.24) * step(0.3, yz) * step(e, 0.20));      // kas ve bebek
	float ba = step(0.45, c.a);
	// kuyruga dogru kopan koyu parcalar
	float iz = 0.0; vec2 yon = vec2(-0.034, (h(s + 6.0) - 0.5) * 0.10);
	for (int i = 1; i <= 6; i++){
		vec2 q = u + yon * float(i);
		float sinir = n2(vec2(q.x * 22.0, q.y * 9.0), s + floor(k * 0.5) * 13.0) + 0.5;
		if (q.x > 0.0 && q.x < 1.0 && q.y > 0.0 && q.y < 1.0 && sinir > 0.28 + float(i) * 0.085) iz = max(iz, step(0.5, texture(TEXTURE, q).a) * (1.0 - float(i) * 0.09));
	}
	vec3 izr = mix(vec3(0.010, 0.030, 0.026), vec3(0.02, 0.15, 0.11), step(0.12, n2(u * vec2(30.0, 9.0), s + 3.0)));
	COLOR = vec4(mix(izr, r, ba) * vc.rgb, max(ba, iz * 0.92) * vc.a);
}
