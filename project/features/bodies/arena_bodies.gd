class_name ArenaBodies
extends RefCounted
## Rivet against the fighters of a CombatArena (quest 1's stage, outside the city sim): after
## the arena step, every live hostile overlapping Rivet is resolved by the body table through
## BodyContact, so he never ends a tick inside one. Every arena hostile today is a human (the
## dock guards and quartermaster Mertz, "a human (1 hp)"), so Rivet always wins: a walk shoves,
## a run knocks them back by the rule's knockback (the arena has no lying-down state yet: the
## combat lane owns that). A fighter that names its own `body_class` (a boss: `boss`, its robot
## adds: `robot`, through bosses.json) meets Rivet as that class: both block him.

static var _table: BodyTable = null


static func table() -> BodyTable:
	if _table == null:
		_table = BodyTable.load_default()
	return _table


static func class_of(f: Fighter) -> StringName:
	if f.kind == Fighter.Kind.RIVET:
		return RivetBody.CLASS
	return f.body_class if f.body_class != &"" else RivetBody.PERSON


## Resolves Rivet (moving at rivet_vel m/s this tick) against every live hostile; returns the
## number of contacts. `clear` takes a spot of his out of the stage's walls (n44 solid).
static func resolve(arena: CombatArena, rivet_vel: Vector2, clear: Callable = Callable()) -> int:
	var t: BodyTable = table()
	var n: int = 0
	var from: Vector2 = arena.rivet.pos - rivet_vel * SimClock.TICK_DT
	if arena.settle != null:  # n43 hunt
		arena.settle.slide([arena.rivet])
		arena.settle.slide(arena.hostiles)
	if not arena.rivet.alive():
		return 0
	if arena.solid != null:  # n44 solid: the street's enemies; bosses stay below
		n += arena.solid.step(arena, from, clear)
	for h: Fighter in arena.hostiles:
		if not h.alive() or (arena.solid != null and SolidBodies.covers(h)):
			continue
		var c: BodyContact = BodyContact.resolve(
			t, RivetBody.CLASS, class_of(h), PackedVector2Array([arena.rivet.pos, h.pos]), rivet_vel
		)
		if c.result == &"":
			continue
		n += 1
		var settle: BodySettle = arena.settle  # n43 hunt: never through a wall
		arena.rivet.pos = settle.clear_of(arena, c.a_pos, rivet_vel) if settle else c.a_pos
		h.pos = c.b_pos
		if c.knockback_m > 0.0:
			var by: Vector2 = (c.b_pos - c.a_pos).normalized() * c.knockback_m
			if arena.settle != null:  # n43 hunt: a slide, as the table says
				arena.settle.throw(h, by)
			else:
				h.pos += by
	return n
