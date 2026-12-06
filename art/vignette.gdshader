shader_type canvas_item;
render_mode unshaded;

uniform float strength : hint_range(0.0, 1.0) = 0.42;
uniform vec3 tint : source_color = vec3(0.02, 0.025, 0.05);

void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(1.0, 0.82);
	float v = smoothstep(0.34, 0.80, length(p));
	COLOR = vec4(tint, v * v * strength);
}
