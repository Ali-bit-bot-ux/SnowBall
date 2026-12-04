extends CanvasLayer
## ЗАГОТОВКА для C: простые экраны. Внешний вид меняй как угодно,
## главное, чтобы кнопки посылали те же сигналы.

const LOSE_TEXTS := {
	"fall": "Почтальон упал",
	"buried": "Почтальона засыпало",
	"frozen": "Почтальон замёрз",
}

@onready var _panel: Control = $Panel
@onready var _title: Label = $Panel/Box/Title
@onready var _play: Button = $Panel/Box/Play
@onready var _next: Button = $Panel/Box/Next
@onready var _restart: Button = $Panel/Box/Restart
@onready var _menu: Button = $Panel/Box/Menu
@onready var _hint: Label = $Hint


func _ready() -> void:
	_play.pressed.connect(Events.play_pressed.emit)
	_next.pressed.connect(Events.next_pressed.emit)
	_restart.pressed.connect(Events.restart_pressed.emit)
	_menu.pressed.connect(Events.menu_pressed.emit)

	Events.menu_opened.connect(_on_menu_opened)
	Events.level_started.connect(_on_level_started)
	Events.level_won.connect(_on_level_won)
	Events.level_lost.connect(_on_level_lost)
	Events.game_finished.connect(_on_game_finished)


func _show_panel(text: String, buttons: Array[Button]) -> void:
	_title.text = text
	for button: Button in [_play, _next, _restart, _menu]:
		button.visible = button in buttons
	_panel.visible = true
	_hint.visible = false


func _on_menu_opened() -> void:
	_show_panel("SnowBall", [_play])


func _on_level_started(index: int) -> void:
	_panel.visible = false
	_hint.text = "Уровень %d. Тяни мышью, чтобы наклонить шар" % index
	_hint.visible = true


func _on_level_won(time: float, gifts: int) -> void:
	_show_panel("Дошёл! Время: %.1f, подарки: %d" % [time, gifts], [_next, _restart, _menu])


func _on_level_lost(reason: String) -> void:
	_show_panel(LOSE_TEXTS.get(reason, "Не получилось"), [_restart, _menu])


func _on_game_finished(total_time: float, total_gifts: int) -> void:
	_show_panel("Ёлка горит! Время: %.1f, подарки: %d" % [total_time, total_gifts], [_play, _menu])
