extends Node3D
## Собирает игру из частей A, B и C и переключает меню, уровни и финал.
## Части подключаются сами, если их файл существует.

const LEVEL_PATH := "res://levels/level_%d.tscn"
const INPUT_PATH := "res://input/input_hub.tscn"
const SESSION_PATH := "res://game/game_session.tscn"
const UI_PATH := "res://ui/ui.tscn"
const ROOM_PATH := "res://art/room.tscn" # комната, стоит неподвижно
const SHELL_PATH := "res://art/globe_shell.tscn" # стекло, наклоняется с шаром
const ENEMIES_PATH := "res://enemies/enemies.tscn" # мыши и король, внутри шара

var _session: GameSession
var _enemies: Enemies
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
	_enemies = _add_part(ENEMIES_PATH, _globe) as Enemies
	if _enemies != null:
		_enemies.hero_hold_changed.connect(_on_hero_hold_changed)
	_add_part(UI_PATH, self)

	Events.play_pressed.connect(_on_play_pressed)
	Events.restart_pressed.connect(_on_restart_pressed)
	Events.next_pressed.connect(_on_next_pressed)
	Events.menu_pressed.connect(_open_menu)
	Events.level_won.connect(_on_level_won)
	Events.level_lost.connect(_on_level_lost)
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
	if _enemies != null:
		_enemies.stop()
	if _session != null:
		_session.stop()
		_session.set_physics_process(true) # мог остаться остановленным (поймали, страшно)
	_globe.clear_level()


func _start_level(index: int) -> void:
	_close_level()
	_level_index = index
	var level := _globe.load_level(load(_level_path(index)))
	Events.level_started.emit(index)
	if _session != null:
		_session.set_physics_process(true)
		_session.start(level, _globe.snow)
		if _enemies != null:
			_enemies.start(level, _globe.snow, _session.get_node_or_null("Postman") as Node3D)


## Демо для показа (можно удалить): адрес ?demo=mice или ?demo=king, на компьютере -- --demo=mice.
func _level_path(index: int) -> String:
	var args := String(JavaScriptBridge.eval("location.search")) if OS.has_feature("web") else " ".join(OS.get_cmdline_user_args())
	for demo in ["mice", "king"]:
		if index == 1 and args.contains("demo=" + demo):
			return "res://enemies/demo_%s.tscn" % demo
	return LEVEL_PATH % index


func _on_hero_hold_changed(hold: bool) -> void:
	if _session == null:
		return
	_session.set_physics_process(not hold) # король жив и герой у цели: он боится и стоит
	Events.postman_state_changed.emit("scared" if hold else "walk")


func _on_level_lost(reason: String) -> void:
	if reason == "caught" and _session != null:
		_session.set_physics_process(false)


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
