class_name GuardRules
extends RefCounted
## guard_room.json (gtai.guard_room/1): how a boss's helpers stand round Rivet (GuardRoom). The
## table's `doc` says what each number means.

const TABLE: String = "res://data/tables/guard_room.json"
const SCHEMA: String = "gtai.guard_room/1"
## How hard a body wholly in the way pushes, next to the pull of a place (1).
const PUSH: float = 3.0

static var _shipped: GuardRules = null

var place_m: float
var behind_m: float
var side_rad: float
var boss_rad: float
var boss_near_m: float
var turn_rad: float
var reach_m: float
var lean_k: float
var hurry_k: float
var trail_k: float
## Half the ground a helper's drawing needs, and the ground the boss's drawing hides.
var body_m: Vector2
var boss_m: Vector2
var boss_back_m: float
## Metres a tick.
var sidestep_m: float
var plan_ticks: int


static func shipped() -> GuardRules:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> GuardRules:
	var g: GuardRules = GuardRules.new()
	var row: Dictionary = t.object(t.raw, "rules")
	g.place_m = t.num(row, "place_m")
	g.behind_m = t.num(row, "behind_m")
	g.side_rad = deg_to_rad(t.num(row, "side_deg"))
	g.boss_rad = deg_to_rad(t.num(row, "boss_deg"))
	g.boss_near_m = t.num(row, "boss_near_m")
	g.turn_rad = deg_to_rad(t.num(row, "turn_deg"))
	g.reach_m = t.num(row, "reach_m")
	g.lean_k = t.num(row, "lean_k")
	g.hurry_k = t.num(row, "hurry_k")
	g.trail_k = t.num(row, "trail_k")
	g.body_m = Vector2(t.num(row, "body_x_m"), t.num(row, "body_y_m"))
	g.boss_m = Vector2(t.num(row, "boss_x_m"), t.num(row, "boss_y_m"))
	g.boss_back_m = t.num(row, "boss_back_m")
	g.sidestep_m = t.num(row, "sidestep_mps") * SimClock.TICK_DT
	g.plan_ticks = CombatTuning.ticks(t.num(row, "plan_s"))
	if not t.ok():
		Log.error("bosses", "guard_room.json: %s" % [t.errors()])
	return g


## The middle of the ground `boss` hides from the camera: his drawing stands up north of his feet.
func shade(boss: BossFight) -> Vector2:
	return boss.body.pos + Vector2.UP * boss_back_m


## How far apart two helpers are, in the room a drawn body needs (under 1: they overlap).
func apart(f: BossFight, o: BossFight) -> float:
	return ((o.body.pos - f.body.pos) / body_m).length()


## The push off a body at `o` that needs `size` metres of room (east-west, north-south).
static func push_off(at: Vector2, o: Vector2, size: Vector2, first: bool) -> Vector2:
	var d: Vector2 = at - o
	var near: float = (d / size).length()
	if near >= 1.0:
		return Vector2.ZERO
	var away: Vector2 = (d / size / size).normalized() if d.length() > 0.01 else Vector2.RIGHT
	if d.length() <= 0.01 and first:
		away = Vector2.LEFT
	return away * (1.0 - near) * PUSH
