extends GutTest
## n44 --turns-n44: the robot gunner's cannon is added to the phrase on a beat of
## its own: it is not silenced, the claws keep their parts, and the rest stays a rest.

var arena: CombatArena
var guard: PlayerGuard
var conductor: SquadConductor
## Everything that reached Rivet: x = the tick, y = 1 for a shell.
var landed: Array[Vector2i] = []
var now: int


func after_each() -> void:
	LaunchArgs.parse()


func _open(on: bool) -> void:
	_flag("on" if on else "off")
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
			if who == arena.rivet:
				landed.append(Vector2i(arena.tick, int(not EnemyRounds.is_melee(weapon))))
	)


func _flag(to: String) -> void:
	LaunchArgs.parse(["--turns-n44=" + to])


func _foe(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	h.pos = at
	h.facing = at.direction_to(Vector2.ZERO)
	return h


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


## The salvos he fired in `ticks`.
func _salvos(h: Fighter, ticks: int) -> int:
	var n: int = 0
	var was: int = 0
	for i: int in ticks:
		_tick()
		n += int(was == 1 and h.burst_left == 0)
		was = h.burst_left
	return n


func _mixed(on: bool) -> int:
	_open(on)
	var gunner: Fighter = _foe(&"robot_gunner", Vector2(0, -9))
	for i: int in 3:
		@warning_ignore("return_value_discarded")
		_foe(&"robot_thug", Vector2.from_angle(TAU * i / 3.0) * 3.0)
	return _salvos(gunner, 3600)


## Blows that landed while a shell had just come, or the other way round, too close for one guard.
func _collisions() -> int:
	var n: int = 0
	for i: int in range(1, landed.size()):
		var gap: Vector2i = landed[i] - landed[i - 1]
		n += int(gap.y != 0 and gap.x < ConductorShells.REARM)
	return n


func test_a_salvo_never_lands_on_a_claws_beat_and_the_gun_keeps_firing() -> void:
	var before: int = _mixed(false)
	assert_gt(_collisions(), 0, "without the lane they collide")
	var after: int = _mixed(true)
	assert_eq(_collisions(), 0, "with it one guard is enough for each")
	assert_gte(float(after), before * 0.6, "%d salvos before, %d now" % [before, after])


## The claws have less time than with the gunner firing across them, but never the rest's.
func test_the_claws_keep_their_parts_and_the_rest_stays_free() -> void:
	var claws: Array[int] = []
	for on: bool in [false, true]:
		_open(on)
		@warning_ignore("return_value_discarded")
		_foe(&"robot_gunner", Vector2(0, -9))
		for i: int in 3:
			@warning_ignore("return_value_discarded")
			_foe(&"robot_thug", Vector2.from_angle(TAU * i / 3.0) * 3.0)
		var rests: Dictionary[int, int] = {}  # its last tick -> its first
		for i: int in 3600:
			_tick()
			if conductor.phase == SquadConductor.Phase.REST:
				rests[conductor.free_from] = conductor.free_from - conductor.rules.rest
		claws.append(landed.filter(func(v: Vector2i) -> bool: return v.y == 0).size())
		var inside: int = 0
		for to: int in rests:
			for v: Vector2i in landed:
				inside += int(v.y == 1 and v.x > rests[to] + 2 and v.x < to - 2)
		gut.p("%s: %d claws, %d shells in %d rests" % [on, claws[-1], inside, rests.size()])
		if on:
			assert_eq(inside, 0, "no shell in a rest")
	assert_gte(claws[1], roundi(claws[0] * 0.7), "%d before, %d now" % [claws[0], claws[1]])


func test_each_half_of_the_lane_can_be_played_alone() -> void:
	for to: String in ["on", ConductorShells.GUNNER, ConductorShells.WINCH]:
		_flag(to)
		assert_eq(ConductorShells.plays(ConductorShells.GUNNER), to != "winch", to)
		assert_eq(WinchHunt.on(), to != "gunner", to)
		assert_eq(LaunchArgs.invalid("--turns-n44", to), "", "a value of the row")
	_flag("off")
	assert_false(ConductorShells.plays(ConductorShells.GUNNER) or WinchHunt.on(), "off is off")


func test_a_gunner_alone_fires_as_often_as_before() -> void:
	_open(false)
	var before: int = _salvos(_foe(&"robot_gunner", Vector2(0, -9)), 2400)
	_open(true)
	var after: int = _salvos(_foe(&"robot_gunner", Vector2(0, -9)), 2400)
	assert_gt(before, 5)
	assert_gte(after, before - 1, "%d salvos before, %d now" % [before, after])


func test_a_parry_stops_the_wind_up_and_a_salvo_half_fired() -> void:
	for left: int in [5, 3]:
		_open(true)
		var gunner: Fighter = _foe(&"robot_gunner", Vector2(0, -9))
		var thug: Fighter = _foe(&"robot_thug", Vector2(0, 2))
		for i: int in 900:
			_tick()
			if gunner.burst_left == left and (left < 5 or gunner.tell_left < 20):
				break
		assert_eq(gunner.burst_left, left, "he is at it")
		conductor.calendar.book(thug.id, now + 1, now + 1)
		conductor.broke_at = now
		conductor._break(arena, conductor.rules.earned)
		var shots: int = arena.shots.size()
		for i: int in conductor.rules.hush - 1:
			_tick()
			assert_lte(arena.shots.size(), shots, "no new shell in the gap he earned")
		assert_eq(gunner.tell_left, 0, "the barrel is down")


func test_a_wind_up_broken_by_a_hit_starts_over() -> void:
	_open(true)
	var gunner: Fighter = _foe(&"robot_gunner", Vector2(0, -9))
	for i: int in 900:
		_tick()
		if gunner.tell_left == 30:
			break
	assert_eq(gunner.tell_left, 30)
	arena.squad_ai.minds[gunner.id].agent.token = false
	arena.squad_ai.minds[gunner.id].stun_until = now + 15
	for i: int in 40:
		_tick()
	assert_gt(gunner.tell_left, 0, "he is at it again")
