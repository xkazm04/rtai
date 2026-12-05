class_name BossBrainTable
extends RefCounted
## data/tables/boss_brain.json (schema gtai.boss_brain/1) in ticks and per-tick steps: the habit
## thresholds and half-lives, the opening window, the guard's chip and drain, the finisher.

const PATH: String = "res://data/tables/boss_brain.json"
const SCHEMA: String = "gtai.boss_brain/1"

static var _shared: BossBrainTable = null

## The level a habit must reach to count.
var level_floor: float = 0.0
## Per habit: the level gained per tick while it holds, and the share kept per tick after.
var rise: Dictionary[StringName, float] = {}
var keep: Dictionary[StringName, float] = {}
## The `when` block's numbers by key.
var when: Dictionary[String, float] = {}
var opening: int = 0
var chip_k: float = 0.0
var drain_per_hp: float = 0.0
var finish_hp: float = 0.0
var finish_hit: int = 0
var finish_safe: int = 0
var finish_tail: int = 0
var strafe_flip: int = 1
var strafe_cut_dps: float = 0.0
var far_m: float = 0.0


static func shipped() -> BossBrainTable:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
	return _shared


static func from_table(t: DataTable) -> BossBrainTable:
	var b: BossBrainTable = BossBrainTable.new()
	b.level_floor = t.num(t.raw, "floor")
	var habits: Dictionary = t.object(t.raw, "habits")
	for id: StringName in BossHabits.IDS:
		var row: Dictionary = t.object(habits, String(id))
		b.rise[id] = SimClock.TICK_DT / maxf(t.num(row, "rise_s"), SimClock.TICK_DT)
		b.keep[id] = pow(0.5, SimClock.TICK_DT / maxf(t.num(row, "half_life_s"), SimClock.TICK_DT))
	var w: Dictionary = t.object(t.raw, "when")
	for k: Variant in w.keys():
		b.when[str(k)] = t.num(w, str(k))
	b.opening = BossAttack.ticks(t.num(t.raw, "opening_s"))
	var guard: Dictionary = t.object(t.raw, "guard")
	b.chip_k = t.num(guard, "chip_k")
	b.drain_per_hp = t.num(guard, "drain_per_hp")
	var fin: Dictionary = t.object(t.raw, "finish")
	b.finish_hp = t.num(fin, "hp")
	b.finish_hit = BossAttack.ticks(t.num(fin, "hit_s"))
	b.finish_safe = BossAttack.ticks(t.num(fin, "safe_s"))
	b.finish_tail = BossAttack.ticks(t.num(fin, "tail_s"))
	var moves: Dictionary = t.object(t.raw, "moves")
	b.strafe_flip = maxi(BossAttack.ticks(t.num(moves, "strafe_flip_s")), 1)
	b.strafe_cut_dps = t.num(moves, "strafe_cut_dps")
	b.far_m = t.num(t.object(t.raw, "meter"), "far_m")
	if not t.ok():
		Log.warn("bosses", "boss_brain.json: %s" % ", ".join(t.errors()))
	return b
