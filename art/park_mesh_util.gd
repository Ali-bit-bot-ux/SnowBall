class_name ParkMeshUtil
extends RefCounted
## Склейка простых форм в один меш с цветом вершин и общий материал декора.
## Одна склеенная модель, размноженная через MultiMesh, стоит один вызов отрисовки.

const GLOW_SHADER := preload("res://art/park_glow.gdshader")


## Одна деталь: форма (Mesh), положение и цвет.
static func part(mesh: Mesh, pos: Vector3, color: Color, rot := Vector3.ZERO) -> Dictionary:
	return {"mesh": mesh, "xf": Transform3D(Basis.from_euler(rot), pos), "color": color}


static func box(size: Vector3, pos: Vector3, color: Color, rot := Vector3.ZERO) -> Dictionary:
	var m := BoxMesh.new()
	m.size = size
	return part(m, pos, color, rot)


static func cylinder(top: float, bottom: float, height: float, pos: Vector3, color: Color, segments := 8) -> Dictionary:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = segments
	m.rings = 1
	return part(m, pos, color)


static func sphere(radius: float, pos: Vector3, color: Color) -> Dictionary:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 8
	m.rings = 4
	return part(m, pos, color)


## Склеивает детали в один ArrayMesh.
static func merge(parts: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for p in parts:
		var arrays: Array = (p["mesh"] as Mesh).surface_get_arrays(0)
		var xf: Transform3D = p["xf"]
		var base := verts.size()
		var src_v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var src_n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in src_v.size():
			verts.append(xf * src_v[i])
			norms.append((xf.basis * src_n[i]).normalized())
			cols.append(p["color"])
		for i in arrays[Mesh.ARRAY_INDEX]:
			idx.append(base + i)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## Матовый материал декора: цвет берётся из вершин.
static func decor_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.82
	return mat


static func glow_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GLOW_SHADER
	return mat


## Набор повторов одной модели: один узел, один вызов отрисовки.
static func multi(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, xforms: Array, colors: Array = []) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not colors.is_empty()
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		if mm.use_colors:
			mm.set_instance_color(i, colors[i])
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node
