extends GutTest
## n43 --hunters-n43: the squad believes only what it saw or heard. The first test is the rule
## itself: two fights that differ only in where an UNSEEN Rivet stands must play out the same,
## body for body, whatever kind is looking for him.

## A closed court: four walls with Rivet inside; nobody outside can ever have a line to him.
const COURT: Array[Rect2] = [
	Rect2(-6, -6, 12, 1), Rect2(-6, 5, 12, 1), Rect2(-6, -5, 1, 10), Rect2(5, -5, 1, 10)
]
const KINDS: Array[StringName] = [
	&"patrol_cop",
	&"riot_cop",
	&"swat",
	&"swat",
	&"robot_thug",
	&"robot_gunner",
	&"contractor",
	&"rocket_trooper",
	&"sentry_turret",
	&"shield_robot",
	&"war_machine",
	&"pouncer",
	&"winch",
	&"lobber",
	&"snapper"
]
const ON: PackedStringArray = ["--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-n43=on"]
const PLANS: PackedStringArray = [
	"--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-n43=on", "--hunters-plans=on"
]


func after_each() -> void:
	LaunchArgs.parse()


func _arena(boxes: Array[Rect2]) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -20, 60, 40), boxes, null, 0.45)
	arena.walls = ArenaWalls.new()
	arena.walls.boxes.assign(boxes)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.bounds = Rect2(-28, -18, 56, 36)
	FoeRocket.enable_lines(arena, arena.squad_ai.pit.roster)
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	return arena


## One tick, then the stage's push out of the props (ArenaStage does it for every body).
func _step(arena: CombatArena, tick: int) -> void:
	arena.step(tick)
	for foe: Fighter in arena.hostiles:
		foe.pos = arena.walls.push_out(foe.pos, foe.radius_m)


## Every kind round the court, one tick with Rivet at its middle, then he stands at `at`.
func _hunt(at: Vector2, ticks: int) -> Array[PackedVector2Array]:
	var arena: CombatArena = _arena(COURT)
	for i: int in KINDS.size():
		var a: float = TAU * i / KINDS.size()
		var foe: Fighter = arena.squad_ai.spawn_member(
			arena, Vector2(cos(a) * 16.0, sin(a) * 12.0), KINDS[i]
		)
		foe.pos = Vector2(cos(a) * 16.0, sin(a) * 12.0)
	_step(arena, 1)
	arena.rivet.pos = at
	var out: Array[PackedVector2Array] = []
	for tick: int in range(2, ticks + 2):
		_step(arena, tick)
		var row: PackedVector2Array = PackedVector2Array()
		for foe: Fighter in arena.hostiles:
			row.append_array([foe.pos, foe.facing, Vector2(foe.tell_left, foe.swing_left)])
		out.append(row)
	return out


## The first tick and body that differ between two hunts ("" = none).
func _differs(a: Array[PackedVector2Array], b: Array[PackedVector2Array]) -> String:
	for tick: int in a.size():
		for i: int in a[tick].size():
			if a[tick][i] != b[tick][i]:
				@warning_ignore("integer_division")
				return "%s at tick %d" % [KINDS[i / 3], tick]
	return ""


func test_no_blind_member_reads_where_he_really_is() -> void:
	LaunchArgs.parse(ON)
	var quiet: int = SquadEars.HUM_AFTER - 5
	var here: Array[PackedVector2Array] = _hunt(Vector2(-3, -3), quiet)
	var there: Array[PackedVector2Array] = _hunt(Vector2(3, 3), quiet)
	assert_eq(_differs(here, there), "", "an unseen, silent Rivet moved and a body answered it")


func test_nor_with_the_conductor_saying_when() -> void:
	LaunchArgs.parse(ON + PackedStringArray(["--conductor-n43=on"]))
	var here: Array[PackedVector2Array] = _hunt(Vector2(-3, -3), 300)
	var there: Array[PackedVector2Array] = _hunt(Vector2(3, 3), 300)
	assert_eq(_differs(here, there), "", "the phrases read a Rivet nobody sees")


func test_the_same_check_catches_the_squad_of_before() -> void:
	LaunchArgs.parse(["--n42=on", "--n41=on", "--n40=on", "--n39=on"])
	var here: Array[PackedVector2Array] = _hunt(Vector2(-3, -3), 200)
	var there: Array[PackedVector2Array] = _hunt(Vector2(3, 3), 200)
	assert_ne(_differs(here, there), "", "with the flag off the blind squad knows")


func test_his_true_position_is_back_after_every_step() -> void:
	LaunchArgs.parse(ON)
	var arena: CombatArena = _arena(COURT)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(15, 0), &"patrol_cop")
	for tick: int in range(1, 90):
		arena.rivet.pos += Vector2(0.01, 0.0)
		_step(arena, tick)
		assert_eq(arena.squad_ai.pit.rivet_pos, arena.rivet.pos)
	assert_true(arena.squad_ai.pit.tactics.sight.searching())


func test_flag_off_has_no_memory() -> void:
	LaunchArgs.parse(["--n42=on", "--n41=on", "--n40=on", "--n39=on"])
	assert_null(SquadMemory.of(_arena(COURT).squad_ai.pit))


func test_a_shot_draws_them_and_a_longer_silence_only_a_guess() -> void:
	LaunchArgs.parse(ON)
	var arena: CombatArena = _arena(COURT)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(15, 0), &"patrol_cop")
	_step(arena, 1)
	arena.rivet.pos = Vector2(-4, 4)
	var knows: SquadMemory = SquadMemory.of(arena.squad_ai.pit)
	for tick: int in range(2, 80):
		_step(arena, tick)
	assert_eq(knows.spot, Vector2.ZERO, "silent: they still think he is where he was")
	var read: RivetRead = RivetRead.new()
	read.shooting = true
	arena.rivet.set_meta(RivetRead.META, read)
	_step(arena, 80)
	assert_eq(knows.how, SquadMemory.How.HEARD)
	assert_lt(knows.spot.distance_to(arena.rivet.pos), 4.0, "near where the shot came from")
	assert_gt(knows.spot.distance_to(arena.rivet.pos), 0.5, "but not on him")
	read.shooting = false
	for tick: int in range(81, 81 + SquadEars.HUM_AFTER + 2):
		_step(arena, tick)
	assert_eq(knows.how, SquadMemory.How.GUESS)


func test_the_guesses_close_in_so_no_fight_stalls() -> void:
	LaunchArgs.parse(ON)
	var arena: CombatArena = _arena([Rect2(-2, -6, 4, 12)])
	arena.rivet.pos = Vector2(-12, 0)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(14, 0), &"riot_cop")
	_step(arena, 1)
	arena.rivet.pos = Vector2(-26, 16)
	var seen_at: int = -1
	for tick: int in range(2, 40 * SimClock.TICK_RATE):
		_step(arena, tick)
		if arena.squad_ai.minds[foe.id].agent.sees:
			seen_at = tick
			break
	assert_gt(seen_at, 0, "a silent Rivet in a far corner is found in the end")


## A real parked car (its footprint and kind: the squad sees over no other box) between Rivet and
## a foe of `kind`; what the foe takes off him in fifteen seconds.
func _over_a_car(flags: PackedStringArray, kind: StringName) -> float:
	LaunchArgs.parse(flags)
	var car: Rect2 = Rect2(-GauntletCars.FOOT * 0.5, GauntletCars.FOOT)
	var arena: CombatArena = _arena([car])
	arena.walls.kinds.assign(["cover_low"])
	arena.rivet.pos = Vector2(0, -4)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(0, 1.6), kind)
	foe.pos = Vector2(0, 1.6)
	for tick: int in range(1, 901):
		_step(arena, tick)
	return arena.rivet.max_hp - arena.rivet.hp


func test_a_claw_man_who_sees_him_over_a_car_walks_round_it() -> void:
	var off: PackedStringArray = ["--n42=on", "--n41=on", "--n40=on", "--n39=on"]
	assert_eq(_over_a_car(off, &"robot_thug"), 0.0, "the fixture: he leans on the car")
	assert_gt(_over_a_car(ON, &"robot_thug"), 0.0, "he gets to him")


## Found by the kiting bot: the wave's last trooper stood in the block's corner for a minute.
## The longest stretch without a rocket over a sweep of places Rivet dances round.
func _longest_wait(flags: PackedStringArray) -> int:
	LaunchArgs.parse(flags)
	var longest: int = 0
	for k: int in 3:
		var arena: CombatArena = _arena([])
		arena.squad_ai.pit.bounds = Rect2(-28, -5.55, 55.4, 11.1)
		var home: Vector2 = Vector2(22.6 + 0.4 * k, -2.4)
		arena.rivet.pos = home
		var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(27.2, 5.4), &"rocket_trooper")
		foe.pos = Vector2(27.2, 5.4)
		var last: int = 0
		for tick: int in range(1, 2401):
			_step(arena, tick)
			arena.rivet.pos = home + Vector2.from_angle(tick * 0.05) * 0.3
			if arena.squad_ai.minds[foe.id].agent.shot_tick == tick:
				last = tick
			longest = maxi(longest, tick - last)
	return longest


func test_a_cornered_rocket_man_goes_on_firing() -> void:
	var before: int = _longest_wait(["--n42=on", "--n41=on", "--n40=on", "--n39=on"])
	var after: int = _longest_wait(ON)
	assert_gt(before, 1200, "the fixture: without the flag he stands and looks")
	assert_lt(after, 600, "with it he settles for the corner")


## Bodies of a winch (and `mate`, if any) round the court while Rivet runs a lap out of it.
func _winch_track(flags: PackedStringArray, mate: StringName) -> PackedVector2Array:
	LaunchArgs.parse(flags)
	var arena: CombatArena = _arena(COURT)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, Vector2(12, 0), &"winch")
	if mate != &"":
		@warning_ignore("return_value_discarded")
		arena.squad_ai.spawn_member(arena, Vector2(13, 4), mate)
	var out: PackedVector2Array = PackedVector2Array()
	for tick: int in range(1, 901):
		arena.rivet.pos = Vector2.from_angle(tick * 0.008) * 11.0
		_step(arena, tick)
		if tick % 10 == 0:
			@warning_ignore("return_value_discarded")
			out.append(foe.pos)
	return out


func test_the_last_winch_fights_by_the_rules_before_n43() -> void:
	var off: PackedStringArray = ["--n42=on", "--n41=on", "--n40=on", "--n39=on"]
	assert_eq(_winch_track(PLANS, &""), _winch_track(off, &""), "alone: step for step as before")
	assert_ne(
		_winch_track(PLANS, &"patrol_cop"), _winch_track(off, &"patrol_cop"), "with a mate he hunts"
	)


func test_the_memory_comes_back_with_the_next_foe() -> void:
	LaunchArgs.parse(PLANS)
	var arena: CombatArena = _arena([])
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(12, 0), &"winch")
	_step(arena, 1)
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	assert_null(tactics.memory, "alone")
	assert_null(tactics.playbook, "alone")
	@warning_ignore("return_value_discarded")
	arena.squad_ai.spawn_member(arena, Vector2(13, 4), &"patrol_cop")
	_step(arena, 2)
	assert_not_null(tactics.memory, "a mate came")
	assert_not_null(tactics.playbook, "a mate came")


func test_a_lost_squad_says_so_with_the_plans_off() -> void:
	LaunchArgs.parse(ON)
	var arena: CombatArena = _arena([Rect2(-2, -6, 4, 12)])
	arena.rivet.pos = Vector2(-8, 0)
	var cop: Fighter = arena.squad_ai.spawn_member(arena, Vector2(12, 0), &"patrol_cop")
	for tick: int in range(1, 121):
		_step(arena, tick)
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	assert_null(tactics.playbook)
	assert_eq(tactics.memory.shout.key, SquadShout.LOST)
	assert_eq(tactics.memory.shout.who, cop.id)
