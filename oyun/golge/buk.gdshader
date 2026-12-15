shader_type canvas_item;
render_mode unshaded;
// Orijinal tasi BOZMADAN, yalniz ekranda buker (turbulans efekti). Hasar alani bundan etkilenmez: tasin orta ekseni.
// Cizim rengi: r = parlaklik, g = efekt gucu, b = tohum.
uniform float t = 0.0;
uniform float ek = 0.85;       // ek corruption
float h(float n){ return fract(sin(n * 91.7) * 43758.5453); }
float n2(vec2 p, float s){           // iki yonlu gurultu: yuzun her parcasi ayri yone kayar
	vec2 i = floor(p), f = fract(p); f = f*f*(3.0-2.0*f); i.x += s;
	return mix(mix(h(i.x + i.y*57.0), h(i.x + 1.0 + i.y*57.0), f.x), mix(h(i.x + (i.y+1.0)*57.0), h(i.x + 1.0 + (i.y+1.0)*57.0), f.x), f.y) - 0.5;
}
varying vec4 vc;
float g(float x, float s){ float i = floor(x); float f = fract(x); f = f*f*(3.0-2.0*f); return mix(h(i+s), h(i+1.0+s), f) - 0.5; }
float tur(float x, float s){          // zamanla yumusakca baska sekle gecer
	float z = t * 8.0 + s; float i = floor(z); float f = smoothstep(0.45, 1.0, fract(z));
	return mix(g(x, i * 17.0 + s), g(x, (i + 1.0) * 17.0 + s), f);
}
void vertex(){ vc = COLOR; }
void fragment(){
	vec2 u = UV;
	float s = floor(vc.b * 50.0 + 0.5) * 3.0, q = vc.g;
	float uc = smoothstep(0.95, 0.15, UV.y);            // dip sabit, uc cok bukulur
	u.x += q * uc * (tur(UV.y * 2.6, s) * 0.60 + tur(UV.y * 7.0, s + 31.0) * 0.20);
	u.y += q * uc * (tur(UV.x * 5.0, s + 57.0) * 0.50 + 0.07);
	u.x = 0.5 + (u.x - 0.5) * (1.0 + q * tur(UV.y * 3.5, s + 83.0) * 0.85);
	// corruption: govde de burulur, kenarlar yirtilir, uctan parmak gibi parcalar kopar
	float ks = floor(t * 12.0) * 5.0 + s;
	u += vec2(n2(UV * vec2(3.0, 4.0), ks), n2(UV * vec2(3.0, 4.0), ks + 41.0)) * vec2(0.17, 0.12) * q * ek;
	u += vec2(n2(UV * vec2(9.0, 11.0), ks + 83.0), n2(UV * vec2(10.0, 8.0), ks + 97.0)) * vec2(0.060, 0.050) * q * ek;
	float yir = n2(vec2(UV.x * 15.0, UV.y * 3.0), ks + 151.0);
	u.y += max(yir - 0.12, 0.0) * 0.55 * uc * q * ek;
	vec4 c = texture(TEXTURE, u);
	float bant = smoothstep(0.035, 0.0, abs(n2(vec2(UV.x * 1.6, UV.y * 5.0), ks + 7.0))) * step(0.5, q);
	if (u.x < 0.0 || u.x > 1.0 || u.y < 0.0 || u.y > 1.0) c.a = 0.0;
	COLOR = vec4(c.rgb * vec3(1.0, 0.94, 0.95) * vc.r * (1.0 - 0.45 * bant), smoothstep(0.3, 0.6, c.a) * vc.a);
}
