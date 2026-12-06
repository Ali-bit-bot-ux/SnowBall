extends Node3D
## Позы Щелкунчика по состоянию героя. Только вид: логику ходьбы не трогает.
## Три режима: идёт, ждёт (стоит, смотрит по сторонам, постукивает ногой),
## беда (упал, засыпан, пойман: руки вверх и наклон). Плюс радость при победе.
## Все суставы плавно тянутся к цели, поэтому переходы без рывков.

enum Mode { WALK, WAIT, TROUBLE, WIN }

const BLEND_RATE := 10.0 # как быстро сустав догоняет позу
const STEP_RATE := 8.0 # частота шага
const TROUBLE_JOLT_TIME := 0.35 # короткое вздрагивание в начале беды
const REST_LEFT_ARM := Vector3(-0.16, 0.0, 0.12)
const REST_RIGHT_ARM := Vector3(1.12, 0.0, -0.12) # правая держит звезду перед собой

var _mode := Mode.WALK
var _phase := 0.0 # фаза шага
var _clock := 0.0 # время в текущем режиме
var _final_level := false

@onready var _body: Node3D = $Body
@onready var _head: Node3D = $Body/Head
@onready var _left_leg: Node3D = $Body/LeftLeg
@onready var _right_leg: Node3D = $Body/RightLeg
@onready var _left_arm: Node3D = $Body/LeftArm
@onready var _right_arm: Node3D = $Body/RightArm
@onready var _star: Node3D = $Body/RightArm/CarriedStar


func _ready() -> void:
	Events.postman_state_changed.connect(_on_state_changed)
	Events.level_started.connect(_on_level_started)
	Events.level_lost.connect(_on_level_lost)


func _on_level_started(index: int) -> void:
	_final_level = index == 3
	_star.show()
	_set_mode(Mode.WALK)


func _on_level_lost(_reason: String) -> void:
	_set_mode(Mode.TROUBLE)


func _on_state_changed(state: String) -> void:
	match state:
		"walk":
			_set_mode(Mode.WALK)
		"idle", "scared":
			_set_mode(Mode.WAIT)
		"fall", "buried", "caught", "frozen":
			_set_mode(Mode.TROUBLE)
		"win":
			_set_mode(Mode.WIN)
			if _final_level:
				_star.hide()


func _set_mode(mode: Mode) -> void:
	if mode != _mode:
		_mode = mode
		_clock = 0.0


func _process(delta: float) -> void:
	_clock += delta
	var pose := _target_pose(delta)
	var blend := 1.0 - exp(-BLEND_RATE * delta)
	_body.position.y = lerpf(_body.position.y, pose.bob, blend)
	_body.rotation = _body.rotation.lerp(pose.body, blend)
	_head.rotation = _head.rotation.lerp(pose.head, blend)
	_left_leg.rotation.x = lerpf(_left_leg.rotation.x, pose.left_leg, blend)
	_right_leg.rotation.x = lerpf(_right_leg.rotation.x, pose.right_leg, blend)
	_left_arm.rotation = _left_arm.rotation.lerp(pose.left_arm, blend)
	_right_arm.rotation = _right_arm.rotation.lerp(pose.right_arm, blend)


## Цель для всех суставов в этом кадре.
func _target_pose(delta: float) -> Dictionary:
	match _mode:
		Mode.WALK:
			return _walk_pose(delta)
		Mode.WAIT:
			return _wait_pose()
		Mode.TROUBLE:
			return _trouble_pose()
		_:
			return _win_pose()


func _walk_pose(delta: float) -> Dictionary:
	_phase += delta * STEP_RATE
	var stride := sin(_phase)
	return {
		"bob": absf(stride) * 0.025,
		"body": Vector3(-0.06, stride * 0.09, stride * 0.04), # наклон вперёд, поворот плеч, покачивание
		"head": Vector3(0.0, -stride * 0.06, 0.0),
		"left_leg": stride * 0.38,
		"right_leg": -stride * 0.38,
		"left_arm": REST_LEFT_ARM + Vector3(-stride * 0.32, 0.0, 0.0),
		"right_arm": REST_RIGHT_ARM + Vector3(stride * 0.05, 0.0, 0.0),
	}


func _wait_pose() -> Dictionary:
	var look := sin(_clock * 1.3) * 0.55 # смотрит то на яму, то по сторонам
	var tap := maxf(0.0, sin(_clock * 7.0)) * 0.16 if fmod(_clock, 2.4) < 1.2 else 0.0
	return {
		"bob": 0.0,
		"body": Vector3(0.0, look * 0.15, 0.0),
		"head": Vector3(-0.18, look, 0.0), # голова чуть вниз, к земле перед собой
		"left_leg": 0.0,
		"right_leg": -tap, # постукивает носком
		"left_arm": REST_LEFT_ARM + Vector3(0.0, 0.0, 0.08),
		"right_arm": REST_RIGHT_ARM,
	}


func _trouble_pose() -> Dictionary:
	var jolt := 0.0
	if _clock < TROUBLE_JOLT_TIME:
		jolt = sin(_clock / TROUBLE_JOLT_TIME * PI) * 0.12
	var wave := sin(_clock * 9.0) * 0.12 # машет руками
	return {
		"bob": jolt,
		"body": Vector3(0.28, 0.0, sin(_clock * 4.0) * 0.05), # откинулся назад
		"head": Vector3(0.3, 0.0, 0.0),
		"left_leg": -0.25,
		"right_leg": 0.15,
		"left_arm": Vector3(0.35, 0.0, -2.35 + wave), # руки вверх и в стороны: видно с камеры сверху
		"right_arm": Vector3(0.35, 0.0, 2.35 - wave),
	}


func _win_pose() -> Dictionary:
	var hop := absf(sin(_clock * 6.0)) * 0.05
	return {
		"bob": hop,
		"body": Vector3.ZERO,
		"head": Vector3(0.15, 0.0, 0.0),
		"left_leg": 0.0,
		"right_leg": 0.0,
		"left_arm": Vector3(0.2, 0.0, -2.6),
		"right_arm": Vector3(0.2, 0.0, 2.6),
	}
