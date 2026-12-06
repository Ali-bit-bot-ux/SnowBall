class_name WavePlan
extends RefCounted
## Волны мышей: первая сразу, следующая когда бегущих не осталось или через PERIOD с.

const PERIOD := 9.0 # с: не позже этого после начала предыдущей волны
const MIN_GAP := 6.0 # с: не раньше этого (дыхание между волнами)
const LEAD := 9.0 # с: если первая волна уровня имеет номер больше 1, она ждёт LEAD с за каждый пропущенный номер

var _spots := {} # номер волны -> Array[Vector3]
var _easy := {} # Vector3 -> true: здесь лёгкая мышь
var _order: Array[int] = []
var _next := 0
var _t := 0.0


func add(wave: int, pos: Vector3, easy := false) -> void:
	if easy:
		_easy[pos] = true
	if not _spots.has(wave):
		_spots[wave] = [] as Array[Vector3]
		_order.append(wave)
		_order.sort()
	(_spots[wave] as Array[Vector3]).append(pos)


func is_easy(pos: Vector3) -> bool:
	return _easy.has(pos)


func has_pending() -> bool:
	return _next < _order.size()


func started() -> int:
	return _next


func clear() -> void:
	_next = _order.size()


## running: сколько мышей стоит на виду или бежит. room: сколько ещё влезает в лимит.
## Вернёт места, где волна появляется сейчас (пусто, если ещё рано).
func tick(dt: float, running: int, room: int) -> Array[Vector3]:
	var none: Array[Vector3] = []
	if not has_pending():
		return none
	_t += dt
	var spots := _spots[_order[_next]] as Array[Vector3]
	if _next == 0 and _t < LEAD * (_order[0] - 1):
		return none # уровень начинается с волны 2 и позже: сначала игрок занят дорогой
	if _next > 0:
		if _t < MIN_GAP or (running > 0 and _t < PERIOD) or room < spots.size():
			return none
	_next += 1
	_t = 0.0
	return spots
