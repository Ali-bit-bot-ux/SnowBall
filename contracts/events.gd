extends Node
## Общие сигналы игры (autoload "Events"). Менять только втроём.

# Управление, посылает B
@warning_ignore("unused_signal")
signal tilt_changed(tilt: Vector2)
@warning_ignore("unused_signal")
signal shake_requested(power: float) # 0..1
@warning_ignore("unused_signal")
signal ice_requested(screen_pos: Vector2)
@warning_ignore("unused_signal")
signal camera_status(status: String) # "ok", "no_hands", "denied"

# Игра, посылает B
@warning_ignore("unused_signal")
signal level_started(index: int)
@warning_ignore("unused_signal")
signal level_won(time: float, gifts: int)
@warning_ignore("unused_signal")
signal level_lost(reason: String) # "fall", "buried", "frozen"
@warning_ignore("unused_signal")
signal warmth_changed(value: float) # 0..1
@warning_ignore("unused_signal")
signal ice_changed(charges: int)
@warning_ignore("unused_signal")
signal gift_collected(total: int)
@warning_ignore("unused_signal")
signal postman_state_changed(state: String) # имя анимации
