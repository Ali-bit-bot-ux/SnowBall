shader_type spatial;
// Warm, matte stand wood (lighter and rougher than walnut.gdshader).

uniform vec3 dark_grain : source_color = vec3(0.34, 0.17, 0.075);
uniform vec3 light_grain : source_color = vec3(0.62, 0.38, 0.19);
varying vec3 wood_pos;

void vertex() {
	wood_pos = VERTEX;
}

void fragment() {
	float bend = sin(wood_pos.x * 2.8) * 0.16 + sin(wood_pos.z * 1.7) * 0.10;
	float grain_coord = wood_pos.y + bend;
	float band = sin(grain_coord * 74.0 + sin(wood_pos.z * 7.0) * 0.31);
	float grain = smoothstep(-0.78, 0.80, band);
	float pores = sin(grain_coord * 183.0 + wood_pos.x * 12.0) * 0.05;
	ALBEDO = mix(dark_grain, light_grain, clamp(0.25 + grain * 0.45 + pores, 0.0, 1.0));
	// Bounce light from the table keeps the underside warm instead of navy.
	EMISSION = ALBEDO * vec3(0.36, 0.26, 0.17);
	ROUGHNESS = 0.82;
	SPECULAR = 0.12;
}
