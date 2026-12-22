extends GutTest
## n43 --hunters-n43: the squad reads how he fights (SquadHabits) and picks another of its own
## tactics (SquadPlaybook), tells it, drops it when he changes, and never attacks in greater number.

const SENSES: PackedStringArray = [
	"--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-n43=on"
]
const ON: PackedStringArray = [
	"--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-n43=on", "--hunters-plans=on"
]
const STREET: Rect2 = Rect2(-30, -20, 60, 40)


func before_each() -> void:
	LaunchArgs.parse(ON)


func after_each() -> void:
	LaunchArgs.parse()


func _arena(at: PackedVector2Array) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	var none: Array[Rect2] = []
	arena.guard_map = GuardRouteMap.new(STREET, none, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.bounds = STREET.grow(-2.0)
	arena.rivet.hp = 100000
	arena.rivet.max_hp = 100000
	for p: Vector2 in at:
		var foe: Fighter = arena.squad_ai.spawn_member(arena, p, &"patrol_cop")
		foe.pos = p
		foe.hp = 100000
	return arena


## Runs `ticks` more; `move` returns his next position from (arena, tick).
func _play(arena: CombatArena, ticks: int, move: Callable) -> void:
	var from: int = arena.tick + 1
	for tick: int in range(from, from + ticks):
		var next: Vector2 = move.call(arena, tick)
		arena.rivet.pos = next
		arena.step(tick)


func _stand(arena: CombatArena, _tick: int) -> Vector2:
	return arena.rivet.pos


## Always moving, and never nearer than nine metres: the men are kept behind him.
func _circle(arena: CombatArena, tick: int) -> Vector2:
	var next: Vector2 = Vector2.from_angle(tick * 4.0 * SimClock.TICK_DT / 8.0) * 8.0
	var run: Vector2 = arena.rivet.pos.direction_to(next)
	for i: int in arena.hostiles.size():
		arena.hostiles[i].pos = next - run.rotated(0.4 * (i - 1)) * 9.0
	return next


func _nearest(arena: CombatArena) -> Fighter:
	var near: Fighter = arena.hostiles[0]
	for h: Fighter in arena.hostiles:
		if h.pos.distance_to(arena.rivet.pos) < near.pos.distance_to(arena.rivet.pos):
			near = h
	return near


func _charge(arena: CombatArena, _tick: int) -> Vector2:
	var near: Fighter = _nearest(arena)
	if near.pos.distance_to(arena.rivet.pos) < 1.4:
		return arena.rivet.pos
	return arena.rivet.pos.move_toward(near.pos, 6.0 * SimClock.TICK_DT)


func _book(arena: CombatArena) -> SquadPlaybook:
	return arena.squad_ai.pit.tactics.playbook


func test_flag_off_has_no_playbook() -> void:
	LaunchArgs.parse(["--n42=on", "--n41=on", "--n40=on", "--n39=on"])
	assert_null(_arena([Vector2(9, 0)]).squad_ai.pit.tactics.playbook)


func test_standing_still_is_answered_by_a_flush() -> void:
	var arena: CombatArena = _arena([Vector2(10, 0), Vector2(11, 3), Vector2(11, -3)])
	_play(arena, 900, _stand)
	assert_eq(_book(arena).plan, SquadPlaybook.FLUSH)
	assert_eq(_book(arena).call.calls, 0, "nobody goes, so nobody calls it")
	assert_eq(_book(arena).shout.said, 0)


func test_a_kiter_is_cut_off() -> void:
	var arena: CombatArena = _arena([Vector2(12, 0), Vector2(12, 4), Vector2(12, -4)])
	_play(arena, 700, _circle)
	assert_eq(_book(arena).habits.now, SquadHabits.KITE, str(_book(arena).habits.share))
	assert_eq(_book(arena).plan, SquadPlaybook.CUT_OFF)
	assert_gt(_book(arena).call.calls, 0, "the order is called")
	assert_eq(_book(arena).shout.key, &"SQUAD__CUT_OFF")


func test_a_rusher_is_given_ground() -> void:
	var arena: CombatArena = _arena([Vector2(14, 0), Vector2(-14, 4), Vector2(0, -14)])
	_play(arena, 900, _charge)
	assert_eq(_book(arena).habits.now, SquadHabits.RUSH, str(_book(arena).habits.share))
	assert_eq(_book(arena).plan, SquadPlaybook.GIVE)


func test_a_changed_habit_drops_the_plan() -> void:
	var arena: CombatArena = _arena([Vector2(12, 0), Vector2(12, 4), Vector2(12, -4)])
	_play(arena, 900, _stand)
	assert_eq(_book(arena).plan, SquadPlaybook.FLUSH)
	_play(arena, 900, _circle)
	assert_ne(_book(arena).plan, SquadPlaybook.FLUSH, str(_book(arena).habits.share))


func test_a_plan_never_adds_an_attacker() -> void:
	var posts: PackedVector2Array = []
	for i: int in 9:
		@warning_ignore("return_value_discarded")
		posts.append(Vector2.from_angle(TAU * i / 9.0) * 10.0)
	var arena: CombatArena = _arena(posts)
	var most: int = 0
	for _n: int in 900:
		_play(arena, 1, _stand)
		var held: int = 0
		for e: EnemyAgent in arena.squad_ai.pit.agents:
			held += int(e.token and not e.melee())
		most = maxi(most, held)
	assert_ne(_book(arena).plan, SquadPlaybook.RING)
	assert_lte(most, EnemySquad.shooter_slots(arena.squad_ai.pit.roster, 9))


func test_a_lone_man_has_no_plan() -> void:
	var arena: CombatArena = _arena([Vector2(10, 0)])
	_play(arena, 900, _stand)
	assert_eq(_book(arena).plan, SquadPlaybook.RING)


## Men with a signature move of their own never took SquadTurtle's run: the slots move them.
func test_a_plan_with_a_far_side_stands_men_on_both_sides() -> void:
	var arena: CombatArena = _arena([])
	var book: SquadPlaybook = _book(arena)
	book.plan = SquadPlaybook.BEHIND
	book._back = PI
	var open: PackedFloat32Array = SquadSlots.open_bearings(arena.squad_ai.pit, arena.guard_map)
	var kept: PackedFloat32Array = book.bearings(open, 4)
	var far: int = 0
	for k: int in 4:
		far += int(absf(angle_difference(SquadSlots._pick(kept, 0, k, 4), PI)) < PI * 0.5)
	assert_between(far, 1, 3)
	for a: float in kept:
		assert_gt(absf(cos(a)), 0.3, "nobody stands beside him")


## SWAT have a signature move; the called run takes them all the same, and half of them stay.
func test_a_called_run_sends_men_with_a_move_of_their_own() -> void:
	var arena: CombatArena = _arena([])
	for p: Vector2 in [Vector2(9, 1), Vector2(10, -2), Vector2(11, 3), Vector2(11, -4)]:
		var foe: Fighter = arena.squad_ai.spawn_member(arena, p, &"swat")
		foe.pos = p
		foe.hp = 100000
	_play(arena, 900, _stand)
	assert_eq(_book(arena).plan, SquadPlaybook.FLUSH)
	_play(arena, 600, _stand)
	var far: int = 0
	for h: Fighter in arena.hostiles:
		far += int(h.pos.x < 0.0)
	assert_between(far, 1, 3, "one group each side of him")


func test_a_stand_off_ends_with_the_gunman_coming_in() -> void:
	var arena: CombatArena = _arena([Vector2(9, 0)])
	_play(arena, 1, _stand)
	var pit: EnemyPit = arena.squad_ai.pit
	var mind: SquadMind = arena.squad_ai.minds[arena.hostiles[0].id]
	var end: SquadStandoff = SquadStandoff.new()
	pit.rivet_pos = arena.rivet.pos
	for tick: int in range(2, SquadStandoff.WAIT_TICKS + 2):
		pit.tick = tick
		end.note(arena, pit, 0)
	assert_false(end.velocity(mind, pit, arena.guard_map).is_finite(), "not before the wait")
	pit.tick += 5
	end.note(arena, pit, 0)
	assert_lt(end.velocity(mind, pit, arena.guard_map).x, 0.0, "he walks in")
	arena.rivet.hurt_tick = pit.tick
	pit.tick += 1
	end.note(arena, pit, 0)
	assert_false(end.velocity(mind, pit, arena.guard_map).is_finite(), "the first hit ends it")


## `--n43=on` is every lane's -n43 flag. The plans are the owner's own choice on top of it.
func test_the_night_umbrella_leaves_the_plans_off() -> void:
	LaunchArgs.parse(PackedStringArray(["--n43=on"]))
	assert_true(LaunchArgs.on(SquadMemory.FLAG), "the senses come with the night")
	assert_false(LaunchArgs.on(SquadPlaybook.FLAG), "the plans do not")
	var tactics: SquadTactics = _arena([Vector2(9, 0)]).squad_ai.pit.tactics
	assert_not_null(tactics.memory)
	assert_null(tactics.playbook)
	LaunchArgs.parse(PackedStringArray(["--n43=on", "--hunters-plans=on"]))
	assert_not_null(_arena([Vector2(9, 0)]).squad_ai.pit.tactics.playbook, "asked for by name")


func test_plans_without_senses_are_no_plans() -> void:
	LaunchArgs.parse(["--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-plans=on"])
	assert_null(_arena([Vector2(9, 0)]).squad_ai.pit.tactics.playbook)


func test_senses_alone_name_no_plan_to_the_conductor() -> void:
	LaunchArgs.parse(SENSES + PackedStringArray(["--conductor-n43=on"]))
	var arena: CombatArena = _arena([Vector2(10, 0), Vector2(11, 3), Vector2(11, -3)])
	var before: StringName = arena.squad_ai.pit.conductor.plan()
	_play(arena, 900, _stand)
	assert_eq(arena.squad_ai.pit.conductor.plan(), before)
