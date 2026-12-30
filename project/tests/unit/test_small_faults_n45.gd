extends GutTest
## n45 (--small-faults-n45): who was thrown flat does not attack before he is up.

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
