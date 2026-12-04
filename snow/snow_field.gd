class_name SnowField
extends Node3D
## ЗАГЛУШКА: ровный снег. Настоящую симуляцию делает A, имена функций не меняются.
## Найти из другого кода: get_tree().get_first_node_in_group("snow_field")

const SIZE := 10.0
const MAX_TILT_DEGREES := 25.0
const STUB_DEPTH := 0.5

var _tilt := Vector2.ZERO


func setup(_level: Node3D) -> void:
	_tilt = Vector2.ZERO


## Каждая ось от -1 до 1.
func set_tilt(tilt: Vector2) -> void:
	_tilt = tilt.clamp(-Vector2.ONE, Vector2.ONE)


func get_tilt() -> Vector2:
	return _tilt


func shake(_power: float) -> void:
	pass


func freeze(_pos: Vector3, _radius: float) -> void:
	pass


## Высота поверхности снега в мировых координатах.
func get_height(_pos: Vector3) -> float:
	return global_position.y + STUB_DEPTH


func get_depth(_pos: Vector3) -> float:
	return STUB_DEPTH


func is_frozen(_pos: Vector3) -> bool:
	return false
