extends Node3D
## Декор Центрального парка: фонари, мостик к острову, скамейки и гирлянды на ёлках.
## Только вид: без света, без коллизий. Каждый вид повторов это один MultiMeshInstance3D.

const U := preload("res://art/park_mesh_util.gd")
const GROUND := 0.3 # высота снега под декором
const WOOD := Color(0.5, 0.33, 0.24)
const DARK_WOOD := Color(0.24, 0.17, 0.16)
const IRON := Color(0.2, 0.24, 0.29)
const WARM := Color(1.0, 0.78, 0.42)
const BULBS := [Color(1.0, 0.35, 0.3), Color(1.0, 0.82, 0.4), Color(0.45, 0.75, 1.0), Color(0.6, 1.0, 0.55)]
## Фонари: x, z. Вдоль дорожек, мимо маршрутов шара.
const LAMPS := [Vector2(-3.1, 0.75), Vector2(-1.25, 0.8), Vector2(1.05, 0.8), Vector2(2.85, 0.8), Vector2(3.05, -1.75), Vector2(-3.3, -1.25)]
## Скамейки: x, z, поворот.
const BENCHES := [Vector3(-2.5, 0.98, 0.0), Vector3(0.1, 0.98, 0.0), Vector3(3.0, 1.15, 0.35)]
const BRIDGE_POS := Vector3(-0.85, GROUND, 1.8)
const LAMP_SCALE := 1.25
## Кольца гирлянды в системе ёлки: высота и радиус, число лампочек.
const RINGS := [Vector3(0.6, 0.52, 9), Vector3(1.04, 0.41, 7), Vector3(1.46, 0.27, 5)]


func _ready() -> void:
	var bulbs: Array = []
	var bulb_colors: Array = []
	_lamps(bulbs, bulb_colors)
	_benches()
	_bridge()
	_garlands(bulbs, bulb_colors)
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 8
	sphere.rings = 4
	U.multi(self, "Bulbs", sphere, U.glow_material(), bulbs, bulb_colors)


func _lamps(bulbs: Array, bulb_colors: Array) -> void:
	var mesh := U.merge([
		U.cylinder(0.05, 0.065, 0.06, Vector3(0, 0.03, 0), IRON),
		U.cylinder(0.018, 0.026, 0.56, Vector3(0, 0.34, 0), IRON),
		U.cylinder(0.075, 0.04, 0.05, Vector3(0, 0.64, 0), IRON),
		U.cylinder(0.0, 0.085, 0.07, Vector3(0, 0.75, 0), Color(0.88, 0.93, 0.97)),
	])
	var xforms: Array = []
	for p: Vector2 in LAMPS:
		xforms.append(Transform3D(Basis.from_scale(Vector3.ONE * LAMP_SCALE), Vector3(p.x, GROUND, p.y)))
		bulbs.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.125), Vector3(p.x, GROUND + 0.7 * LAMP_SCALE, p.y)))
		bulb_colors.append(WARM)
	U.multi(self, "LampPosts", mesh, U.decor_material(), xforms)


func _benches() -> void:
	var mesh := U.merge([
		U.box(Vector3(0.36, 0.03, 0.13), Vector3(0, 0.17, 0), WOOD),
		U.box(Vector3(0.36, 0.13, 0.025), Vector3(0, 0.27, -0.06), WOOD, Vector3(-0.2, 0, 0)),
		U.box(Vector3(0.03, 0.17, 0.12), Vector3(-0.16, 0.085, 0), IRON),
		U.box(Vector3(0.03, 0.17, 0.12), Vector3(0.16, 0.085, 0), IRON),
		U.box(Vector3(0.36, 0.012, 0.15), Vector3(0, 0.19, -0.005), Color(0.9, 0.96, 1.0)), # шапка снега на сиденье
	])
	var xforms: Array = []
	for b: Vector3 in BENCHES:
		xforms.append(Transform3D(Basis.from_euler(Vector3(0, b.z, 0)), Vector3(b.x, GROUND, b.y)))
	U.multi(self, "Benches", mesh, U.decor_material(), xforms)


## Горбатый мостик от берега к острову. Один меш, вдоль оси Z.
func _bridge() -> void:
	var parts: Array = []
	var steps := 7
	for i in steps:
		var t := (float(i) / (steps - 1)) * 2.0 - 1.0
		var z := t * 0.4
		var y := 0.1 * (1.0 - t * t) + 0.05
		var slope := atan(0.2 * t / 0.4)
		parts.append(U.box(Vector3(0.38, 0.035, 0.125), Vector3(0, y, z), Color(0.66, 0.46, 0.32), Vector3(slope, 0, 0)))
		for side in [-1.0, 1.0]:
			parts.append(U.box(Vector3(0.03, 0.12, 0.03), Vector3(side * 0.19, y + 0.07, z), DARK_WOOD))
	for side in [-1.0, 1.0]:
		for i in steps - 1:
			var t0 := (float(i) / (steps - 1)) * 2.0 - 1.0
			var t1 := (float(i + 1) / (steps - 1)) * 2.0 - 1.0
			var a := Vector3(side * 0.19, 0.18 + 0.1 * (1.0 - t0 * t0), t0 * 0.4)
			var b := Vector3(side * 0.19, 0.18 + 0.1 * (1.0 - t1 * t1), t1 * 0.4)
			var len := a.distance_to(b)
			parts.append(U.box(Vector3(0.035, 0.03, len), (a + b) * 0.5, Color(0.88, 0.93, 0.98),
				Vector3(-asin((b.y - a.y) / len), 0, 0)))
	var node := MeshInstance3D.new()
	node.name = "Bridge"
	node.mesh = U.merge(parts)
	node.material_override = U.decor_material()
	node.position = BRIDGE_POS
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Гирлянды: тор на каждое кольцо ёлки и лампочки по кольцу. Ёлки берём из уровня.
func _garlands(bulbs: Array, bulb_colors: Array) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.93
	torus.outer_radius = 1.0
	torus.rings = 16
	torus.ring_segments = 4
	var rings: Array = []
	var ring_colors: Array = []
	var n := 0
	for fir in get_parent().get_children():
		if not (fir is Node3D and fir.name.begins_with("Fir")):
			continue
		for r: Vector3 in RINGS:
			var base := (fir as Node3D).transform * Vector3(0, r.x, 0)
			var s := (fir as Node3D).scale.x
			rings.append(Transform3D(Basis.from_scale(Vector3.ONE * r.y * s * 0.9), base))
			ring_colors.append(Color(0.92, 0.72, 0.38))
			for k in int(r.z):
				var a := TAU * (float(k) + float(n % 3) * 0.3) / r.z
				var pos := base + Vector3(cos(a), 0.0, sin(a)) * r.y * s * 0.9
				bulbs.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.05), pos))
				bulb_colors.append(BULBS[n % BULBS.size()])
				n += 1
	U.multi(self, "Garlands", torus, U.glow_material(), rings, ring_colors)
