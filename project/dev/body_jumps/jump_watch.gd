class_name JumpWatch
extends RefCounted
## The count: every body on the ground or falling, tick by tick. A jump is a drawn middle that
## moves more than JUMP_M in one tick; a slide is more than SLIDE_M in all later than SPENT ticks
## after the last thing that throws a body (a blow on it, a blast near it, a car moving at it).

const JUMP_M: float = 0.4
const SLIDE_M: float = 0.8
const SPENT: int = 60
const CAR_M: float = 3.2
const CAR_MPS: float = 1.0


class Track:
	var kind: String = ""
	var weapon: String = ""
	var drawn: DrawnBody = null
	var sim: Vector2 = Vector2.INF
	var died: int = 0
	var why_at: int = 0
	var why: String = ""
	var slid: float = 0.0
	var slid_sim: float = 0.0
	var told: bool = false
	## The last steps, for a line one can read: [tick, sim step, drawn step, by, cell].
	var trail: Array[Array] = []


var rows: Array[Dictionary] = []
var bodies: int = 0
var looks: int = 0
var _tracks: Dictionary[String, Track] = {}


## One body this tick: where the sim has it, and where it is drawn (null: nothing shows it).
func see(id: String, kind: String, sim: Vector2, drawn: DrawnBody, now: int) -> Track:
	var t: Track = _tracks.get(id)
	if t == null:
		t = Track.new()
		t.kind = kind
		t.died = now
		t.why_at = now
		_tracks[id] = t
		bodies += 1
	if t.sim.is_finite():
		_step(id, t, sim, drawn, now)
	t.sim = sim
	t.drawn = drawn if drawn != null else t.drawn
	return t


## Somebody up again, or gone.
func forget(id: String) -> void:
	@warning_ignore("return_value_discarded")
	_tracks.erase(id)


## Those of `group` who are not in `here` are gone from the sim.
func keep_only(group: String, here: Dictionary[String, bool]) -> void:
	for id: String in _tracks.keys():
		if id.begins_with(group) and not here.has(id):
			forget(id)


func throw(id: String, why: String, tick: int) -> void:
	var t: Track = _tracks.get(id)
	if t != null:
		t.why = why
		t.why_at = tick
		t.slid = 0.0
		t.slid_sim = 0.0


func _step(id: String, t: Track, sim: Vector2, drawn: DrawnBody, tick: int) -> void:
	var by_sim: float = t.sim.distance_to(sim)
	if drawn == null or t.drawn == null:
		return
	looks += 1
	var moved: float = t.drawn.at.distance_to(drawn.at)
	var same: bool = t.drawn.by == drawn.by and t.drawn.cell == drawn.cell
	same = same and t.drawn.sheet == drawn.sheet
	t.trail.append([tick, _r(by_sim), _r(moved), drawn.by, drawn.sheet, drawn.cell])
	if t.trail.size() > 6:
		t.trail.pop_front()
	if moved > JUMP_M:
		var cause: String = "sim" if by_sim > moved * 0.5 else "picture"
		if cause == "picture":
			cause = "slip" if same else "%s>%s" % [t.drawn.by, drawn.by]
		_row(id, t, tick, Vector2(moved, by_sim), "jump " + cause)
	if tick - t.why_at > SPENT:
		t.slid += moved
		t.slid_sim += by_sim
	if t.slid > SLIDE_M and not t.told:
		t.told = true
		var whose: String = "slide sim" if t.slid_sim > SLIDE_M * 0.5 else "slide picture"
		_row(id, t, tick, Vector2(t.slid, t.slid_sim), whose)


## `m`: how far the drawing moved, and how far the sim's body did (m).
func _row(id: String, t: Track, tick: int, m: Vector2, cause: String) -> void:
	var row: Dictionary = {"id": id, "cause": cause, "kind": t.kind, "weapon": t.weapon}
	row["tick"] = tick
	row["since_death"] = tick - t.died
	row["drawn_m"] = _r(m.x)
	row["sim_m"] = _r(m.y)
	row["why"] = t.why
	row["at"] = [_r(t.drawn.at.x), _r(t.drawn.at.y), _r(t.sim.x), _r(t.sim.y)]
	row["trail"] = t.trail.duplicate(true)
	rows.append(row)


static func _r(v: float) -> float:
	return snappedf(v, 0.01)
