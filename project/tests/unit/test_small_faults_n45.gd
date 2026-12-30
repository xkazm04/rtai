extends GutTest
## n45 (--small-faults-n45): who was thrown flat does not attack before he is up, a rocket trooper
## without a firing spot looks for Rivet, a gunman does not walk on the spot at the kerb.

const ON: PackedStringArray = ["--small-faults-n45=on", "--foe-press=on"]

var _arena: CombatArena


func after_each() -> void:
	LaunchArgs.parse()


func _open(flags: PackedStringArray, walls: Array[Rect2] = []) -> void:
	LaunchArgs.parse(flags)
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-30, -6, 60, 12), walls, null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.rivet.hp = 100000.0
	_arena.rivet.max_hp = 100000.0


func _man(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, at, id)
	h.pos = at
	h.hp = 100.0
	h.max_hp = 100.0
	return h


## The ticks of [from, to) on which `h` fired, with everybody kept where he is.
func _shots(h: Fighter, from: int, to: int) -> Array[int]:
	var out: Array[int] = []
	var at: Vector2 = h.pos
	for tick: int in range(from, to):
		h.pos = at
		_arena.step(tick)
		if _arena.squad_ai.mind_for(h).agent.shot_tick == tick:
			out.append(tick)
	return out


func test_thrown_flat_he_fires_no_round_and_then_aims_anew() -> void:
	_open(ON)
	var h: Fighter = _man(&"patrol_cop", Vector2(6, 0))
	assert_false(_shots(h, 1, 400).is_empty(), "standing he shoots")
	_arena.damage(h, 1.0, _arena.rivet.id, &"stomp_wave")
	var up: int = _arena.squad_ai.mind_for(h).fallen_until
	var shots: Array[int] = _shots(h, 400, 900)
	assert_false(shots.is_empty(), "he shoots again")
	var tell: int = _arena.squad_ai.mind_for(h).agent.arch.telegraph_ticks
	assert_gte(shots[0], up + tell, "not before he is up and has aimed")


func test_off_the_clock_runs_on() -> void:
	_open(["--foe-press=on"])
	var h: Fighter = _man(&"patrol_cop", Vector2(6, 0))
	@warning_ignore("return_value_discarded")
	_shots(h, 1, 400)
	_arena.damage(h, 1.0, _arena.rivet.id, &"stomp_wave")
	assert_eq(_arena.squad_ai.mind_for(h).fallen_until, 0)
	assert_lt(_shots(h, 400, 900)[0], 400 + FoeFallen.LIE_TICKS, "the fault is still there")


func test_the_wait_is_the_drawn_fall() -> void:
	var table: ReactTable = ReactTable.shipped()
	var drawn: float = table.length(&"knockdown") * StreetKnockdown.UP_END * SimClock.TICK_RATE
	assert_between(float(FoeFallen.LIE_TICKS), drawn, drawn + 3.0)
	for weapon: StringName in FoeFallen.THROWS:
		assert_eq(table.ghost_wound(weapon), &"blast", weapon)


func test_no_blow_from_the_ground_and_robots_and_low_cops_stand() -> void:
	_open(ON)
	var riot: Fighter = _man(&"riot_cop", Vector2(1, 0))
	riot.swing_left = 5
	_arena.damage(riot, 1.0, _arena.rivet.id, &"ram")
	FoeFallen.rest(_arena.squad_ai.mind_for(riot), riot, _arena.tick)
	assert_eq(riot.swing_left, 0)
	var robot: Fighter = _man(&"robot_gunner", Vector2(4, 0))
	_arena.damage(robot, 1.0, _arena.rivet.id, &"stomp")
	assert_eq(_arena.squad_ai.mind_for(robot).fallen_until, 0, "a robot is not drawn falling")
	_open(["--small-faults-n45=on", "--cop-low-n45=on"])
	var cop: Fighter = _man(&"patrol_cop", Vector2(6, 0))
	_arena.damage(cop, 1.0, _arena.rivet.id, &"stomp")
	assert_eq(_arena.squad_ai.mind_for(cop).fallen_until, 0, "drawn on his feet, he may shoot")


func test_the_next_wound_has_him_upright_again() -> void:
	_open(ON)
	var h: Fighter = _man(&"swat", Vector2(6, 0))
	_arena.damage(h, 1.0, _arena.rivet.id, &"stomp")
	_arena.tick += 30
	_arena.damage(h, 1.0, _arena.rivet.id, &"burn", &"burned")
	assert_gt(_arena.squad_ai.mind_for(h).fallen_until, _arena.tick, "fire leaves him down")
	_arena.damage(h, 1.0, _arena.rivet.id, &"pistol")
	assert_eq(_arena.squad_ai.mind_for(h).fallen_until, _arena.tick)


## A pen round him, open at the back only: no firing spot he can walk to, Rivet out of sight.
func _penned() -> Fighter:
	var pen: Array[Rect2] = [Rect2(12, -3, 0.6, 6), Rect2(12, -3, 4, 0.6), Rect2(12, 2.4, 4, 0.6)]
	_open(ON, pen)
	return _man(&"rocket_trooper", Vector2(14, 0))


func test_a_trooper_without_a_spot_walks_until_he_sees_rivet() -> void:
	var h: Fighter = _penned()
	_arena.rivet.pos = Vector2(-8, 0)
	var mind: SquadMind = _arena.squad_ai.mind_for(h)
	var saw: bool = false
	for tick: int in range(1, 900):
		_arena.step(tick)
		saw = saw or mind.agent.sees
	assert_true(saw, "he found a place that sees Rivet, he is at %s" % h.pos)


func test_at_the_kerb_the_legs_stop_or_he_goes_another_way() -> void:
	_open(ON)
	var pit: EnemyPit = _arena.squad_ai.pit
	var h: Fighter = _man(&"swat", Vector2(4, pit.bounds.end.y))
	var mind: SquadMind = _arena.squad_ai.mind_for(h)
	mind.agent.pos = h.pos
	mind.agent.sees = true
	pit.agents.assign([mind.agent])
	var out: Vector2 = FoeKerb.way(mind, Vector2(0, 3), pit, _arena.guard_map)
	assert_eq(out, Vector2.ZERO, "nothing of his way leads through the kerb")
	assert_eq(FoeKerb.way(mind, Vector2(2, 3), pit, _arena.guard_map), Vector2(2, 0))
	mind.agent.sees = false
	for tick: int in FoeKerb.WAIT_TICKS + 2:
		pit.tick += 1
		out = FoeKerb.way(mind, Vector2(0, 3), pit, _arena.guard_map)
	assert_gt(out.length(), 1.0, "without a shot from here he goes another way")
	assert_lte(out.y, 0.01, "and not into the kerb")


func test_off_nobody_has_a_kerb_and_his_way_is_his_own() -> void:
	_open([])
	var h: Fighter = _man(&"swat", Vector2(4, 0))
	var mind: SquadMind = _arena.squad_ai.mind_for(h)
	assert_null(mind.kerb)
	var want: Vector2 = Vector2(0, 30)
	assert_eq(FoeKerb.way(mind, want, _arena.squad_ai.pit, _arena.guard_map), want)
