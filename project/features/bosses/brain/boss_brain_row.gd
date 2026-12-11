class_name BossBrainRow
extends RefCounted
## The --boss-brain keys of a bosses.json attack row (all optional; absent = today's behaviour):
## answers, follows, punishes, lead_s, snap, tier, blockable, guard_drain, knock_m.


static func apply(a: BossAttack, row: Dictionary) -> void:
	var answers: Dictionary = BossAttack.opt_object(row, "answers")
	for k: Variant in answers.keys():
		a.answers[StringName(str(k))] = BossAttack.opt(answers, str(k), 0.0)
	var follows: Variant = row.get("follows")
	if follows is Array:
		for v: Variant in follows:
			var link: Dictionary = v if v is Dictionary else {}
			var id: StringName = StringName(str(link.get("id", "")))
			a.follows[id] = BossAttack.ticks(BossAttack.opt(link, "within_s", 0.0))
	var punishes: Variant = row.get("punishes")
	if punishes is Array:
		for v: Variant in punishes:
			a.punishes.append(StringName(str(v)))
	a.lead = BossAttack.ticks(BossAttack.opt(row, "lead_s", 0.0))
	a.snap = row.get("snap", false) == true
	a.tier = StringName(str(row.get("tier", "")))
	a.blockable = row.get("blockable", false) == true
	a.guard_drain = BossAttack.opt(row, "guard_drain", -1.0)
	a.knock_m = BossAttack.opt(row, "knock_m", 0.0)
