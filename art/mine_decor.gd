extends Node3D
## Декор шахтёрской площади: фонарь, вагонетка, продолжение рельсов и красное свечение шахты.
## Только вид: без света и коллизий. Свечение это аддитивные квады с мягким краем.

const U := preload("res://art/park_mesh_util.gd")
const GLOW_SHADER := preload("res://art/mine_glow.gdshader")
const GROUND := 0.3
const IRON := Color(0.2, 0.24, 0.29)
const RAIL := Color(0.51, 0.59, 0.64)
const WOOD := Color(0.47, 0.31, 0.25)
const CART := Color(0.55, 0.2, 0.17)
const COAL := Color(0.08, 0.09, 0.11)
const LAMP_POS := Vector3(1.45, GROUND, -1.5)


func _ready() -> void:
	var mine := get_parent().get_node_or_null("Mine") as Node3D
	if mine == null:
		return
	_lamp()
	_rails(mine)
	_cart(mine)
	_glow(mine)


func _lamp() -> void:
	var mesh := U.merge([
		U.cylinder(0.05, 0.065, 0.06, Vector3(0, 0.03, 0), IRON),
		U.cylinder(0.018, 0.026, 0.56, Vector3(0, 0.34, 0), IRON),
		U.cylinder(0.075, 0.04, 0.05, Vector3(0, 0.64, 0), IRON),
		U.cylinder(0.0, 0.085, 0.07, Vector3(0, 0.75, 0), Color(0.88, 0.93, 0.97)),
	])
	U.multi(self, "LampPost", mesh, U.decor_material(), [Transform3D(Basis.IDENTITY, LAMP_POS)])
	var bulb := SphereMesh.new()
	bulb.radius = 0.5
	bulb.height = 1.0
	bulb.radial_segments = 8
	bulb.rings = 4
	var xf := Transform3D(Basis.from_scale(Vector3.ONE * 0.1), LAMP_POS + Vector3(0, 0.7, 0))
	U.multi(self, "LampBulb", bulb, U.glow_material(), [xf], [Color(1.0, 0.78, 0.42)])


## Продолжение рельсов за существующими: звено из двух рельсов и шпалы, повторённое четыре раза.
func _rails(mine: Node3D) -> void:
	var mesh := U.merge([
		U.box(Vector3(0.05, 0.046, 0.25), Vector3(-0.2, 0.0, 0.0), RAIL),
		U.box(Vector3(0.05, 0.046, 0.25), Vector3(0.2, 0.0, 0.0), RAIL),
		U.box(Vector3(0.6, 0.037, 0.067), Vector3(0, -0.008, 0.0), WOOD),
	])
	var xforms: Array = []
	for i in 4:
		xforms.append(mine.transform * Transform3D(Basis.IDENTITY, Vector3(0, 0.335, 1.41 + 0.25 * i)))
	U.multi(self, "Rails", mesh, U.decor_material(), xforms)


## Вагонетка с углём стоит на путях перед шахтой.
func _cart(mine: Node3D) -> void:
	var parts: Array = [
		U.box(Vector3(0.34, 0.15, 0.3), Vector3(0, 0.15, 0), CART),
		U.box(Vector3(0.36, 0.02, 0.32), Vector3(0, 0.235, 0), Color(0.82, 0.55, 0.3)), # кант
		U.box(Vector3(0.3, 0.03, 0.26), Vector3(0, 0.245, 0), COAL),
		U.box(Vector3(0.12, 0.06, 0.1), Vector3(0.03, 0.27, 0.02), COAL, Vector3(0.2, 0.5, 0.0)),
	]
	for x in [-0.11, 0.11]:
		for z in [-0.19, 0.19]:
			parts.append(U.part(_wheel(), Vector3(x, 0.07, z), IRON, Vector3(PI / 2.0, 0, 0)))
	var mesh := U.merge(parts)
	var xf := mine.transform * Transform3D(Basis.from_euler(Vector3(0, PI / 2.0, 0)), Vector3(0, 0.335, 1.02))
	U.multi(self, "Cart", mesh, U.decor_material(), [xf])


func _wheel() -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = 0.05
	m.bottom_radius = 0.05
	m.height = 0.03
	m.radial_segments = 10
	m.rings = 1
	return m


## Красное свечение: стоячий квад в проёме и плоский на снегу перед входом.
func _glow(mine: Node3D) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mat := ShaderMaterial.new()
	mat.shader = GLOW_SHADER
	var wall := Transform3D(Basis.from_scale(Vector3(1.0, 0.95, 1.0)), Vector3(0, 0.58, 0.12))
	var floor_xf := Transform3D(Basis.from_euler(Vector3(-PI / 2.0, 0, 0)) * Basis.from_scale(Vector3(2.0, 2.0, 1.0)), Vector3(0, 0.36, 0.85))
	var node := U.multi(self, "MineGlow", quad, mat, [mine.transform * wall, mine.transform * floor_xf])
	node.sorting_offset = 0.5
