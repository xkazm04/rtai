class_name KrumpDuelRows
extends RefCounted
## The n37 duel's changes to Krump's shared row (krump.json `duel_rows`), laid over his fight's
## spec only under --boss-brain, so with the flag off he is the base fight to the byte. An attack
## row is merged over its bosses.json row and parsed again (BossAttack.from_row; d8 lock kept,
## except for a row that names its own aim_lock_s: n38, the suit's fists track until it); a
## phase row sets that phase's hp_below. Called at every phase entry (KrumpMoves); it rebuilds
## from the shipped rows each time, so calling it again changes nothing.


static func apply(f: BossFight, rows: Dictionary) -> void:
	if rows.is_empty():
		return
	var t: DataTable = DataTable.open(BossSpec.TABLE, BossSpec.SCHEMA)
	var boss: Dictionary = t.object(t.object(t.raw, "bosses"), String(f.spec.id))
	var base: Dictionary = t.object(boss, "attacks")
	var atk: Dictionary = BossAttack.opt_object(rows, "attacks")
	for k: Variant in atk.keys():
		var row: Dictionary = t.object(base, str(k)).duplicate()
		row.merge(BossAttack.opt_object(atk, str(k)), true)
		var a: BossAttack = BossAttack.from_row(t, str(k), row)
		var own_lock: bool = BossAttack.opt_object(atk, str(k)).has("aim_lock_s")  # n38 gap 2
		if t.raw.get("aim_lock_at_windup", false) == true and not own_lock:
			a.lock = a.windup
		f.spec.attacks[StringName(str(k))] = a
	var phases: Dictionary = BossAttack.opt_object(rows, "phases")
	for p: BossSpec.Phase in f.spec.phases:
		var row: Dictionary = BossAttack.opt_object(phases, String(p.id))
		p.hp_below = BossAttack.opt(row, "hp_below", p.hp_below)
