class_name SolidRules
extends RefCounted
## solid_bodies.json (gtai.solid_bodies/1): how big street enemies and Rivet are to each other, and
## how a contact plays out. What a contact is (shove, tackle, block) stays bodies.json's matrix.

const TABLE: String = "res://data/tables/solid_bodies.json"
const SCHEMA: String = "gtai.solid_bodies/1"
const ROBOT: StringName = &"robot"

static var _shared: SolidRules = null

var rivet_m: float
var person_m: float
var robot_m: float
var kinds: Dictionary[StringName, float] = {}
var aside_k: float
var slide_k: float
var lean_ticks: int
## Metres a tick.
var ease_m: float
var carry_m: float
var carry_ticks: int


static func shared() -> SolidRules:
	if _shared == null:
		_shared = from_table(DataTable.open(TABLE, SCHEMA))
	return _shared


static func from_table(t: DataTable) -> SolidRules:
	var r: SolidRules = SolidRules.new()
	var sizes: Dictionary = t.object(t.raw, "sizes")
	r.rivet_m = t.num(sizes, "rivet_m")
	r.person_m = t.num(sizes, "person_m")
	r.robot_m = t.num(sizes, "robot_m")
	var named: Dictionary = t.object(sizes, "kinds")
	for id: String in named:
		r.kinds[StringName(id)] = t.num(named, id)
	var m: Dictionary = t.object(t.raw, "motion")
	r.aside_k = t.num(m, "aside_k")
	r.slide_k = t.num(m, "slide_k")
	r.lean_ticks = CombatTuning.ticks(t.num(m, "lean_s"))
	r.ease_m = t.num(m, "ease_mps") * SimClock.TICK_DT
	r.carry_m = t.num(m, "carry_mps") * SimClock.TICK_DT
	r.carry_ticks = CombatTuning.ticks(t.num(m, "carry_s"))
	if not t.ok():
		Log.error("bodies", "solid_bodies.json: %s" % [t.errors()])
	return r


## The bodies.json class of a street enemy: a machine is a robot, whatever its row says.
static func class_of(h: Fighter) -> StringName:
	return ROBOT if h.machine else ArenaBodies.class_of(h)


## How far apart their centres are when `h` and Rivet touch.
func reach(h: Fighter) -> float:
	return rivet_m + kinds.get(h.archetype, robot_m if h.machine else person_m)


## Bolted to the ground (a turret): it never gives.
static func pinned(arena: CombatArena, h: Fighter) -> bool:
	return arena.squad_ai != null and arena.squad_ai.mounts.anchors.has(h)
