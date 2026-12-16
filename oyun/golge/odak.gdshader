shader_type canvas_item;
// Concentrate (Miraz): kutu ve rakibin yuzu bulanir, yana kayar
uniform sampler2D ekran : hint_screen_texture, filter_linear;
uniform float g = 0.0;      // 0..1
uniform float t = 0.0;
void fragment() {
	vec2 p = SCREEN_PIXEL_SIZE * (2.0 + 5.0 * g);
	vec2 k = vec2(sin(t * 9.0), cos(t * 7.0)) * SCREEN_PIXEL_SIZE * 2.0 * g;
	vec4 c = vec4(0.0);
	c += texture(ekran, SCREEN_UV + k) * 0.2;
	c += texture(ekran, SCREEN_UV + k + vec2(p.x, 0.0)) * 0.16;
	c += texture(ekran, SCREEN_UV + k - vec2(p.x, 0.0)) * 0.16;
	c += texture(ekran, SCREEN_UV + k + vec2(p.x * 2.0, 0.0)) * 0.1;
	c += texture(ekran, SCREEN_UV + k - vec2(p.x * 2.0, 0.0)) * 0.1;
	c += texture(ekran, SCREEN_UV + k + vec2(0.0, p.y)) * 0.14;
	c += texture(ekran, SCREEN_UV + k - vec2(0.0, p.y)) * 0.14;
	COLOR = vec4(c.rgb, g);
}
