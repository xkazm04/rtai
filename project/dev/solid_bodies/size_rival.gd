extends SolidBodies
## n44 solid, the approach that was tried against SolidBodies: today's resolver (one pass, Rivet
## always the one who walks in, the overlap split by mass) with the fight's own body sizes and
## robots as robots. Kept for the comparison: `--solid-arms=rival` on the gauge.


func step(arena: CombatArena, from: Vector2, _clear: Callable) -> int:
	var table: BodyTable = ArenaBodies.table()
	var vel: Vector2 = (arena.rivet.pos - from) / SimClock.TICK_DT
	touching = 0
	for h: Fighter in arena.hostiles:
		if not covers(h) or not h.alive():
			continue
		var to: Vector2 = h.pos - arena.rivet.pos
		var gap: float = rules.reach(h) - to.length()
		if gap <= 0.0:
			continue
		touching += 1
		var n: Vector2 = to.normalized() if to != Vector2.ZERO else Vector2.RIGHT
		var who: StringName = SolidRules.class_of(h)
		var rule: BodyRule = table.rule(RivetBody.CLASS, who)
		var got: StringName = rule.result(vel.dot(n), table.run_mps(RivetBody.CLASS))
		var share: float = table.share(RivetBody.CLASS, who) if got == &"shove" else 0.0
		if got == &"knockdown":
			share = 1.0
			arena.settle.throw(h, n * rule.knockback_m)
		h.pos += n * gap * share
		arena.rivet.pos -= n * gap * (1.0 - share)
	return touching
