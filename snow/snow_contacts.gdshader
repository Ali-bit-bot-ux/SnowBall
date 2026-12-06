shader_type spatial;
// Мягкая контактная тень у подножия построек на снегу. Один MultiMesh, один вызов отрисовки.
// Плоский квадрат ложится на высоту снега рядом с постройкой (читаем ту же текстуру, что и снег).
// INSTANCE_CUSTOM: xy точка замера высоты (локально), zw доля внутренней коробки в квадрате.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D surface_tex : filter_nearest;
uniform int grid_size = 48;
uniform float radius = 5.0;
uniform vec3 tint : source_color = vec3(0.55, 0.62, 0.78);
uniform float strength = 0.25;
uniform float lift = 0.03;

varying vec2 v_uv;
varying vec2 v_inner;

float height_at(vec2 xz) {
	float cell = 2.0 * radius / float(grid_size);
	vec2 f = (xz + vec2(radius)) / cell - 0.5;
	vec2 c = floor(f);
	vec2 d = f - c;
	ivec2 p = ivec2(c);
	ivec2 hi = ivec2(grid_size - 1);
	float a = texelFetch(surface_tex, clamp(p, ivec2(0), hi), 0).r;
	float b = texelFetch(surface_tex, clamp(p + ivec2(1, 0), ivec2(0), hi), 0).r;
	float e = texelFetch(surface_tex, clamp(p + ivec2(0, 1), ivec2(0), hi), 0).r;
	float g = texelFetch(surface_tex, clamp(p + ivec2(1, 1), ivec2(0), hi), 0).r;
	return mix(mix(a, b, d.x), mix(e, g, d.x), d.y);
}

void vertex() {
	v_uv = UV * 2.0 - 1.0;
	v_inner = INSTANCE_CUSTOM.zw;
	VERTEX.y = height_at(INSTANCE_CUSTOM.xy) + lift;
}

void fragment() {
	vec2 q = max(abs(v_uv) - v_inner, vec2(0.0)) / max(vec2(1.0) - v_inner, vec2(0.001));
	float d = clamp(length(q), 0.0, 1.0);
	float a = (1.0 - smoothstep(0.0, 1.0, d));
	ALBEDO = tint;
	ALPHA = a * a * strength;
}
