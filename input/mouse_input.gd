extends Node
## ЗАГОТОВКА для B: мышь и клавиатура. Камера рук посылает те же самые сигналы.

## Какую долю высоты окна надо протянуть мышью до полного наклона.
const DRAG_SHARE := 0.35
const SHAKE_POWER := 1.0

var _dragging := false
var _drag_start := Vector2.ZERO


# _unhandled_input не срабатывает, когда игрок нажимает кнопки интерфейса.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_button(event)
	elif event is InputEventMouseMotion and _dragging:
		var reach := get_viewport().get_visible_rect().size.y * DRAG_SHARE
		var tilt: Vector2 = (event.position - _drag_start) / reach
		Events.tilt_changed.emit(tilt.clamp(-Vector2.ONE, Vector2.ONE))
	elif event is InputEventKey and event.pressed and not event.echo:
		_handle_key(event)


func _handle_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_drag_start = event.position
		if not event.pressed:
			Events.tilt_changed.emit(Vector2.ZERO)
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		Events.ice_requested.emit(event.position)


# physical_keycode: клавиша работает и в русской, и в казахской раскладке.
func _handle_key(event: InputEventKey) -> void:
	if event.physical_keycode == KEY_SPACE:
		Events.shake_requested.emit(SHAKE_POWER)
	elif event.physical_keycode == KEY_R:
		Events.restart_pressed.emit()
