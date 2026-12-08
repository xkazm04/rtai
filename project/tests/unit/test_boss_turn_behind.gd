extends GutTest
## A Rivet standing behind a turning boss is answered (BossTurn, the `behind` habit): the read goes
## true in play, the table's snap row is picked for it, and the boss does not just spin forever.

const BOSSES: Array[StringName] = [&"king", &"kronk", &"krump", &"servo", &"torque"]


class Pick:
	extends RefCounted
	var id: StringName = &""
	var why: StringName = &""
	var behind: bool = false
	var row: StringName = &""


## The (phase, row) of `spec` that is a snap answer to a Rivet behind; row null if none.
class Answer:
	extends RefCounted
	var phase: int = 0
	var row: BossAttack = null


func _fight(boss: StringName, seed_n: int) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(boss)
	var f: BossFight = BossFight.new(spec, RngRegistry.new(seed_n).stream(spec.rng), Vector2.ZERO)
	if f.moves is KingMoves:
		(f.moves as KingMoves).arm(f, KingDuel.shipped())  # the duel kit lays King's rows
	elif f.moves is ServoMoves:
		f.moves.bind(f, RngRegistry.new(seed_n))
		var m: ServoMoves = f.moves as ServoMoves
		m.duel = ServoDuel.shipped()
		m.duel.apply(f)
	return f


func _answer(spec: BossSpec) -> Answer:
	var out: Answer = Answer.new()
	for p: int in spec.phases.size():
		for id: StringName in spec.phases[p].attacks:
			var a: BossAttack = spec.attacks.get(id)
			if a != null and a.snap and a.answers.get(BossHabits.BEHIND, 0.0) > 0.0:
				out.phase = p
				out.row = a
				return out
	return out


## Rivet stands still behind the boss at the row's own range; what the boss starts first.
func _first_pick(boss: StringName, seed_n: int) -> Pick:
	var f: BossFight = _fight(boss, seed_n)
	var found: Answer = _answer(f.spec)
	var a: BossAttack = found.row
	f.start(found.phase)
	f.brain = BossBrain.new(f, RngRegistry.new(seed_n).stream(&"turn_behind"))
	f.body.facing = Vector2.RIGHT
	var at: Vector2 = f.body.pos + Vector2(-clampf(3.0, a.min_m + 0.2, a.max_m - 0.2), 0.0)
	var out: Pick = Pick.new()
	out.row = a.id
	for i: int in 400:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, at, 0.5)
		out.behind = out.behind or f.brain.seen.behind
		if f.state == BossFight.State.WINDUP:
			out.id = f.attack.id
			out.why = f.brain.why
			break
	return out


func test_every_boss_has_a_behind_row_in_some_phase() -> void:
	for boss: StringName in BOSSES:
		assert_not_null(_answer(_fight(boss, 1).spec).row, str(boss))


func test_the_behind_read_becomes_true_and_a_boss_starts_a_blow() -> void:
	for boss: StringName in BOSSES:
		var r: Pick = _first_pick(boss, 11)
		assert_true(r.behind, "%s: the read saw Rivet behind" % boss)
		assert_ne(r.id, &"", "%s starts a blow" % boss)


func test_the_snap_row_is_what_a_boss_picks_for_a_rivet_behind() -> void:
	for boss: StringName in BOSSES:
		var hits: int = 0
		for s: int in 12:
			var r: Pick = _first_pick(boss, 100 + s)
			hits += 1 if (r.id == r.row or r.why == BossHabits.BEHIND) else 0
		gut.p("%s behind-answer picks: %d/12" % [boss, hits])
		assert_gte(hits, 7, "%s answers a Rivet behind most of the time" % boss)
