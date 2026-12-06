extends Node3D
## Двор уровня 1: дома кольцом, фонари, горка, песочница, машина, баки.
## Всё повторяющееся собрано через MultiMesh. Новых источников света нет.

const SNOW := Color(0.94, 0.97, 1.0)
const CORNICE := Color(0.96, 0.93, 0.86)

var _unit_box := BoxMesh.new()
var _unit_cyl := CylinderMesh.new()
var _unit_sphere := SphereMesh.new()
var _target: Node3D = self


func _ready() -> void:
	_unit_box.size = Vector3.ONE
	_unit_cyl.top_radius = 0.5
	_unit_cyl.bottom_radius = 0.5
	_unit_cyl.height = 1.0
	_unit_cyl.radial_segments = 16
	_unit_cyl.rings = 1
	_unit_sphere.radius = 0.5
	_unit_sphere.height = 1.0
	_unit_sphere.radial_segments = 14
	_unit_sphere.rings = 7

	var roofs: Array[Transform3D] = []
	var cornices: Array[Transform3D] = []
	var warm: Array[Transform3D] = []
	var cool: Array[Transform3D] = []
	for house: MeshInstance3D in $Houses.get_children():
		_house_parts(house.transform, (house.mesh as BoxMesh).size, true, roofs, cornices, warm, cool)
	# Старые дома: только толстая шапка снега и карниз (окна у них свои).
	for block_name in ["WestBlock", "MiddleBlock", "EastBlock"]:
		var block := get_parent().get_node_or_null(block_name) as Node3D
		if block == null:
			continue
		var body := block.get_node_or_null("Structure") as MeshInstance3D
		if body == null:
			continue
		_house_parts(block.transform * body.transform, (body.mesh as BoxMesh).size, false, roofs, cornices, warm, cool)

	_multi(_unit_cyl, _mat(SNOW, 0.95), roofs)
	_multi(_unit_box, _mat(CORNICE), cornices)
	_multi(_unit_box, _glow(Color(1.0, 0.82, 0.48), Color(1.0, 0.6, 0.25), 0.9), warm)
	_multi(_unit_box, _mat(Color(0.2, 0.28, 0.4), 0.5), cool)

	# Снег лежит слоем около 0.3: мелкие предметы ставим на него.
	var props := Node3D.new()
	props.position.y = 0.27
	add_child(props)
	_target = props
	_lamps()
	_footpath()
	_slide()
	_sandbox()
	_car()
	_bins()
	_target = self
	_firs()


func _house_parts(xf: Transform3D, size: Vector3, windows: bool, roofs: Array[Transform3D],
		cornices: Array[Transform3D], warm: Array[Transform3D], cool: Array[Transform3D]) -> void:
	var half := size * 0.5
	var thick := 0.34
	# Шапка: эллиптический цилиндр вдоль длинной стороны, края скруглены.
	roofs.append(xf * Transform3D(Basis(Vector3(0, thick, 0), Vector3(-size.x - 0.04, 0, 0), Vector3(0, 0, size.z + 0.22)),
			Vector3(0, half.y + thick * 0.22, 0)))
	cornices.append(xf * Transform3D(Basis.from_scale(Vector3(size.x + 0.1, 0.09, size.z + 0.12)),
			Vector3(0, half.y - 0.1, 0)))
	if not windows:
		return
	var cols := maxi(2, int(round(size.x / 0.55)))
	var rows := maxi(2, int(round((size.y - 0.4) / 0.5)))
	var step := size.x / float(cols)
	for r in rows:
		for c in cols:
			if r == 0 and c == cols / 2:
				continue
			var pos := Vector3(-half.x + step * (c + 0.5), -half.y + 0.55 + r * 0.5, half.z + 0.01)
			var lit := (r * 7 + c * 3) % 5 != 0
			var t := xf * Transform3D(Basis.from_scale(Vector3(0.2, 0.27, 0.03)), pos)
			if lit:
				warm.append(t)
			else:
				cool.append(t)


func _lamps() -> void:
	var poles: Array[Transform3D] = []
	var bulbs: Array[Transform3D] = []
	for p: Vector2 in [Vector2(-1.45, -1.3), Vector2(3.05, -1.4)]:
		poles.append(Transform3D(Basis.from_scale(Vector3(0.07, 1.1, 0.07)), Vector3(p.x, 0.55, p.y)))
		poles.append(Transform3D(Basis.from_scale(Vector3(0.18, 0.06, 0.18)), Vector3(p.x, 0.07, p.y)))
		bulbs.append(Transform3D(Basis.from_scale(Vector3(0.3, 0.3, 0.3)), Vector3(p.x, 1.2, p.y)))
	_multi(_unit_cyl, _mat(Color(0.2, 0.22, 0.27)), poles)
	_multi(_unit_sphere, _glow(Color(1.0, 0.85, 0.5), Color(1.0, 0.65, 0.28), 2.2), bulbs)


func _footpath() -> void:
	var stones: Array[Transform3D] = []
	var from := Vector2(-2.15, -1.2)
	var to := Vector2(-3.6, -0.5)
	for i in 7:
		var t := i / 6.0
		var p := from.lerp(to, t) + Vector2(0, -sin(t * PI) * 0.35)
		var s := 0.34 - 0.03 * (i % 2)
		stones.append(Transform3D(Basis(Vector3.UP, i * 0.7) * Basis.from_scale(Vector3(s, 0.05, s * 0.8)), Vector3(p.x, 0.02, p.y)))
	_multi(_unit_cyl, _mat(Color(0.74, 0.78, 0.84), 0.9), stones)


func _slide() -> void:
	var red: Array[Transform3D] = []
	var blue: Array[Transform3D] = []
	var xf := Transform3D(Basis(Vector3.UP, -0.35), Vector3(1.9, 0, -1.65))
	# лестница: две стойки и площадка
	blue.append(xf * Transform3D(Basis.from_scale(Vector3(0.06, 0.8, 0.06)), Vector3(-0.12, 0.4, -0.3)))
	blue.append(xf * Transform3D(Basis.from_scale(Vector3(0.06, 0.8, 0.06)), Vector3(0.12, 0.4, -0.3)))
	# горка: наклонный жёлоб
	var slope := Basis(Vector3.RIGHT, 0.62)
	red.append(xf * Transform3D(slope * Basis.from_scale(Vector3(0.3, 0.05, 0.95)), Vector3(0, 0.42, 0.22)))
	red.append(xf * Transform3D(slope * Basis.from_scale(Vector3(0.04, 0.12, 0.95)), Vector3(-0.17, 0.46, 0.22)))
	red.append(xf * Transform3D(slope * Basis.from_scale(Vector3(0.04, 0.12, 0.95)), Vector3(0.17, 0.46, 0.22)))
	red.append(xf * Transform3D(Basis.from_scale(Vector3(0.36, 0.06, 0.3)), Vector3(0, 0.8, -0.3)))
	_multi(_unit_cyl, _mat(Color(0.35, 0.55, 0.85)), blue)
	_multi(_unit_box, _mat(Color(0.9, 0.35, 0.35)), red)
	var cap: Array[Transform3D] = [xf * Transform3D(Basis.from_scale(Vector3(0.4, 0.1, 0.34)), Vector3(0, 0.86, -0.3))]
	_multi(_unit_sphere, _mat(SNOW, 0.95), cap)


func _sandbox() -> void:
	var c := Vector3(1.95, 0, 2.0)
	var frame: Array[Transform3D] = []
	for off: Vector3 in [Vector3(0, 0, 0.42), Vector3(0, 0, -0.42)]:
		frame.append(Transform3D(Basis.from_scale(Vector3(1.0, 0.16, 0.1)), c + off + Vector3(0, 0.08, 0)))
	for off: Vector3 in [Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0)]:
		frame.append(Transform3D(Basis.from_scale(Vector3(0.1, 0.16, 0.94)), c + off + Vector3(0, 0.08, 0)))
	_multi(_unit_box, _mat(Color(0.75, 0.52, 0.34)), frame)
	var lump: Array[Transform3D] = [Transform3D(Basis.from_scale(Vector3(1.0, 0.2, 0.8)), c + Vector3(0, 0.14, 0))]
	_multi(_unit_sphere, _mat(SNOW, 0.95), lump)


func _car() -> void:
	var xf := Transform3D(Basis(Vector3.UP, 0.5), Vector3(2.75, 0, 2.85))
	var body: Array[Transform3D] = [
		xf * Transform3D(Basis.from_scale(Vector3(1.0, 0.34, 0.5)), Vector3(0, 0.22, 0)),
		xf * Transform3D(Basis.from_scale(Vector3(0.52, 0.3, 0.44)), Vector3(-0.05, 0.46, 0)),
	]
	_multi(_unit_sphere, _mat(Color(0.82, 0.3, 0.32), 0.6), body)
	var drift: Array[Transform3D] = [
		xf * Transform3D(Basis.from_scale(Vector3(1.25, 0.34, 0.8)), Vector3(0.05, 0.1, 0.04)),
		xf * Transform3D(Basis.from_scale(Vector3(0.5, 0.12, 0.4)), Vector3(-0.05, 0.6, 0)),
	]
	_multi(_unit_sphere, _mat(SNOW, 0.95), drift)


func _bins() -> void:
	var bodies: Array[Transform3D] = []
	var lids: Array[Transform3D] = []
	var xf := Transform3D(Basis(Vector3.UP, 0.4), Vector3(-3.45, 0, -1.0))
	for i in 2:
		var off := Vector3(i * 0.3 - 0.15, 0, 0)
		bodies.append(xf * Transform3D(Basis.from_scale(Vector3(0.26, 0.38, 0.3)), off + Vector3(0, 0.19, 0)))
		lids.append(xf * Transform3D(Basis.from_scale(Vector3(0.3, 0.1, 0.34)), off + Vector3(0, 0.4, 0)))
	_multi(_unit_box, _mat(Color(0.3, 0.55, 0.42)), bodies)
	_multi(_unit_cyl, _mat(Color(0.2, 0.38, 0.3)), lids)


## Ёлки: все ёлки уровня (старые узлы и новые точки) рисуются одним набором MultiMesh.
func _firs() -> void:
	var trees: Array[Node3D] = []
	for n in ["LefthandFir", "FarFir", "RightFir"]:
		var t := get_parent().get_node_or_null(n) as Node3D
		if t != null:
			trees.append(t)
	if trees.is_empty():
		return
	var extra: Array[Transform3D] = [
		Transform3D(Basis.from_scale(Vector3.ONE * 0.45), Vector3(-4.35, 0, 2.2)),
		Transform3D(Basis.from_scale(Vector3.ONE * 0.5), Vector3(4.0, 0, 2.3)),
	]
	for child in trees[0].get_children():
		var mi := child as MeshInstance3D
		if mi == null:
			continue
		var xfs: Array[Transform3D] = []
		for t in trees:
			var tm := t.get_node_or_null(NodePath(mi.name)) as Node3D
			if tm != null:
				xfs.append(t.transform * tm.transform)
		for e in extra:
			xfs.append(e * mi.transform)
		_multi(mi.mesh, null, xfs)
	for t in trees:
		t.queue_free()


func _multi(mesh: Mesh, material: Material, xfs: Array[Transform3D]) -> void:
	if xfs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if material != null:
		inst.material_override = material
	_target.add_child(inst)


func _mat(color: Color, rough := 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m


func _glow(color: Color, emit: Color, energy: float) -> StandardMaterial3D:
	var m := _mat(color)
	m.emission_enabled = true
	m.emission = emit
	m.emission_energy_multiplier = energy
	return m
