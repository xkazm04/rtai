class_name ServoSpec3D
extends RefCounted
## Pure data. No mutable combat state belongs in this cache.
const PATH: String = "res://data/tables/servo_gear.json"
const SCHEMA: String = "gtai.servo_gear/1"
const IDS: Array[StringName] = [&"fists", &"pistol", &"machine_gun", &"sword"]
const STROKES: Dictionary[StringName,int] = {&"pistol": 1, &"machine_gun": 2, &"sword": 3}
const REPLIES: Array[StringName] = [&"mailshot", &"salvo", &"shear"]
static var _cache: ServoSpec3D
var weapons: Dictionary[StringName,Weapon] = {}
var replies: Dictionary[StringName,DuelScore3D.Move] = {}
var memory: int
var focus: int
var bonus: int


static func book() -> ServoSpec3D:
	if not _cache:
		_cache = ServoSpec3D.new()
		var errors: Array[String] = _cache.read(DataTable.open(PATH, SCHEMA))
		if errors:
			Log.warn("boss3d", str(errors))
	return _cache


func read(t: DataTable) -> Array[String]:
	weapons.clear()
	replies.clear()
	var errors: Array[String] = []
	memory = t.integer(t.raw, "memory")
	focus = t.integer(t.raw, "focus")
	bonus = t.integer(t.raw, "focus_bonus")
	for item: Variant in t.array(t.raw, "weapons"):
		if not item is Dictionary:
			errors.append("missing weapon row")
			continue
		var row: Dictionary = item
		var w := _weapon(t, row, errors)
		var count: int = STROKES.get(w.id, 0)
		if count < 1 or weapons.has(w.id) or w.strokes.size() != count:
			errors.append("invalid or duplicate weapon %s" % w.id)
		else:
			weapons[w.id] = w
	for item: Variant in t.array(t.raw, "replies"):
		if not item is Dictionary:
			errors.append("missing reply row")
			continue
		var row: Dictionary = item
		var reply := _reply(t, row)
		if reply.id not in REPLIES or replies.has(reply.id):
			errors.append("invalid reply %s" % reply.id)
		elif reply.recovery <= DuelThreat3D.last(reply.id) + 8 or reply.tell < 49:
			errors.append("reply ends before release")
		else:
			replies[reply.id] = reply
	if weapons.size() != STROKES.size() or replies.size() != REPLIES.size():
		errors.append("incomplete Servo kit")
	errors.append_array(t.errors())
	if errors:
		weapons.clear()
		replies.clear()
	return errors


func _weapon(t: DataTable, row: Dictionary, errors: Array[String]) -> Weapon:
	var w := Weapon.new()
	w.id = StringName(t.text(row, "id"))
	w.capacity = t.integer(row, "capacity")
	w.reload = t.integer(row, "reload")
	w.reach = t.num(row, "reach")
	w.travel = t.num(row, "travel")
	if w.capacity < 1 or w.reload < 1 or w.reach <= 0. or w.travel <= 0.:
		errors.append("invalid weapon limits %s" % w.id)
	for item: Variant in t.array(row, "strokes"):
		if not item is Dictionary:
			errors.append("missing stroke")
			continue
		var s: Dictionary = item
		var strike := Stroke.new()
		strike.damage = t.integer(s, "damage")
		strike.stress = t.integer(s, "stress")
		strike.contact = t.integer(s, "contact")
		strike.duration = t.integer(s, "duration")
		if strike.contact >= strike.duration or strike.contact < 1:
			errors.append("contact outside %s stroke" % w.id)
		w.strokes.append(strike)
	return w


func _reply(t: DataTable, row: Dictionary) -> DuelScore3D.Move:
	var move := DuelScore3D.Move.new()
	move.id = StringName(t.text(row, "id"))
	move.tell = t.integer(row, "tell")
	move.recovery = t.integer(row, "recovery")
	move.reach = t.num(row, "radius")
	move.lead = t.integer(row, "lead")
	move.damage = t.integer(row, "damage")
	return move


class Weapon:
	var id: StringName
	var reload: int
	var capacity: int
	var reach: float
	var travel: float
	var strokes: Array[Stroke] = []


class Stroke:
	var duration: int
	var contact: int
	var damage: int
	var stress: int
