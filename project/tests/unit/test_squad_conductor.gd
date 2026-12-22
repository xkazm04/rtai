extends GutTest
## n43 --conductor-n43: group attacks arrive as phrases, and a timed parry earns a gap.

var arena: CombatArena
var guard: PlayerGuard
var conductor: SquadConductor
var landed: Array[int] = []
var now: int


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(5).stream(&"combat"))
	arena.duel = Duel.make(true, false)
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	conductor = SquadConductor.new()
	arena.squad_ai.pit.conductor = conductor
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	arena.rivet.hp = 100000.0
	arena.rivet.max_hp = 100000.0
	landed.clear()
	now = 0
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(
		func(who: Fighter, _hp: float, weapon: StringName, _at: Vector2, _k: float) -> void:
			if who == arena.rivet and EnemyRounds.is_melee(weapon):
				landed.append(arena.tick)
	)


func _foe(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	h.pos = at
	h.facing = at.direction_to(Vector2.ZERO)
	return h


func _ring(id: StringName, n: int) -> void:
	for i: int in n:
		@warning_ignore("return_value_discarded")
		_foe(id, Vector2.from_angle(TAU * i / n) * 3.0)


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func test_the_flag_decides_and_off_leaves_no_object() -> void:
	LaunchArgs.parse(["--conductor-n43=off"])
	assert_null(ArenaSquad.new(arena.guard_map).pit.conductor)
	LaunchArgs.parse(["--conductor-n43=on"])
	assert_not_null(ArenaSquad.new(arena.guard_map).pit.conductor)
	LaunchArgs.parse()


func test_a_ring_of_attackers_lands_a_beat_apart_then_rests() -> void:
	_ring(&"robot_thug", 6)
	for i: int in 1200:
		_tick()
	assert_gt(landed.size(), 6, "they do attack")
	var rests: int = 0
	var phrase: int = 1
	for i: int in range(1, landed.size()):
		var gap: int = landed[i] - landed[i - 1]
		assert_gte(gap, conductor.rules.beat, "no two blows inside a beat")
		if gap >= conductor.rules.rest:
			rests += 1
			phrase = 1
		else:
			phrase += 1
			assert_lte(phrase, 3, "a phrase holds three at most")
	assert_gt(rests, 1, "phrases are parted by rests")


func test_what_was_promised_is_when_it_lands() -> void:
	_ring(&"riot_cop", 4)
	for i: int in 900:
		_tick()
	assert_gt(conductor.calendar.arrived, 4)
	assert_eq(conductor.calendar.slip, 0, "a planted blow lands on the tick it was booked for")


## Parries the first blow: the guard goes up a few ticks before it lands.
func _parry_one() -> bool:
	for i: int in 600:
		var due: int = -1
		var facing: Vector2 = Vector2.RIGHT
		for h: Fighter in arena.hostiles:
			if conductor.calendar.has(h.id):
				due = conductor.calendar.due(h.id) if due < 0 else due
				facing = h.pos if conductor.calendar.due(h.id) == due else facing
		arena.rivet.facing = facing.normalized()
		_tick(due > 0 and due - now <= 3)
		if guard.perfect.timed > 0:
			return true
	return false


func test_a_parry_calls_the_rest_off_and_earns_the_gap() -> void:
	_ring(&"robot_thug", 6)
	assert_true(_parry_one(), "one blow was parried")
	var parried: int = now
	landed.clear()
	_tick()
	assert_eq(conductor.phase, SquadConductor.Phase.EARNED)
	for h: Fighter in arena.hostiles:
		assert_eq(h.swing_left, 0, "every raised arm came down")
	for i: int in 400:
		_tick()
	assert_gt(landed.size(), 0, "they come again")
	assert_gte(landed[0] - parried, conductor.rules.earned, "not before the gap is over")


func _dodge_one(before: int) -> bool:
	for i: int in 600:
		var due: int = 1000000
		for h: Fighter in arena.hostiles:
			if conductor.calendar.has(h.id):
				due = mini(due, conductor.calendar.due(h.id))
		arena.rivet.exposed = due - now > before
		_tick()
		if conductor.broken > 0:
			return true
		if conductor.calendar.arrived > 0:
			return false
	return false


func test_one_kept_waiting_for_its_beat_does_not_walk_into_him() -> void:
	var h: Fighter = _foe(&"robot_thug", Vector2(3, 0))
	var nearest: float = INF
	for i: int in 240:
		conductor.free_from = now + 1000  # on its cue, but no blow may land yet
		conductor.phase = SquadConductor.Phase.COMMIT
		_tick()
		nearest = minf(nearest, h.pos.length())
	assert_true(landed.is_empty())
	assert_lt(nearest, 2.0, "it does step up")
	assert_gt(nearest, h.radius_m + arena.rivet.radius_m, "their bodies do not overlap")


func test_a_blow_begun_on_top_of_him_draws_back_and_still_lands() -> void:
	var h: Fighter = _foe(&"robot_thug", Vector2(0.8, 0))
	while h.swing_left == 0 and now < 300:
		h.pos = Vector2(0.8, 0)  # he keeps on its toes until it swings
		_tick()
	while landed.is_empty() and now < 400:
		_tick()
	assert_gt(h.pos.length(), h.radius_m + arena.rivet.radius_m, "clear of his body")
	assert_eq(landed.size(), 1, "and the claw still reaches him")


func test_who_has_struck_steps_back_out() -> void:
	var foes: Array[Fighter] = [_foe(&"robot_thug", Vector2(1.7, 0))]
	foes.append(_foe(&"robot_thug", Vector2(-3.3, 0)))
	while landed.is_empty() and now < 600:
		_tick()
	assert_false(landed.is_empty())
	var reloads: bool = arena.squad_ai.minds[foes[0].id].agent.cooldown > 0
	var struck: Fighter = foes[0] if reloads else foes[1]
	for i: int in 45:
		_tick()
	assert_gt(struck.pos.length(), 2.2, "out of the way of the next one")


func test_a_perfect_dodge_breaks_the_phrase_and_an_early_roll_does_not() -> void:
	_ring(&"robot_thug", 6)
	assert_true(_dodge_one(3), "the blow went through the first frames of the roll")
	arena.rivet.exposed = true
	assert_eq(conductor.gap_until, now + conductor.rules.dodged)
	assert_false(conductor.hushed(now), "the guns do not fall silent for a dodge")
	var dodged: int = now
	landed.clear()
	for i: int in 400:
		_tick()
	assert_gte(landed[0] - dodged, conductor.rules.dodged - 1)
	before_each()
	_ring(&"robot_thug", 6)
	assert_false(_dodge_one(12), "rolled too early: untouched, but it bought nothing")


func test_the_ring_steps_back_from_a_parry_and_the_guns_fall_silent() -> void:
	_ring(&"robot_thug", 4)
	var gun: Fighter = _foe(&"patrol_cop", Vector2(9, 0))
	assert_true(_parry_one())
	var before: Dictionary[int, float] = {}
	for h: Fighter in arena.hostiles:
		before[h.id] = h.pos.length()
	var backed: int = 0
	for i: int in conductor.rules.recoil:
		_tick()
	for h: Fighter in arena.hostiles:
		backed += int(h != gun and h.pos.length() > before[h.id] + 0.2)
	assert_gte(backed, 2, "the ring opened")
	assert_true(conductor.hushed(now))
	assert_false(arena.squad_ai.minds[gun.id].agent.token, "no gun holds a token in the hush")


func test_whoever_has_no_part_waits_outside_its_own_reach() -> void:
	_ring(&"robot_thug", 6)
	var waiting: float = 0.0
	var seen: int = 0
	var struck: float = 0.0
	for i: int in 900:
		_tick()
		for h: Fighter in arena.hostiles:
			var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
			if now > 120 and conductor.part_of(e) == SquadConductor.Part.WAIT:
				waiting += h.pos.length()
				seen += 1
			elif h.swing_left == 1:
				struck = maxf(struck, h.pos.length())
	var arch: EnemyRoster.Archetype = arena.squad_ai.pit.roster.archetype(&"robot_thug")
	assert_gt(waiting / seen, arch.attack_m + 0.6, "the ring stands off")
	assert_between(struck, 0.1, arch.weapon.reach_m + arena.rivet.radius_m, "its blow connects")


func test_the_one_that_follows_steps_up_only_when_the_first_has_begun() -> void:
	_ring(&"robot_thug", 4)
	var early: int = 0
	var opened: int = 0
	for i: int in 900:
		_tick()
		for h: Fighter in arena.hostiles:
			var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
			if conductor.part_of(e) != SquadConductor.Part.LEAD or conductor.calendar.has(h.id):
				continue
			if conductor.holds_back(e):  # its blow has landed: the follower's turn
				continue
			opened += 1
			for o: Fighter in arena.hostiles:
				var other: EnemyAgent = arena.squad_ai.minds[o.id].agent
				if conductor.part_of(other) == SquadConductor.Part.FOLLOW and o != h:
					early += int(
						not conductor.calendar.has(o.id) and not conductor.holds_back(other)
					)
	assert_gt(opened, 0)
	assert_eq(early, 0, "while the opener walks in, its follower keeps to the ring")


func test_a_lone_attacker_is_not_made_to_wait_for_a_partner() -> void:
	@warning_ignore("return_value_discarded")
	_foe(&"robot_thug", Vector2(2.5, 0))
	for i: int in 400:
		_tick()
	assert_gt(landed.size(), 1)


func test_a_plan_and_a_hint_choose_who_opens_and_never_how_many() -> void:
	_ring(&"riot_cop", 3)
	var thug: Fighter = _foe(&"robot_thug", Vector2(0, 3))
	conductor.set_plan(&"cage", {thug.id: SquadConductor.Part.LEAD})
	assert_eq(conductor.plan(), &"cage")
	_tick()
	_tick()
	var agent: EnemyAgent = arena.squad_ai.minds[thug.id].agent
	assert_eq(conductor.part_of(agent), SquadConductor.Part.LEAD)
	conductor.set_plan(&"no_such_plan")
	assert_eq(conductor.plan(), &"cage", "an unknown plan changes nothing")


func test_a_blow_he_drew_on_himself_keeps_the_beat_and_the_gap() -> void:
	var e: EnemyAgent = arena.squad_ai.mind_for(_foe(&"robot_thug", Vector2(2, 0))).agent
	conductor.calendar.book(99, 200, 200)
	assert_false(conductor.may_answer(e, 210), "not onto another one's beat")
	assert_true(conductor.may_answer(e, 200 + conductor.rules.beat))
	conductor.gap_until = 100 + conductor.rules.earned
	conductor.calendar.wipe()
	assert_false(conductor.may_answer(e, 100 + conductor.rules.earned - 1), "he earned this gap")
	assert_true(conductor.may_answer(e, 100 + conductor.rules.earned))


func test_the_table_loads_with_every_plan() -> void:
	var r: ConductorRules = ConductorRules.shipped()
	for id: StringName in [&"press", &"cage", &"cut_off", &"flush", &"meet"]:
		assert_true(r.plans.has(id), id)
	assert_gt(r.earned, r.rest, "a parry earns more than waiting does")
	assert_eq([r.size(0), r.size(1), r.size(2), r.size(4), r.size(5)], [0, 1, 2, 2, 3])
