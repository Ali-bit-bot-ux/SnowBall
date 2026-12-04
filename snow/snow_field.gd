class_name SnowField
extends Node3D
## ЗАГЛУШКА: ровный круглый слой снега. Симуляцию делает A, имена функций не меняются.
## Все точки (pos) и высоты ЛОКАЛЬНЫЕ, относительно шара (узел Globe).
## Поэтому наклон шара на них не влияет.

const RADIUS := 5.0
const MAX_TILT_DEGREES := 25.0
const STUB_DEPTH := 0.5

var _tilt := Vector2.ZERO


## Вызывает Globe при загрузке уровня. Читает группы "snow_wall" и "pit".
func setup(_level: Node3D) -> void:
	_tilt = Vector2.ZERO


## Вызывает Globe. Каждая ось от -1 до 1.
func set_tilt(tilt: Vector2) -> void:
	_tilt = tilt.clamp(-Vector2.ONE, Vector2.ONE)


## Вызывает Globe. power от 0 до 1.
func shake(_power: float) -> void:
	pass


## Замораживает снег вокруг точки. Вызывает B, он же считает заряды.
func freeze(_pos: Vector3, _radius: float) -> void:
	pass


## Высота поверхности снега (y) в точке.
func get_height(_pos: Vector3) -> float:
	return STUB_DEPTH


## Толщина снега в точке. За краем площадки ноль.
func get_depth(pos: Vector3) -> float:
	return STUB_DEPTH if is_inside(pos) else 0.0


func is_frozen(_pos: Vector3) -> bool:
	return false


func is_inside(pos: Vector3) -> bool:
	return Vector2(pos.x, pos.z).length() <= RADIUS


## Точка на снегу под точкой экрана. Если там нет снега, вернёт Vector3.INF.
func screen_to_snow(screen_pos: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3.INF
	var to_local_space := global_transform.affine_inverse()
	var origin := to_local_space * camera.project_ray_origin(screen_pos)
	var direction := to_local_space.basis * camera.project_ray_normal(screen_pos)
	var hit: Variant = Plane(Vector3.UP, STUB_DEPTH).intersects_ray(origin, direction)
	if hit == null or not is_inside(hit):
		return Vector3.INF
	return hit
