extends CanvasLayer

const LOSE_TEXTS := {
	"fall": "LOSE_FALL",
	"buried": "LOSE_BURIED",
	"caught": "LOSE_CAUGHT",
}
const HAND_INPUT := preload("res://input/hand_input.gd")
const LOCALES := ["ru", "en", "kk"]
const DISTRICTS := ["DIST_YARD", "DIST_PARK", "DIST_MINE"]
const HINTS := [
	"HINT_YARD",
	"HINT_PARK",
	"HINT_MINE",
]
const DISTRICT_TIPS := [
	"TIP_YARD",
	"TIP_PARK",
	"TIP_MINE",
]
const LOSS_TIPS := {
	"fall": "TIP_FALL",
	"buried": "TIP_BURIED",
	"caught": "TIP_CAUGHT",
}

var _audio_settings: GameAudio
var _score := DistrictScore.new()
var _district := 1
var _front_menu := false
var _touch := false
var _camera_state := "off"
var _playing := false
@onready var _panel: Control = $Panel
@onready var _box: VBoxContainer = $Panel/Box
@onready var _title: Label = $Panel/Box/Title
@onready var _menu_glow: TextureRect = $Panel/MenuGlow
@onready var _menu_copy: Label = $Panel/Box/MenuCopy
@onready var _play: Button = $Panel/Box/Play
@onready var _next: Button = $Panel/Box/Next
@onready var _restart: Button = $Panel/Box/Restart
@onready var _menu: Button = $Panel/Box/Menu
@onready var _map_button: Button = $Panel/Box/MapButton
@onready var _map_overlay: ColorRect = $MapOverlay
@onready var _map_back: Button = $MapOverlay/Back
@onready var _hint_card: Panel = $HintCard
@onready var _hint: Label = $HintCard/Hint
@onready var _district_title: Label = $DistrictTitle
@onready var _progress: Label = $Progress
@onready var _travel_title: Label = $TravelTitle
@onready var _result_shade: ColorRect = $ResultShade
@onready var _controls: Label = $Controls
@onready var _sound_button: Button = $SoundButton
@onready var _language: OptionButton = $Language
@onready var _gestures: Button = $Gestures
@onready var _shake_button: Button = $ShakeButton
@onready var _result_card: Panel = $Panel/ResultCard
@onready var _result_time: Label = $Panel/Box/ResultTime
@onready var _result_tip: Label = $Panel/Box/ResultTip
@onready var _result_score: Label = $Panel/Box/ResultScore
@onready var _snow: SnowField = get_parent().get_node("Globe/SnowField")
@onready var _session: GameSession = get_parent().get_node_or_null("Globe/GameSession") as GameSession


func _ready() -> void:
	_score.load_records()
	_gestures.visible = OS.has_feature("web")
	_gestures.pressed.connect(func() -> void:
		var enable := _camera_state in ["off", "denied"]
		_camera_state = "waiting" if enable else "off"
		_update_gesture_button()
		Events.camera_toggled.emit(enable))
	Events.camera_status.connect(func(status: String) -> void:
		_camera_state = status
		_update_gesture_button())
	var settings := ConfigFile.new()
	settings.load("user://language.cfg")
	var index := LOCALES.find(str(settings.get_value("language", "locale", "ru")))
	_language.item_selected.connect(func(item: int) -> void: _set_locale(LOCALES[item]))
	_set_locale(LOCALES[maxi(index, 0)])
	_touch = DisplayServer.is_touchscreen_available()
	if OS.has_feature("web"):
		_touch = _touch or bool(JavaScriptBridge.eval("navigator.maxTouchPoints > 0"))
	_shake_button.pressed.connect(func() -> void: Events.shake_requested.emit(1.0))
	_play.pressed.connect(Events.play_pressed.emit)
	_next.pressed.connect(Events.next_pressed.emit)
	_restart.pressed.connect(Events.restart_pressed.emit)
	_menu.pressed.connect(Events.menu_pressed.emit)
	_map_button.pressed.connect(_toggle_map.bind(true))
	_map_back.pressed.connect(_toggle_map.bind(false))

	Events.menu_opened.connect(_on_menu_opened)
	Events.district_travel_started.connect(_on_district_travel_started)
	Events.level_started.connect(_on_level_started)
	Events.level_won.connect(_on_level_won)
	Events.level_lost.connect(_on_level_lost)
	Events.game_finished.connect(_on_game_finished)
	Events.king_buried.connect(_on_king_buried)
	Events.tilt_changed.connect(func(tilt: Vector2) -> void:
		if tilt.length_squared() >= 0.04:
			_hint_card.hide())
	Events.ice_requested.connect(func(_pos: Vector2) -> void: _hint_card.hide())
	var globe: Globe = get_parent().get_node("Globe")
	globe.shake_accepted.connect(_hint_card.hide)
	get_viewport().size_changed.connect(_layout)
	_box.resized.connect(_layout_result_card)
	_box.resized.connect(_reposition_menu)
	_menu.item_rect_changed.connect(_layout_result_card)
	_map_button.item_rect_changed.connect(_reposition_menu)
	_layout()


func configure_audio(sound: GameAudio) -> void:
	_audio_settings = sound
	for button in [_play, _next, _restart, _menu, _map_button, _map_back]:
		button.pressed.connect(sound.play_click)
	_sound_button.text = _sound_text(sound.is_enabled())
	_sound_button.pressed.connect(func() -> void:
		sound.toggle_sound()
		_sound_button.text = _sound_text(sound.is_enabled()))


func _sound_text(enabled: bool) -> String:
	return tr("SOUND_ON") if enabled else tr("SOUND_OFF")


func _show_panel(text: String, buttons: Array[Button], front_menu := false, time := 0.0, tip := "", score := {}) -> void:
	_playing = false
	_front_menu = front_menu
	_language.visible = front_menu
	_gestures.visible = OS.has_feature("web")
	_update_gesture_button()
	_title.text = text
	_menu_copy.visible = front_menu
	_result_card.visible = not front_menu
	_menu_glow.visible = front_menu
	_result_time.visible = not front_menu
	_result_tip.visible = not front_menu
	_result_time.text = tr("TIME_FMT") % time
	_result_tip.text = tr("TIP_FMT") % tr(tip)
	_result_score.visible = not score.is_empty()
	if not score.is_empty():
		var best: Dictionary = score["best"]
		_result_score.text = _translated_lines("SCORE_FMT") % [
			_star_text(score["stars"]), score["loss"] * 100.0, _star_text(best["stars"]), best["seconds"],
		]
	for button: Button in [_play, _next, _restart, _menu, _map_button]:
		button.visible = button in buttons
	_map_overlay.hide()
	_result_shade.visible = not front_menu
	_panel.visible = true
	_hint_card.hide()
	_district_title.hide()
	_progress.hide()
	_travel_title.hide()
	_controls.hide()
	_layout()
	_layout_result_card.call_deferred()
	buttons.front().grab_focus()


func _on_menu_opened() -> void:
	_show_panel(_translated_lines("MENU_TITLE"), [_play, _map_button], true)


func _on_district_travel_started(from: int, destination: int) -> void:
	_playing = false
	_shake_button.hide()
	_language.hide()
	_gestures.visible = OS.has_feature("web")
	_panel.hide()
	_result_shade.hide()
	_map_overlay.hide()
	_hint_card.hide()
	_district_title.hide()
	_progress.hide()
	_controls.hide()
	var title := _district_name(destination)
	if from > 0:
		title = "%s  →  %s" % [_district_name(from), title]
	_travel_title.text = title
	_travel_title.show()


func _toggle_map(show_map: bool) -> void:
	_panel.visible = not show_map
	_map_overlay.visible = show_map
	_language.visible = _front_menu and not show_map
	_gestures.visible = OS.has_feature("web") and not show_map
	_update_gesture_button()
	if show_map:
		_map_back.grab_focus()
	else:
		_map_button.grab_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not _touch:
		_touch = true
		_hint.text = _translated_lines(_hint_key(_district))
		_layout()


func _unhandled_input(event: InputEvent) -> void:
	if _map_overlay.visible and event.is_action_pressed("ui_cancel"):
		_toggle_map(false)
		get_viewport().set_input_as_handled()


## Во сколько раз окно меньше виртуальной сцены 1280x720. На телефоне это около 0.3-0.5.
func _scale() -> float:
	var frame := get_viewport().get_visible_rect().size
	var window := Vector2(get_window().size)
	if frame.x <= 0.0 or window.x <= 0.0:
		return 1.0
	return clampf(window.x / frame.x, 0.2, 4.0)


## Размер в виртуальных единицах, который на экране займёт css пикселей.
func _px(css: float) -> float:
	return css / _scale()


func _layout() -> void:
	var frame := get_viewport().get_visible_rect().size
	var wide := frame.aspect() >= 1.46
	var portrait := frame.aspect() < 1.0
	var width: float
	var button_h := maxf(64.0 if _touch else 51.0, _px(46.0))
	var button_font := int(maxf(23.0, _px(16.0)))
	if _front_menu:
		width = minf(560.0, frame.x * 0.42) if wide else frame.x * 0.84
		_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER
		_menu_copy.horizontal_alignment = _title.horizontal_alignment
	else:
		width = minf(520.0, frame.x * 0.82)
		_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.custom_minimum_size.x = width
	_box.size = Vector2(width, 0.0)
	var title_size := 56.0 if wide else maxf(54.0, _px(34.0))
	_title.add_theme_font_size_override("font_size", int(title_size) if _front_menu else int(maxf(44.0, _px(24.0))))
	_menu_copy.add_theme_font_size_override("font_size", int(maxf(21.0, _px(15.0))))
	for label: Label in [_result_time, _result_score, _result_tip]:
		label.add_theme_font_size_override("font_size", int(maxf(20.0, _px(14.0))))
	for button: Button in [_play, _next, _restart, _menu, _map_button]:
		button.add_theme_font_size_override("font_size", button_font)
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if wide and _front_menu else Control.SIZE_FILL
		button.custom_minimum_size = Vector2(maxf(280.0, _px(150.0)) if wide and _front_menu else 0.0, button_h)
	_reposition_menu()

	var margin := 42.0 if wide else 34.0
	_district_title.offset_left = margin
	_district_title.offset_top = 32.0 if wide else 40.0
	_district_title.offset_right = -margin
	_district_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if wide else HORIZONTAL_ALIGNMENT_CENTER
	_district_title.add_theme_font_size_override("font_size", 58 if portrait else 33)
	var hint_width := minf(frame.x - 2.0 * margin, 390.0 if wide else 620.0)
	_hint_card.position = Vector2(margin if wide else (frame.x - hint_width) * 0.5, 83.0 if wide else (116.0 if portrait else 89.0))
	_hint_card.size = Vector2(hint_width, 90.0 if portrait else 65.0)
	_hint.add_theme_font_size_override("font_size", 29 if portrait else 18)
	_shake_button.visible = _playing and _touch
	_controls.visible = _district_title.visible and not portrait and not _touch
	_layout_corner_controls(button_h)
	_layout_result_card()
	_reposition_menu.call_deferred() # подписи ещё не пересчитали высоту


## Положение меню зависит от настоящей высоты блока, поэтому вызывается и после его пересчёта.
func _reposition_menu() -> void:
	if not _front_menu:
		return
	var frame := get_viewport().get_visible_rect().size
	var wide := frame.aspect() >= 1.46
	var box_h := _map_button.position.y + _map_button.size.y # реальная высота блока: сам VBox после пересчёта подписей бывает выше
	if wide:
		_box.position = Vector2(maxf(63.0, frame.x * 0.04), maxf(frame.y * 0.08, (frame.y - box_h) * 0.5))
	else:
		_box.position = Vector2((frame.x - _box.size.x) * 0.5, maxf(frame.y * 0.5, frame.y - box_h - _px(100.0)))
	_layout_glow(wide, _box.size.x)


## Язык, звук, жесты и «Назад»: не меньше 44 css пикселей на любом экране.
func _layout_corner_controls(button_h: float) -> void:
	var m := maxf(18.0, _px(10.0))
	var h := maxf(52.0, _px(46.0))
	var lang_w := maxf(148.0, _px(100.0))
	_language.offset_left = -(m + lang_w)
	_language.offset_right = -m
	_language.offset_top = m
	_language.offset_bottom = m + h
	_language.add_theme_font_size_override("font_size", int(maxf(20.0, _px(14.0))))
	var gest_w := maxf(214.0, _px(150.0))
	_gestures.offset_right = -(m + lang_w + 10.0)
	_gestures.offset_left = _gestures.offset_right - gest_w
	_gestures.offset_top = m
	_gestures.offset_bottom = m + h
	_gestures.add_theme_font_size_override("font_size", int(maxf(17.0, _px(12.0))))
	var help := $GestureHelp as Label
	help.offset_left = -maxf(400.0, _px(280.0))
	help.offset_right = -m
	help.offset_top = m + h + 4.0
	help.offset_bottom = help.offset_top + maxf(48.0, _px(34.0))
	help.add_theme_font_size_override("font_size", int(maxf(16.0, _px(11.0))))
	var low_h := maxf(60.0 if _touch else 39.0, _px(44.0))
	var sound_w := maxf(130.0, _px(92.0))
	_sound_button.offset_left = -(m + sound_w)
	_sound_button.offset_right = -m
	_sound_button.offset_bottom = -m
	_sound_button.offset_top = -(m + low_h)
	_sound_button.add_theme_font_size_override("font_size", int(maxf(18.0, _px(13.0))))
	var back_w := maxf(136.0, _px(96.0))
	_map_back.offset_right = -(m + sound_w + 14.0)
	_map_back.offset_left = _map_back.offset_right - back_w
	_map_back.offset_bottom = -m
	_map_back.offset_top = -(m + low_h)
	_map_back.add_theme_font_size_override("font_size", int(maxf(24.0, _px(14.0))))
	$MapOverlay/Route.offset_bottom = -(m + low_h + 8.0)
	var credit_font := int(maxf(12.0, _px(9.0)))
	var credit := $MapAttribution as Label
	credit.add_theme_font_size_override("font_size", credit_font)
	credit.offset_left = maxf(42.0, _px(10.0))
	credit.offset_bottom = -m
	credit.offset_top = -(m + credit_font * 1.8)


## Тёплое пятно за заголовком: одна текстура, без света.
func _layout_glow(wide: bool, width: float) -> void:
	var title_h := (_title.text.count("\n") + 1) * _title.get_theme_font_size("font_size") * 1.3
	var center_x := _box.position.x + (width * 0.36 if wide else width * 0.5)
	var glow_size := Vector2(width * (1.7 if wide else 1.25), title_h * 2.6 + 80.0)
	_menu_glow.size = glow_size
	_menu_glow.position = Vector2(center_x, _box.position.y + title_h * 0.5) - glow_size * 0.5


func _layout_result_card() -> void:
	if not _result_card.visible:
		return
	var frame := get_viewport().get_visible_rect().size
	var content := Vector2(_box.size.x, _menu.position.y + _menu.size.y)
	_box.position = Vector2((frame.x - content.x) * 0.5, maxf(26.0, (frame.y - content.y) * 0.5))
	_result_card.position = _box.position - Vector2(22, 19)
	_result_card.size = content + Vector2(44, 38)


func _on_level_started(index: int) -> void:
	_score.begin(_snow)
	_playing = true
	_language.hide()
	_gestures.visible = OS.has_feature("web")
	_map_overlay.hide()
	_travel_title.hide()
	_panel.visible = false
	_result_shade.hide()
	_controls.visible = get_viewport().get_visible_rect().size.aspect() >= 1.0
	_district = index
	_district_title.text = _district_name(index)
	_hint.text = _translated_lines(_hint_key(index))
	_district_title.show()
	_hint_card.show()
	_progress.visible = index == 3
	if index == 3:
		_on_king_buried(0)
	_layout()


func _district_name(index: int) -> String:
	return tr(DISTRICTS[index - 1]) if index <= DISTRICTS.size() else tr("LEVEL_FMT") % index


func _on_king_buried(count: int) -> void:
	if _district == 3:
		_progress.text = tr("KING_FMT") % count


func _on_level_won(time: float, _gifts: int) -> void:
	var title := tr("WIN_STAR") if _district == 3 else tr("WIN_DIST")
	_show_panel(title, [_next, _restart, _menu], false, time, DISTRICT_TIPS[mini(_district, 3) - 1], _score.finish(_district, time))


func _on_level_lost(reason: String) -> void:
	var elapsed := _session.elapsed_time() if _session != null else 0.0
	_show_panel(tr(LOSE_TEXTS.get(reason, "LOSE_OTHER")), [_restart, _menu], false, elapsed,
		LOSS_TIPS.get(reason, DISTRICT_TIPS[mini(_district, 3) - 1]))


func _on_game_finished(total_time: float, _total_gifts: int) -> void:
	_show_panel(tr("WIN_END"), [_play, _menu], false, total_time, "TIP_END")


func _star_text(count: int) -> String:
	return "★".repeat(count) + "☆".repeat(3 - count)


func _hint_key(index: int) -> String:
	if index == 2 and _touch:
		return "HINT_PARK_TOUCH"
	return HINTS[index - 1] if index <= HINTS.size() else "HINT_DEFAULT"


func _set_locale(locale: String) -> void:
	_language.select(LOCALES.find(locale))
	TranslationServer.set_locale(locale)
	var settings := ConfigFile.new()
	settings.set_value("language", "locale", locale)
	settings.save("user://language.cfg")
	$MapOverlay/Route.texture = load("res://art/karaganda_route_%s.png" % locale)
	if _audio_settings != null:
		_sound_button.text = _sound_text(_audio_settings.is_enabled())
	_update_gesture_button()
	if _front_menu:
		_title.text = _translated_lines("MENU_TITLE")
	_layout()

func _translated_lines(key: String) -> String:
	return tr(key).replace("\\n", "\n")


func _update_gesture_button() -> void:
	$GestureHelp.visible = _gestures.visible and _camera_state not in ["off", "waiting"]
	$GestureHelp.text = tr("CAMERA_FALLBACK" if _camera_state == "denied" else "CAMERA_TILT")
	_gestures.disabled = not HAND_INPUT.GESTURES_AVAILABLE
	if _gestures.disabled:
		_gestures.text = tr("CAMERA_SOON")
		return
	var key := "CAMERA_ON"
	match _camera_state:
		"off":
			key = "CAMERA_OFF"
		"waiting":
			key = "CAMERA_WAIT"
		"denied":
			key = "CAMERA_OFF"
	_gestures.text = tr(key)
