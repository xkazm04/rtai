extends RefCounted
## Plan a route in UI space. Never write evidence, lock state or outcome directly.
const Case = preload("res://dev/field/minutes/case.gd")
const PLAN: Array = [
	["hand", 133],
	["apply", 187],
	["clerk", 118],
	["bell", 118],
	["clerk", 97],
	["0", 148],
	["stub", 144],
	["apply", 164],
	["case", 106],
	["0", 125],
	["0", 33],
	["1", 58],
	["1", 36],
	["1", 33],
	["2", 56],
	["2", 42],
	["2", 38],
	["apply", 68],
	["clerk", 136],
	["1", 122],
	["locker", 130],
	["board", 133],
	["apply", 156],
	["gear", 141],
	["drawer", 126],
	["0", 111],
	["0", 43],
	["1", 56],
	["2", 75],
	["apply", 105],
	["1", 125],
	["2", 130],
	["apply", 142],
	["clock", 132],
	["2", 152],
	["1", 74],
	["apply", 105],
	["clerk", 144],
	["2", 211],
	["apply", 148],
]
var cursor := Vector2(1300, 579)
var start: Vector2
var index: int = 0
var frame: int = 0


func update(c: Case) -> bool:
	if index == PLAN.size():
		return false
	if frame == 0:
		start = cursor
	var id: String = PLAN[index][0]
	var duration: int = PLAN[index][1]
	var target: Vector2
	if id == "apply":
		target = Case.SUBMIT.get_center()
	elif id.is_valid_int():
		if c.room in ["clerk", "audit"]:
			target = Case.option(id.to_int()).get_center()
		elif c.room == "playback":
			target = Case.Clues.channel(id.to_int()).get_center()
		else:
			target = Case.lever(id.to_int()).get_center()
	else:
		target = Case.SPOTS[id].get_center()
	frame += 1
	var t: float = smoothstep(.19, .81, float(frame) / duration)
	cursor = start.lerp(target, t) + Vector2.UP * sin(PI * t) * start.distance_to(target) * .17
	if frame < duration:
		return false
	frame = 0
	index += 1
	return true
