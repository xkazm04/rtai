class_name KronkDuel
extends RefCounted
## Kronk's duel numbers (kronk.json `duel`), applied to the fight's own copy of his row and
## only under --boss-brain: with the flag off bosses.json's kronk fights exactly as on the base.
## `rows` replaces a row's tell, recovery, punish window or damage; `extra` rows (in bosses.json
## but in no phase) join every phase's list right after `after`.


static func apply(f: BossFight, t: KronkTuning) -> void:
	for key: Variant in t.duel_stance:  # in place: BossStance reads the row it was given live
		f.spec.stance[key] = t.duel_stance[key]
	for id: StringName in t.duel_rows:
		var a: BossAttack = f.spec.attacks.get(id)
		var row: Dictionary = t.duel_rows[id]
		if a == null:
			continue
		a.windup = BossAttack.ticks(BossAttack.opt(row, "windup_s", a.windup * SimClock.TICK_DT))
		a.recovery = BossAttack.ticks(
			BossAttack.opt(row, "recovery_s", a.recovery * SimClock.TICK_DT)
		)
		a.punish = BossAttack.ticks(BossAttack.opt(row, "punish_s", a.punish * SimClock.TICK_DT))
		a.damage = BossAttack.opt(row, "damage", a.damage)
	for phase: BossSpec.Phase in f.spec.phases:
		for id: StringName in t.duel_extra:
			if f.spec.attacks.has(id) and not phase.attacks.has(id):
				@warning_ignore("return_value_discarded")
				phase.attacks.insert(phase.attacks.find(t.duel_after) + 1, id)
