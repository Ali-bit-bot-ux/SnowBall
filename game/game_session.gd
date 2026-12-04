class_name GameSession
extends Node3D
## ЗАГОТОВКА для B: почтальон-капсула идёт от Start к Goal по прямой.
## Лежит внутри шара, поэтому все позиции локальные (position, не global_position).
## Функции start и stop вызывает main, их имена не меняем.

const WALK_SPEED := 1.5
const ICE_CHARGES := 3
const ICE_RADIUS := 0.8

var _snow: SnowField
var _goal := Vector3.ZERO
var _time := 0.0
var _gifts := 0
var _ice := 0
var _running := false

@onready var _postman: Node3D = $Postman


func _ready() -> void:
	Events.ice_requested.connect(_on_ice_requested)
	stop()


func start(level: Node3D, snow: SnowField) -> void:
	_snow = snow
	_goal = (level.get_node("Goal") as Node3D).position
	_postman.position = (level.get_node("Start") as Node3D).position
	_postman.visible = true
	_time = 0.0
	_gifts = 0
	_ice = ICE_CHARGES
	_running = true
	Events.warmth_changed.emit(1.0)
	Events.ice_changed.emit(_ice)
	Events.gift_collected.emit(_gifts)
	Events.postman_state_changed.emit("walk")


func stop() -> void:
	_running = false
	_postman.visible = false


func _physics_process(delta: float) -> void:
	if not _running:
		return
	_time += delta
	var target := Vector3(_goal.x, _postman.position.y, _goal.z)
	var next := _postman.position.move_toward(target, WALK_SPEED * delta)
	_postman.position = Vector3(next.x, _snow.get_height(next), next.z)
	if Vector2(next.x - _goal.x, next.z - _goal.z).is_zero_approx():
		_win()


func _win() -> void:
	_running = false
	Events.postman_state_changed.emit("win")
	Events.level_won.emit(_time, _gifts)


func _on_ice_requested(screen_pos: Vector2) -> void:
	if not _running or _ice <= 0:
		return
	var point := _snow.screen_to_snow(screen_pos)
	if point == Vector3.INF:
		return
	_snow.freeze(point, ICE_RADIUS)
	_ice -= 1
	Events.ice_changed.emit(_ice)
