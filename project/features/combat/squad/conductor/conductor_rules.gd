class_name ConductorRules
extends RefCounted
## squad_conductor.json (gtai.squad_conductor/1): the beat of a group fight, in ticks and metres,
## and the plans a tactic may name. Read once.

const TABLE: String = "res://data/tables/squad_conductor.json"
const SCHEMA: String = "gtai.squad_conductor/1"
const PRESS: StringName = &"press"

static var _shipped: ConductorRules = null

var beat: int = 39
var rest: int = 60
var earned: int = 108
var dodged: int = 72
var hush: int = 42
var recoil: int = 24
var pin: int = 30
var cue: int = 72
var patience: int = 90
var balk: int = 18
var few: int = 4
var boss_beat: int = 30  # n45: BossBeat
var boss_cue: int = 24
var ready_m: float = 2.5
var recoil_m: float = 5.0
var wait_m: float = 1.5
var body_m: float = 0.7
var side_rad: float = 1.05
var plans: Dictionary[StringName, Plan] = {}


## Who is preferred to open a phrase and where the next attacker stands.
class Plan:
	extends RefCounted
	var lead: StringName = &"any"
	var follow: StringName = &"any"


static func shipped() -> ConductorRules:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> ConductorRules:
	var r: ConductorRules = ConductorRules.new()
	var row: Dictionary = t.object(t.raw, "rules")
	r.beat = CombatTuning.ticks(t.num(row, "beat_s"))
	r.rest = CombatTuning.ticks(t.num(row, "rest_s"))
	r.earned = CombatTuning.ticks(t.num(row, "earned_s"))
	r.dodged = CombatTuning.ticks(t.num(row, "dodged_s"))
	r.hush = CombatTuning.ticks(t.num(row, "hush_s"))
	r.recoil = CombatTuning.ticks(t.num(row, "recoil_s"))
	r.pin = CombatTuning.ticks(t.num(row, "pin_s"))
	r.cue = CombatTuning.ticks(t.num(row, "cue_s"))
	r.patience = CombatTuning.ticks(t.num(row, "patience_s"))
	r.balk = CombatTuning.ticks(t.num(row, "balk_s"))
	r.few = t.integer(row, "few")
	r.boss_beat = CombatTuning.ticks(t.num(row, "boss_beat_s"))
	r.boss_cue = CombatTuning.ticks(t.num(row, "boss_cue_s"))
	r.ready_m = t.num(row, "ready_m")
	r.recoil_m = t.num(row, "recoil_m")
	r.wait_m = t.num(row, "wait_m")
	r.body_m = t.num(row, "body_m")
	r.side_rad = t.num(row, "side_rad")
	for item: Variant in t.array(t.raw, "plans"):
		var raw: Dictionary = item if item is Dictionary else {}
		var plan: Plan = Plan.new()
		plan.lead = StringName(t.text(raw, "lead"))
		plan.follow = StringName(t.text(raw, "follow"))
		r.plans[StringName(t.text(raw, "id"))] = plan
	if not t.errors().is_empty():
		Log.error("conductor", str(t.errors()))
	return r


## How many commits a phrase holds with `attackers` alive that can make one.
func size(attackers: int) -> int:
	if attackers <= 1:
		return attackers
	return 2 if attackers <= few else 3
