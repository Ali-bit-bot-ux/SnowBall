shader_type spatial;
// Игрушечный материал героев: матовый цвет и тёмный край (rim),
// чтобы силуэт читался на белом снегу и в буране. Без новых источников света.

uniform vec3 color : source_color = vec3(1.0);
uniform float roughness_value : hint_range(0.0, 1.0) = 0.75;
uniform float rim_dark : hint_range(0.0, 1.0) = 0.55; // насколько темнеет край
uniform float rim_power = 2.4; // чем больше, тем тоньше тёмный край
uniform vec3 back_light : source_color = vec3(1.0, 0.85, 0.6); // тёплый контровой свет без нового источника
uniform float back_light_strength : hint_range(0.0, 1.0) = 0.3;

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	ALBEDO = color * (1.0 - rim_dark * edge);
	ROUGHNESS = roughness_value;
	SPECULAR = 0.3;
	EMISSION = back_light * back_light_strength * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
}
