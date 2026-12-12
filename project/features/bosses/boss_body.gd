class_name BossBody
extends RefCounted
## n38 core: data/tables/boss_body.json (gtai.boss_body/1), the boss's body against Rivet's hands
## and the boss camera, one line per boss.
## - `shove_k`: the share of every push his body takes (Fighter.shove_k, read by Rivet's melee
##   shove, a round's recoil in FightShove and HitLink's knock): 1 = all of it, as any body; a boss
##   bigger than Rivet takes less, so his fists do not slide him across the floor. `phases.<id>`
##   overrides it for one phase (King's throne-car 0, the Krump general out of his suit 1). Set
##   every tick under --boss-brain (BossBrain.tick); with the flag off every body takes 1.
## - `drawn_h_m`: how far up the screen his drawing reaches above his ground point (BossCam keeps
##   it under the boss bar); absent = BossCam.BOSS_TOP_M.
## - `shrug_s`: under --boss-brain a stun shorter than this does not daze him (BossHook): a gun
##   round's flinch cannot stop a tell, so a stream of rounds cannot lock him.
## This replaces n37's two mechanisms (King's KingDuel shove_foot / shove_car, Kronk's
## FightShove.mass_k / kronk.json shoved_k) with one.

const PATH: String = "res://data/tables/boss_body.json"
const SCHEMA: String = "gtai.boss_body/1"

static var _shared: BossBody = null

## Per boss: its keys (shove_k, drawn_h_m), and per phase id the keys that phase overrides.
var rows: Dictionary[StringName, Dictionary] = {}
var phases: Dictionary[StringName, Dictionary] = {}


static func shipped() -> BossBody:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
	return _shared


static func from_table(t: DataTable) -> BossBody:
	var b: BossBody = BossBody.new()
	var bosses: Dictionary = t.object(t.raw, "bosses")
	for k: Variant in bosses.keys():
		var id: StringName = StringName(str(k))
		var row: Dictionary = bosses[k]
		b.rows[id] = _keys(t, row)
		var by: Dictionary[StringName, Dictionary] = {}
		var ph: Dictionary = BossAttack.opt_object(row, "phases")
		for p: Variant in ph.keys():
			by[StringName(str(p))] = _keys(t, t.object(ph, str(p)))
		b.phases[id] = by
	if not t.ok():
		Log.warn("bosses", "boss_body.json: %s" % ", ".join(t.errors()))
	return b


static func _keys(t: DataTable, row: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key: String in ["shove_k", "drawn_h_m", "shrug_s"]:
		if row.has(key):
			out[key] = t.num(row, key)
	return out


## Boss `id`'s `key` in phase `phase`: the phase's own, else the boss's, else `fallback`.
func value(id: StringName, phase: StringName, key: String, fallback: float) -> float:
	var by: Dictionary = phases.get(id, {})
	var own: Dictionary = by.get(phase, {})
	var row: Dictionary = rows.get(id, {})
	var v: float = own.get(key, row.get(key, fallback))
	return v


## The share of a push boss `id` takes in phase `phase` (1 without a line).
func shove_k(id: StringName, phase: StringName) -> float:
	return value(id, phase, "shove_k", 1.0)


## How far up the screen boss `id` is drawn in phase `phase`, metres (`fallback` without a line).
func drawn_h_m(id: StringName, phase: StringName, fallback: float) -> float:
	return value(id, phase, "drawn_h_m", fallback)


## The id of the phase fight `f` is in (&"" past the last).
static func phase_of(f: BossFight) -> StringName:
	return f.spec.phases[f.phase].id if f.phase < f.spec.phases.size() else &""


## BossHook's daze check: a stun of `ticks` on the body does not daze fight `f` (its script's own
## shrugs(), or under the brain one shorter than its table `shrug_s`).
static func shrugs(f: BossFight, ticks: int) -> bool:
	if f.moves.shrugs(ticks):
		return true
	var shrug_s: float = shipped().value(f.spec.id, phase_of(f), "shrug_s", 0.0)
	return f.brain != null and ticks < BossAttack.ticks(shrug_s)


## BossBrain.tick: the fight's body takes its table share of every push in the phase it is in.
static func apply(f: BossFight) -> void:
	f.body.shove_k = shipped().shove_k(f.spec.id, phase_of(f))
