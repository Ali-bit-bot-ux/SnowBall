class_name Globe
extends Node3D
## Шар. Всё, что внутри (снег, уровень, почтальон), наклоняется вместе с ним.
## Поворачивает шар только этот скрипт.

const TILT_SMOOTHNESS := 6.0

var _target_tilt := Vector2.ZERO
var _tilt := Vector2.ZERO
var _level: Node3D

@onready var snow: SnowField = $SnowField


func _ready() -> void:
	Events.tilt_changed.connect(_on_tilt_changed)
	Events.shake_requested.connect(snow.shake)


func _process(delta: float) -> void:
	_tilt = _tilt.lerp(_target_tilt, 1.0 - exp(-TILT_SMOOTHNESS * delta))
	var max_angle := deg_to_rad(SnowField.MAX_TILT_DEGREES)
	rotation = Vector3(_tilt.y * max_angle, 0.0, -_tilt.x * max_angle)
	snow.set_tilt(_tilt)


func load_level(scene: PackedScene) -> Node3D:
	clear_level()
	_level = scene.instantiate()
	add_child(_level)
	snow.setup(_level)
	return _level


func clear_level() -> void:
	_target_tilt = Vector2.ZERO
	_tilt = Vector2.ZERO
	if _level == null:
		return
	remove_child(_level)
	_level.queue_free()
	_level = null


func _on_tilt_changed(tilt: Vector2) -> void:
	_target_tilt = tilt.clamp(-Vector2.ONE, Vector2.ONE)
