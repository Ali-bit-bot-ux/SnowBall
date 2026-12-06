class_name SnowContacts
extends RefCounted
## Мягкие тени-«сугробики» у подножия построек. Один MultiMeshInstance3D на весь уровень.
## Берём только то, что уверенно стоит на земле: низ рядом с полом, поворот только вокруг вертикали.

const SHADER := preload("res://snow/snow_contacts.gdshader")
const MAX_BLOBS := 40
const MARGIN := 0.35 # м: на сколько тень выходит за подошву
const GROW := 1.15
const BOTTOM_MIN := -0.25
const BOTTOM_MAX := 0.3
const MAX_FOOTPRINT := 3.0
const MIN_FOOTPRINT := 0.12
const MIN_HEIGHT := 0.25
const UP_DOT := 0.99
const NODE_NAME := "Contacts"


## Пересобирает тени для уровня. snow: узел SnowField (система координат снега).
static func rebuild(snow: Node3D, level: Node3D, surface_tex: Texture2D, grid_size: int, radius: float) -> int:
	var old := snow.get_node_or_null(NODE_NAME)
	if old != null:
		snow.remove_child(old)
		old.queue_free()
	var feet := _collect(snow, level)
	if feet.is_empty():
		return 0
	var mesh := QuadMesh.new()
	mesh.orientation = PlaneMesh.FACE_Y
	mesh.size = Vector2.ONE
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("surface_tex", surface_tex)
	mat.set_shader_parameter("grid_size", grid_size)
	mat.set_shader_parameter("radius", radius)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = mesh
	multi.instance_count = feet.size()
	for i in feet.size():
		var f: Dictionary = feet[i]
		var half: Vector2 = f["half"] * GROW
		var full := half + Vector2(MARGIN, MARGIN)
		var basis := Basis(Vector3.UP, f["yaw"]).scaled_local(Vector3(full.x * 2.0, 1.0, full.y * 2.0))
		var center: Vector3 = f["center"]
		multi.set_instance_transform(i, Transform3D(basis, Vector3(center.x, 0.0, center.z)))
		var sample := _sample_point(center, half.length() + 0.25, radius)
		multi.set_instance_custom_data(i, Color(sample.x, sample.y, half.x / full.x, half.y / full.y))
	var node := MultiMeshInstance3D.new()
	node.name = NODE_NAME
	node.multimesh = multi
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-radius, -1.5, -radius), Vector3(radius * 2.0, 5.5, radius * 2.0))
	snow.add_child(node)
	return feet.size()


## Точка рядом с постройкой, снаружи подошвы, в сторону центра шара: там сидит снег, а не стена.
static func _sample_point(center: Vector3, dist: float, radius: float) -> Vector2:
	var flat := Vector2(center.x, center.z)
	var dir := (-flat).normalized() if flat.length() > 0.01 else Vector2.RIGHT
	var p := flat + dir * dist
	return p.limit_length(radius - 0.3)


static func _collect(snow: Node3D, level: Node3D) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var to_snow := snow.global_transform.affine_inverse()
	var tree := snow.get_tree()
	var walls: Array[Node] = tree.get_nodes_in_group("snow_wall")
	# Сначала стены (дома): они задают, где остальное уже закрыто.
	for node in walls:
		_try_add(node, level, to_snow, result, true)
	for node in _meshes(level):
		if node.is_in_group("snow_wall") or node.is_in_group("pit"):
			continue
		_try_add(node, level, to_snow, result, false)
		if result.size() >= MAX_BLOBS:
			break
	return result


static func _meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var m := n as MeshInstance3D
		if m != null and m.mesh != null and m.is_visible_in_tree():
			out.append(m)
	return out


static func _try_add(node: Node, level: Node3D, to_snow: Transform3D, out: Array[Dictionary], is_wall: bool) -> void:
	var mi := node as MeshInstance3D
	if mi == null or mi.mesh == null or not level.is_ancestor_of(mi) or out.size() >= MAX_BLOBS:
		return
	var t := to_snow * mi.global_transform
	if t.basis.y.normalized().dot(Vector3.UP) < UP_DOT:
		return
	var bx := t.basis.x
	var bz := t.basis.z
	if absf(bx.normalized().dot(Vector3.UP)) > 0.05 or absf(bz.normalized().dot(Vector3.UP)) > 0.05:
		return
	var aabb := mi.mesh.get_aabb()
	var size_x := aabb.size.x * bx.length()
	var size_z := aabb.size.z * bz.length()
	var size_y := aabb.size.y * t.basis.y.length()
	var center := t * aabb.get_center()
	var bottom := center.y - size_y * 0.5
	if bottom < BOTTOM_MIN or bottom > BOTTOM_MAX or size_y < MIN_HEIGHT:
		return
	if maxf(size_x, size_z) > MAX_FOOTPRINT and not is_wall:
		return
	if minf(size_x, size_z) < MIN_FOOTPRINT:
		return
	var yaw := atan2(-bx.z, bx.x)
	# Не дублируем: центр внутри уже взятой коробки (цоколь у дома и т. п.).
	for f: Dictionary in out:
		if _inside(f, center):
			return
	out.append({"center": center, "half": Vector2(size_x, size_z) * 0.5, "yaw": yaw})


static func _inside(f: Dictionary, p: Vector3) -> bool:
	var c: Vector3 = f["center"]
	var h: Vector2 = f["half"]
	var d := Vector2(p.x - c.x, p.z - c.z).rotated(f["yaw"])
	return absf(d.x) <= h.x + 0.2 and absf(d.y) <= h.y + 0.2
