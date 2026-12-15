shader_type canvas_item;
render_mode unshaded;
// Son kat: hafif dalga, renk kaymasi, kenar kararmasi, kirmizi baski
uniform sampler2D ekran : hint_screen_texture, filter_nearest;
uniform float k = 0.0;
uniform float t = 0.0;
uniform float gerilim = 0.0;
uniform float sars = 0.0;
uniform float dalga = 1.0;      // 0: duz ekran (hikaye), 1: Levy dovusu
float h(vec2 n){ return fract(sin(dot(n, vec2(127.1, 311.7))) * 43758.5453); }
void fragment(){
	vec2 u = SCREEN_UV;
	u.x += sin(u.y * 21.0 + t * 1.3) * 0.0011 * dalga + (h(vec2(floor(u.y * 60.0), k)) - 0.5) * 0.012 * sars;
	u.y += sin(u.x * 17.0 + t * 1.1) * 0.0014 * dalga;
	float a = 0.0009 * dalga + 0.004 * sars;
	vec3 c = vec3(texture(ekran, u + vec2(a, 0)).r, texture(ekran, u).g, texture(ekran, u - vec2(a, 0)).b);
	vec2 m = SCREEN_UV - 0.5;
	c *= 1.0 - dot(m, m) * (0.75 + 0.5 * gerilim);
	c += (h(floor(SCREEN_UV * vec2(480.0, 270.0)) + k) - 0.5) * 0.022;
	c = mix(c, c * vec3(1.10, 0.90, 0.90), gerilim);
	COLOR = vec4(c, 1.0);
}
