extends Node3D
## Собирает игру из частей A, B и C и переключает меню, уровни и финал.
## Части подключаются сами, если их файл существует.

const LEVEL_PATH := "res://levels/level_%d.tscn"
const INPUT_PATH := "res://input/input_hub.tscn"
const SESSION_PATH := "res://game/game_session.tscn"
const UI_PATH := "res://ui/ui.tscn"
const ROOM_PATH := "res://art/room.tscn" # комната, стоит неподвижно
const SHELL_PATH := "res://art/globe_shell.tscn" # стекло, наклоняется с шаром

var _session: GameSession
var _level_index := 0
var _level_won := false
var _last_time := 0.0
var _last_gifts := 0
var _total_time := 0.0
var _total_gifts := 0

@onready var _globe: Globe = $Globe


func _ready() -> void:
	_add_part(ROOM_PATH, self)
	_add_part(SHELL_PATH, _globe)
	_add_part(INPUT_PATH, self)
	_session = _add_part(SESSION_PATH, _globe) as GameSession
	_add_part(UI_PATH, self)

	Events.play_pressed.connect(_on_play_pressed)
	Events.restart_pressed.connect(_on_restart_pressed)
	Events.next_pressed.connect(_on_next_pressed)
	Events.menu_pressed.connect(_open_menu)
	Events.level_won.connect(_on_level_won)
	_open_menu()


func _add_part(path: String, parent: Node) -> Node:
	if not ResourceLoader.exists(path):
		return null
	var part: Node = load(path).instantiate()
	parent.add_child(part)
	return part


func _open_menu() -> void:
	_close_level()
	_level_index = 0
	Events.menu_opened.emit()


func _close_level() -> void:
	_level_won = false
	if _session != null:
		_session.stop()
	_globe.clear_level()


func _start_level(index: int) -> void:
	_close_level()
	_level_index = index
	var level := _globe.load_level(load(LEVEL_PATH % index))
	Events.level_started.emit(index)
	if _session != null:
		_session.start(level, _globe.snow)


func _on_play_pressed() -> void:
	_total_time = 0.0
	_total_gifts = 0
	_start_level(1)


func _on_restart_pressed() -> void:
	if _level_index > 0:
		_start_level(_level_index)


func _on_level_won(time: float, gifts: int) -> void:
	_level_won = true
	_last_time = time
	_last_gifts = gifts


func _on_next_pressed() -> void:
	if not _level_won:
		return
	_total_time += _last_time
	_total_gifts += _last_gifts
	if ResourceLoader.exists(LEVEL_PATH % (_level_index + 1)):
		_start_level(_level_index + 1)
		return
	_close_level()
	_level_index = 0
	Events.game_finished.emit(_total_time, _total_gifts)
