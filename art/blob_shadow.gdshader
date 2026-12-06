shader_type spatial;
// Мягкое пятно тени под героем. Работает и когда настоящие тени выключены.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 tint : source_color = vec3(0.10, 0.13, 0.24);
uniform float strength : hint_range(0.0, 1.0) = 0.42;

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	ALBEDO = tint;
	ALPHA = strength * (1.0 - smoothstep(0.25, 1.0, r));
}
