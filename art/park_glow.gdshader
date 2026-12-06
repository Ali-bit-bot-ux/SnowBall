shader_type spatial;
// Светящиеся огоньки парка и площади: цвет берётся из экземпляра MultiMesh, света не добавляет.
render_mode unshaded, cull_back;

uniform float gain : hint_range(0.0, 3.0) = 1.15;

void fragment() {
	ALBEDO = COLOR.rgb * gain;
}
