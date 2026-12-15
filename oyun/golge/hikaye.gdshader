shader_type canvas_item;
render_mode unshaded;
// Hikaye sahnesi: 160x90 piksele oturan kenar titremesi (kaynak: hikaye/sahne.gdshader). Ustune ekran.gdshader biner.
// kes: gosterilen bolum (x, y, boy). isik: 1 acik, 0 kara; bes basamakla soner, ara ton cikmaz.
// koc > 0: koc secimi. TEXTURE aydinlik, koyu karanlik koclar; isik hunisi koc_x etrafinda gezer.
uniform sampler2D koyu : filter_nearest;
uniform float k = 0.0;
uniform float guc = 1.0;
uniform float isik = 1.0;
uniform vec3 kes = vec3(0.0, 0.0, 1.0);
uniform sampler2D levy : filter_nearest;
uniform float yuz = 0.0;        // menu: karanliktaki Levy
uniform float kizil = 0.0;
uniform float koc = 0.0;
uniform float koc_x = 25.5;
uniform vec2 BOY = vec2(160.0, 90.0);      // Magnus'un resmi oldugu gibi: 960x540
float h(float n){ return fract(sin(n * 91.7) * 43758.5453); }
float g(float x, float s){ float i = floor(x); float f = fract(x); f = f*f*(3.0-2.0*f); return mix(h(i+s), h(i+1.0+s), f) - 0.5; }
int sira(float x){ return x < 44.8 ? 0 : (x < 72.0 ? 1 : (x < 99.2 ? 2 : (x < 127.3 ? 3 : 4))); }
void fragment(){
	vec2 u = UV;
	u.x += g(u.y * 6.0, floor(k * 0.5) * 7.0) * 0.016 * guc;
	u.y += g(u.x * 5.0, floor(k * 0.5) * 5.0 + 3.0) * 0.010 * guc;
	vec2 p = floor((kes.xy + clamp(u, vec2(0.0), vec2(0.9999)) * kes.z) * BOY);
	vec2 q = (p + 0.5) / BOY;
	vec4 r = texture(TEXTURE, q);
	if (koc > 0.5){
		float yari = 7.5 + p.y * 0.20;
		float d = abs(p.x + 0.5 - koc_x) / yari;
		float v = (1.0 - d * d * 0.7) * (1.02 - p.y / 90.0 * 0.80);
		float huni = d > 1.15 ? 0.0 : (d > 1.0 ? 30.0 : (v > 0.74 ? 255.0 : (v > 0.42 ? 140.0 : (v > 0.16 ? 66.0 : 30.0)))) / 255.0;
		vec3 zemin = vec3(huni);
		bool ayni = sira(p.x) == sira(koc_x);      // yanindakinin kolu aydinlanmasin
		vec3 kisi = d <= 1.08 && ayni ? r.rgb : texture(koyu, q).rgb;
		r.rgb = mix(zemin, kisi, step(0.5, r.a));
	}
	r.rgb *= floor(clamp(isik, 0.0, 1.0) * 5.0 + 0.001) / 5.0;
	if (yuz > 0.0){
		vec2 l = (p - vec2(58.0, 22.0)) / vec2(44.0, 65.0);
		if (l.x > 0.0 && l.x < 1.0 && l.y > 0.0 && l.y < 0.62){
			vec4 c = texture(levy, (floor(l * vec2(44.0, 65.0)) + 0.5) / vec2(44.0, 65.0));
			float g = dot(c.rgb, vec3(0.33, 0.45, 0.22)) * step(0.5, c.a) * yuz * smoothstep(0.62, 0.42, l.y);
			g = g > 0.66 ? 1.0 : (g > 0.46 ? 140.0 / 255.0 : (g > 0.26 ? 66.0 / 255.0 : (g > 0.10 ? 30.0 / 255.0 : 0.0)));
			r.rgb = mix(r.rgb, vec3(g), step(0.5, c.a) * step(0.45, yuz) * step(r.r, 0.6));
		}
	}
	r.rgb = mix(r.rgb, r.rgb * vec3(1.0, 0.20, 0.17), kizil);
	COLOR = vec4(r.rgb, 1.0);
}
