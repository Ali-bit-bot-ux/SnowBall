shader_type spatial;
// Мягкое красное свечение шахты: дешёвый аддитивный квад вместо источника света.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform vec3 glow : source_color = vec3(1.0, 0.22, 0.1);
uniform float strength : hint_range(0.0, 3.0) = 0.9;

void fragment() {
	float d = clamp(length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	float a = pow(1.0 - d, 2.2);
	ALBEDO = glow * a * strength;
}
