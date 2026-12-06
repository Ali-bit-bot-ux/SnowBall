shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;

uniform bool simple_glass = false;

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 view = normalize(VIEW);
	float facing = clamp(dot(n, view), 0.0, 1.0);
	if (simple_glass) {
		float edge = 1.0 - facing;
		float rim = edge * edge;
		vec2 hd = n.xy - vec2(-0.44, 0.60);
		ALBEDO = vec3(0.70, 0.84, 0.95);
		ALPHA = rim * rim * 0.50 + exp(-dot(hd, hd) * 22.0) * 0.20;
	} else {
		float edge = 1.0 - facing;
		// Thin light fresnel edge; the middle of the dome stays almost clear.
		float rim = pow(edge, 3.4);
		float line = pow(edge, 14.0);
		// Highlight stays upper left on screen (view space): soft body plus a short bright streak.
		vec2 d = n.xy - vec2(-0.44, 0.60);
		float soft = exp(-dot(d, d) * 14.0);
		vec2 s = vec2(dot(d, vec2(0.80, 0.60)), dot(d, vec2(-0.60, 0.80)));
		float streak = exp(-(s.x * s.x) * 140.0 - (s.y * s.y) * 9.0);
		// Cold fill on the left, warm key on the right edge.
		float warm_side = smoothstep(0.05, 0.75, n.x);
		float cold_side = smoothstep(-0.05, -0.75, n.x);
		vec3 tint = mix(vec3(0.84, 0.93, 1.0), vec3(1.0, 0.86, 0.64), warm_side);
		ALBEDO = mix(tint, vec3(1.0), clamp(line + soft * 0.6 + streak, 0.0, 1.0));
		ALPHA = 0.003 + rim * (0.16 + cold_side * 0.08) + line * 0.30 + soft * 0.14 + streak * 0.40;
	}
}
