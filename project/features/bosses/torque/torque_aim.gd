class_name TorqueAim
extends RefCounted
## BossSpec normally freezes a tell up front and BossBrain immediately locks any lead.
## In this duel the lead is part of tracking, up to the visible plant. BossFight still
## owns the lock and the leap onto it. A phase change never shifts an existing target.

var _lead: Dictionary[StringName, int] = {}


## Per-fight attack rows. Read the authored aim_lock_s before BossSpec's global override.
func configure(f: BossFight) -> void:
	if not _lead.is_empty():
		return
	var t: DataTable = DataTable.open(BossSpec.TABLE, BossSpec.SCHEMA)
	var boss: Dictionary = t.object(t.object(t.raw, "bosses"), String(f.spec.id))
	var rows: Dictionary = t.object(boss, "attacks")
	for id: StringName in f.spec.attacks:
		var a: BossAttack = f.spec.attacks[id]
		var row: Dictionary = t.object(rows, String(id))
		a.lock = mini(BossAttack.ticks(t.num(row, "aim_lock_s")), a.windup)
		_lead[id] = a.lead
		a.lead = 0


func follow(f: BossFight, target: Vector2, short_m: float) -> void:
	if f.brain == null or not _lead.has(f.attack.id):
		BossTurn.track(f, target)
		return
	var lead: int = _lead[f.attack.id]
	var velocity: Vector2 = f.brain.seen.vel.limit_length(f.spec.move_mps)
	BossTurn.track(f, target + velocity * (SimClock.TICK_DT * lead))
	if f.attack.id == TorqueMoves.SPIN:
		land_short(f, short_m)


## Keep his weight on Rivet's near side. The preview and the locked ring agree.
static func land_short(f: BossFight, short_m: float) -> void:
	var to: Vector2 = f.origin - f.body.pos
	f.origin -= to.limit_length(short_m)
