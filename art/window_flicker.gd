extends Node
## Tiny flicker of the warm emissive window and lamp materials shared by the level houses.
## No lights are added: only the emission energy of existing materials is animated.

const STEP := 0.09
const AMPLITUDE := 0.28

@export var root_path: NodePath = ^"../Globe"

var _materials: Array[StandardMaterial3D] = []
var _base: Array[float] = []
var _clock := 0.0
var _wait := 0.0


func _ready() -> void:
	Events.level_started.connect(func(_index: int) -> void: _rescan.call_deferred())
	Events.menu_opened.connect(func() -> void: _rescan.call_deferred())
	_rescan.call_deferred()


func _rescan() -> void:
	for i in _materials.size():
		_materials[i].emission_energy_multiplier = _base[i]
	_materials.clear()
	_base.clear()
	var root := get_node_or_null(root_path)
	if root != null:
		_collect(root)
	set_process(not _materials.is_empty())


func _collect(node: Node) -> void:
	var mesh_node := node as MeshInstance3D
	if mesh_node != null:
		_add(mesh_node.material_override)
		if mesh_node.mesh != null:
			for s in mesh_node.mesh.get_surface_count():
				_add(mesh_node.get_active_material(s))
	for child in node.get_children():
		_collect(child)


func _add(material: Material) -> void:
	var m := material as StandardMaterial3D
	if m == null or not m.emission_enabled or _materials.has(m):
		return
	if m.emission.r > 0.85 and m.emission.r > m.emission.b * 1.5:
		_materials.append(m)
		_base.append(m.emission_energy_multiplier)


func _process(delta: float) -> void:
	_clock += delta
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = STEP
	for i in _materials.size():
		var t := _clock * 3.1 + float(i) * 2.3
		var wave := 0.55 * sin(t) + 0.30 * sin(t * 2.7 + 1.3) + 0.15 * sin(t * 6.1)
		_materials[i].emission_energy_multiplier = _base[i] * (1.0 + AMPLITUDE * wave)
