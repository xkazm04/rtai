class_name DuelDrill3D
extends RefCounted
## Each attempt owns its health, input buffer and decision history. The loadout and
## display settings cross from the paused fight. Grade after the entire hazard has passed.
const FEEDBACK: int = 72
const TITLES: Dictionary[StringName, StringName] = {
	&"drop": &"DRILL__DROP",
	&"sweep": &"DRILL__SWEEP",
	&"sort": &"DRILL__SORT",
	&"rush": &"DRILL__RUSH",
	&"pulse": &"DRILL__PULSE",
	&"clamp": &"DRILL__CLAMP",
	&"vent": &"DRILL__VENT",
	&"mailshot": &"SERVO__DRILL_SHOT",
	&"salvo": &"SERVO__DRILL_SPREAD",
	&"shear": &"SERVO__DRILL_SHEAR"
}

var current: DuelState3D
var clean: int
var count: int
var streak: int
var grade: StringName
var _remaining: int
var _rotation: Array[StringName] = []
var _counter: bool


static func choices(fight: DuelState3D) -> Array[StringName]:
	var moves: Array[StringName] = []
	moves.assign(fight.score.moves.keys())
	if fight.gear:
		moves.append_array(ServoSpec3D.REPLIES)
	return moves


func begin(fight: DuelState3D, choice: StringName) -> void:
	_rotation.clear()
	if choice.is_empty():
		_rotation = choices(fight)
	else:
		_rotation.append(choice)
	count = 0
	clean = 0
	streak = 0
	_enter(fight)


func _enter(source: DuelState3D) -> void:
	var id: StringName = _rotation[count % _rotation.size()]
	var d := Attempt.new(source.score.id)
	if source.gear:
		d.equip(source.gear.id)
	if d.gear and id in ServoSpec3D.REPLIES:
		d.gear.reply.axis = Vector2.DOWN
		d.move = ServoSpec3D.book().replies[id]
	else:
		d.move = d.score.moves[id]
	d.phase = source.phase
	d.pattern.overdrive = d.phase == 2
	d.duration = d.move.tell - (d.score.tell_reduction if d.phase == 2 else 0)
	d.left = d.duration
	d.tick = d.INTRO - 1
	# Start at the radius the active part of the rig actually crosses.
	var gap: float = d.score.radius * .6
	if id == &"sweep":
		gap = d.pattern.arm()
	elif id == &"clamp" or id == &"shear":
		gap = DuelPattern3D.PRESS_Z
	d.player = Vector2.DOWN * gap * .5
	d.boss = -d.player
	d.origin = d.boss
	d.target = d.player
	d.pattern.column = id == &"sort" and count % 2 == 1
	current = d
	sync(source)
	_counter = false
	_remaining = 0
	grade = &""


func sync(source: DuelState3D) -> void:
	if current:
		current.show_areas = source.show_areas
		current.show_timing = source.show_timing


func step(stick: Vector2, actions: int) -> void:
	if _remaining == 1:
		_enter(current)
	elif _remaining > 1:
		_remaining -= 1
	var d := current
	d.step(stick, actions)
	_counter = _counter or &"counter" in d.cues
	if grade.is_empty() and (d.broken or d.ended() or d.left <= -DuelThreat3D.last(d.move.id)):
		_finish()


func _finish() -> void:
	_remaining = FEEDBACK
	count += 1
	if current.hp < current.score.player_hp:
		streak = 0
		grade = &"DRILL__HIT"
	else:
		clean += 1
		streak += 1
		grade = &"DRILL__COUNTER" if _counter else &"DRILL__CLEAN"


func record() -> String:
	return tr(&"DRILL__SCORE").format({"clean": clean, "total": count, "streak": streak})


func response() -> String:
	if grade.is_empty():
		return tr(&"DRILL__WATCH")
	return tr(grade).format({"move": tr(TITLES[current.move.id])})


class Attempt:
	extends DuelState3D

	## Finish the natural recovery without starting another attack under the
	## feedback. Rivet can keep moving or follow through with a punish.
	func _next() -> void:
		left = mini(left, -move.recovery)
