class_name DuelScore3D
extends RefCounted
## One immutable description per boss. The runtime never evaluates a script path from JSON.

const TABLE: String = "res://data/tables/boss3d.json"
const SCHEMA: String = "gtai.boss3d/1"
const ACTIONS: Dictionary = {
	&"servo": [&"drop", &"sort", &"sweep"], &"kiln": [&"pulse", &"rush", &"clamp", &"vent"]
}
static var _book: Dictionary[StringName, DuelScore3D] = {}

var id: StringName
var rig: StringName
var style: StringName
var prefix: String
var boss_hp: int
var break_limit: int
var burst_damage: int
var dash_ticks: int
var guard_ticks: int
var player_hp: int
var radius: float
var opener_radius: float
var return_damage: int
var slam_damage: int
var slam_range: float
var spacing: float
var footwork: float
var speed: float
var phase_one: Array[StringName] = []
var phase_two: Array[StringName] = []
var phase_percent: int
var tell_reduction: int
var recovery_reduction: int
var moves: Dictionary[StringName, Move] = {}


static func catalog() -> Dictionary[StringName, DuelScore3D]:
	if _book.is_empty():
		var table: DataTable = DataTable.open(TABLE, SCHEMA)
		var errors: Array[String] = []
		var built: Dictionary[StringName, DuelScore3D] = parse(table, errors)
		if errors:
			Log.warn("boss3d", str(errors))
			return {}
		_book = built
	return _book


static func parse(t: DataTable, errors: Array[String]) -> Dictionary[StringName, DuelScore3D]:
	var built: Dictionary[StringName, DuelScore3D] = {}
	for item: Variant in t.array(t.raw, "bosses"):
		if not item is Dictionary:
			errors.append("boss must be an object")
			continue
		var row: Dictionary = item
		var score: DuelScore3D = DuelScore3D.new()
		score._read(t, row)
		score._moves(t, row, errors)
		if built.has(score.id):
			errors.append("duplicate boss %s" % score.id)
		built[score.id] = score
	errors.append_array(t.errors())
	if built.is_empty():
		errors.append("empty boss list")
	if errors:
		return {}
	return built


func label(suffix: StringName) -> StringName:
	return StringName(prefix + String(suffix))


func _read(t: DataTable, row: Dictionary) -> void:
	id = StringName(t.text(row, "id"))
	rig = StringName(t.text(row, "rig"))
	style = StringName(t.text(row, "style"))
	prefix = t.text(row, "loc_prefix") + "__"
	boss_hp = t.integer(row, "boss_hp")
	break_limit = t.integer(row, "break_limit")
	burst_damage = t.integer(t.raw, "burst_damage")
	dash_ticks = t.integer(t.raw, "dash_ticks")
	guard_ticks = t.integer(t.raw, "guard_ticks")
	player_hp = t.integer(t.raw, "player_hp")
	radius = t.num(row, "radius")
	opener_radius = t.num(row, "opener_radius")
	return_damage = t.integer(row, "return_damage")
	slam_damage = t.integer(t.raw, "slam_damage")
	slam_range = t.num(t.raw, "slam_range")
	spacing = t.num(row, "spacing")
	footwork = t.num(row, "footwork")
	speed = t.num(t.raw, "speed")
	phase_percent = t.integer(row, "phase_percent")
	tell_reduction = t.integer(row, "tell_reduction")
	recovery_reduction = t.integer(row, "recovery_reduction")


func _moves(t: DataTable, row: Dictionary, errors: Array[String]) -> void:
	for raw: Variant in t.array(row, "steps"):
		if not raw is Dictionary:
			errors.append("move must be an object")
			continue
		var step: Dictionary = raw
		var move: Move = Move.new()
		move.id = StringName(t.text(step, "id"))
		move.damage = t.integer(step, "damage")
		move.reach = t.num(step, "radius")
		move.recovery = t.integer(step, "recovery")
		move.tell = t.integer(step, "tell")
		move.inside = t.num(step, "inside")
		move.outside = t.num(step, "outside")
		move.lead = t.integer(step, "lead")
		move.answer = StringName(t.text(step, "answer"))
		if moves.has(move.id) or move.id not in ACTIONS.get(rig, []):
			errors.append("%s invalid or repeated move %s" % [id, move.id])
		if (
			move.tell - tell_reduction <= DuelThreat3D.lock_time(move.id)
			or move.recovery - recovery_reduction <= _minimum(move.id)
		):
			errors.append("%s %s cuts off target lock or contact" % [id, move.id])
		moves[move.id] = move
	_route(t.array(row, "phase_one"), phase_one, errors)
	_route(t.array(row, "phase_two"), phase_two, errors)
	if phase_one.is_empty() or phase_two.is_empty():
		errors.append("%s needs both routes" % id)
	for key: StringName in phase_one + phase_two:
		if not moves.has(key):
			errors.append("%s missing move %s" % [id, key])


func _minimum(key: StringName) -> int:
	return maxi(18, DuelThreat3D.last(key))


func _route(items: Array, route: Array[StringName], errors: Array[String]) -> void:
	for key: Variant in items:
		if key is String:
			var text: String = key
			if route.has(StringName(text)):
				errors.append("%s repeats %s in one phase" % [id, text])
			route.append(StringName(text))
		else:
			errors.append("%s move ID must be a string" % id)


class Move:
	var id: StringName
	var inside: float
	var outside: float
	var answer: StringName
	var lead: int
	var damage: int
	var reach: float
	var recovery: int
	var tell: int
