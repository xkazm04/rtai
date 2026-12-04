class_name BossPoolTuning
extends RefCounted
## One boss's row of data/tables/boss_pools.json, seconds turned into 60 Hz ticks.

const TABLE: String = "res://data/tables/boss_pools.json"
const SCHEMA: String = "gtai.boss_pools/1"

var warn: int = 60
var live: int = 600
var dry: int = 60
var spread: int = 300
var first_m: float = 1.5
var full_m: float = 3.0
var bite: float = 0.0
var bite_every: int = 30
var grace: int = 15
var short_hp: float = 0.0
var exit_m: float = 4.0
var open_min: float = 0.7
var cover_max: Array[float] = []


## The boss's row, or null when he leaves no pools.
static func shipped(boss_id: StringName) -> BossPoolTuning:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var row: Dictionary = BossAttack.opt_object(t.object(t.raw, "bosses"), String(boss_id))
	if row.is_empty():
		return null
	var p: BossPoolTuning = BossPoolTuning.new()
	p.warn = BossAttack.ticks(t.num(row, "warn_s"))
	p.live = BossAttack.ticks(t.num(row, "live_s"))
	p.dry = BossAttack.ticks(t.num(row, "dry_s"))
	p.spread = maxi(BossAttack.ticks(t.num(row, "spread_s")), 1)
	p.first_m = t.num(row, "first_m")
	p.full_m = t.num(row, "full_m")
	p.bite = t.num(row, "bite")
	p.bite_every = maxi(BossAttack.ticks(t.num(row, "bite_every_s")), 1)
	p.grace = BossAttack.ticks(t.num(row, "grace_s"))
	p.short_hp = t.num(row, "short_hp")
	p.exit_m = t.num(row, "exit_m")
	p.open_min = t.num(row, "open_min")
	for v: Variant in t.array(row, "cover_max"):
		p.cover_max.append(t.num({"v": v}, "v"))
	if t.ok():
		return p
	Log.warn("bosses", "pools of %s: %s" % [boss_id, ", ".join(t.errors())])
	return null


func cover(phase: int) -> float:
	return cover_max[clampi(phase, 0, cover_max.size() - 1)] if not cover_max.is_empty() else 0.0
