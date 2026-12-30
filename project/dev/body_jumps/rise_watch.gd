class_name RiseWatch
extends RefCounted
## n45 dead-stand, the count: every dead man, tick by tick, and how far down his drawing is
## (0 standing, 1 lying). A row for each time it goes back up, with what killed him and the state he
## was in when he died. The machines' cards and the kill's own copies are asked the same.

const UP: float = 0.0
const DOWN: float = 1.0
## A wound's own drawing: on his feet, bent.
const BENT: float = 0.1


class Body:
	var kind: String = ""
	var weapon: String = ""
	var state: String = ""  # what his drawing played on his last tick alive
	var held: String = ""  # the lasting state the sim had him in then
	var by: String = ""
	var died: int = -1
	var most: float = 0.0
	var row: Dictionary = {}
	var least: float = 0.0
	var up: int = 0


var rows: Array[Dictionary] = []
var dead: int = 0
var copies: int = 0
## Dead men who stood on one tick and lay flat on the next: no fall was drawn.
var dropped: int = 0
## "state / weapon" -> how many died so: the count's other half.
var deaths: Dictionary[String, int] = {}
var _bodies: Dictionary[String, Body] = {}


## A living man this tick: what he is in, should he die on the next.
func alive(id: String, held: StringName, rig: CutRig, drawn: DrawnBody) -> void:
	var b: Body = Body.new()
	b.held = held
	b.state = rig.react.kind if rig != null and rig.react != null else &""
	b.most = maxf(depth(drawn), 0.0)
	b.by = drawn.by if drawn != null else ""
	_bodies[id] = b


## A dead man this tick. `drawn` null: nothing shows him.
func see(id: String, kind: String, weapon: String, drawn: DrawnBody, tick: int) -> void:
	var b: Body = _bodies.get(id)
	if b == null:
		b = Body.new()
		b.by = "?"
		_bodies[id] = b
	if b.died < 0:
		b.died = tick
		b.kind = kind
		b.weapon = weapon
		dead += 1
		var key: String = "%s/%s / %s" % [b.held, b.state, weapon.get_slice(" ", 0)]
		deaths[key] = deaths.get(key, 0) + 1
	var now: float = depth(drawn)
	if now < 0.0:
		return
	if b.died == tick and b.most <= BENT and now >= DOWN:
		dropped += 1
	if b.most > BENT and now < b.most - 0.05:
		_risen(id, b, now, drawn, tick)
	elif not b.row.is_empty() and now >= b.most:
		b.row["down_again"] = tick
		b.row = {}
	b.most = maxf(b.most, now)


## What the rig of a dead man who is up again plays.
func plays(id: String, rig: CutRig) -> void:
	var b: Body = _bodies.get(id)
	if b == null or b.row.is_empty() or rig == null or rig.react == null:
		return
	var r: HumanReact = rig.react
	b.row["plays"] = "%s %.2f%s" % [r.kind, r.progress(), " dying" if r.dying else ""]


## The kill's own copies of the bodies it takes: the same man, so a copy that stands where he lay
## has risen too. A kill that tears him up has no fall cells and is not asked.
func see_copies(view: KillView, tick: int) -> void:
	if view == null:
		return
	for serial: int in view._holders:
		for n: Node in view._holders[serial].find_children("fall_cells", "Sprite2D", true, false):
			var id: String = "foe %d" % view._victim_of(serial)
			var b: Body = _bodies.get(id)
			if b == null or b.died < 0:
				copies += 1
			var s: Sprite2D = n as Sprite2D
			var by: String = "copy " + s.texture.resource_path.get_file().get_basename()
			var d: DrawnBody = DrawnBody.of_sprite(s, "copy")
			if d == null:  # his standing card's copy
				d = DrawnBody.new()
				d.by = "copy stands"
				if s.get_parent().has_meta(KillLying.META):
					d.by = "lying"
			see(id, "kill's copy", by, d, tick)


func _risen(id: String, b: Body, now: float, drawn: DrawnBody, tick: int) -> void:
	if not b.row.is_empty():
		b.least = minf(now, b.least)
		b.up += 1
		b.row["least"] = snappedf(b.least, 0.01)
		b.row["ticks"] = b.up
		return
	b.least = now
	b.up = 1
	b.row = {"id": id, "kind": b.kind, "weapon": b.weapon, "state": b.state, "held": b.held}
	b.row["last_alive_by"] = b.by
	b.row["died"] = b.died
	b.row["tick"] = tick
	b.row["from"] = snappedf(b.most, 0.01)
	b.row["least"] = snappedf(now, 0.01)
	b.row["by"] = drawn.by if drawn != null else "gone"
	b.row["sheet"] = drawn.sheet if drawn != null else ""
	b.row["ticks"] = 1
	rows.append(b.row)


## 0 on his feet to 1 flat; -1 where the drawing does not say.
static func depth(d: DrawnBody) -> float:
	if d == null or d.by == "machine":
		return -1.0
	if d.by in ["lying", "kept"]:
		return DOWN
	if d.sheet.ends_with("_fall"):
		return 0.2 + 0.8 * float(floori(d.cell / 5.0)) / float(maxi(d.rows - 1, 1))
	if d.by == "copy":
		return float(floori(d.cell / 5.0)) / float(maxi(d.rows - 1, 1))
	return BENT if d.sheet.contains("hit") else UP
