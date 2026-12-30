extends GutTest
## GuardRoom (n45 --guard-room-n45): a boss's helpers come at Rivet from different sides with air
## between them, never behind the boss's drawing, and swing no later than they did.

const RIVET_AT: Vector2 = Vector2.ZERO
const FLOOR: Rect2 = Rect2(-20.0, -20.0, 40.0, 40.0)


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.rivet.pos = RIVET_AT
	arena.rivet.max_hp = 1000.0
	arena.rivet.hp = 1000.0
	arena.walls = ArenaWalls.new()
	return arena


func _king(at: Vector2) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), at)
	f.start(2)
	f.body.pos = at  # the phase begins with his step down off the car
	return f


func _gang(arena: CombatArena, king: BossFight, at: Array[Vector2], on: bool) -> BossAdds:
	var spec: BossSpec = BossSpec.shipped(&"king_gang")
	var adds: BossAdds = BossAdds.new()
	adds.room = GuardRoom.new(king, FLOOR) if on else null
	var rng: RandomNumberGenerator = RngRegistry.new(3).stream(spec.rng)
	assert_eq(adds.spawn(arena, spec, rng, at, at.size()), at.size())
	return adds


func _run(arena: CombatArena, king: BossFight, adds: BossAdds, ticks: int) -> void:
	for tick: int in ticks:
		adds.step(arena, tick)
		adds.separate(king)


## The least distance between two guards, in bodies as drawn (1 = they just clear each other).
func _air(adds: BossAdds) -> float:
	var least: float = INF
	for i: int in adds.fights.size():
		for j: int in range(i + 1, adds.fights.size()):
			var d: Vector2 = adds.fights[i].body.pos - adds.fights[j].body.pos
			least = minf(least, (d / GuardRules.shipped().body_m).length())
	return least


func test_off_there_is_no_room_and_the_old_walk() -> void:
	LaunchArgs.parse(PackedStringArray(["--guard-room-n45=off"]))
	assert_null(GuardRoom.enrol(_king(Vector2(4, 0)), FLOOR))
	var arena: CombatArena = _arena()
	var adds: BossAdds = _gang(arena, _king(Vector2(4, 0)), [Vector2(9, 0)], false)
	assert_false(adds.fights[0].moves is GuardMoves)
	LaunchArgs.parse(PackedStringArray(["--guard-room-n45=on"]))
	assert_not_null(GuardRoom.enrol(_king(Vector2(4, 0)), FLOOR))


func test_three_in_a_file_come_in_side_by_side() -> void:
	var file: Array[Vector2] = [Vector2(-10, 0), Vector2(-10.9, 0), Vector2(-11.8, 0)]
	var air: Array[float] = []
	for on: bool in [false, true]:
		var arena: CombatArena = _arena()
		var king: BossFight = _king(Vector2(15, 0))
		var adds: BossAdds = _gang(arena, king, file, on)
		_run(arena, king, adds, 100)
		air.append(_air(adds))
	assert_lt(air[0], 0.9, "as it was: one behind the other")
	assert_gte(air[1], 0.95, "each in his own lane")


func test_a_lone_guard_walks_and_swings_as_he_did() -> void:
	var told: Array[int] = []
	var where: Array[Vector2] = []
	for on: bool in [false, true]:
		var arena: CombatArena = _arena()
		var king: BossFight = _king(Vector2(15, 0))
		var adds: BossAdds = _gang(arena, king, [Vector2(-8, 3)], on)
		_run(arena, king, adds, 150)
		told.append(adds.tries)
		where.append(adds.fights[0].body.pos)
	assert_eq(told[0], told[1])
	assert_eq(where[0], where[1])


func test_the_first_swing_of_a_bunch_comes_as_soon() -> void:
	var first: Array[int] = []
	for on: bool in [false, true]:
		var arena: CombatArena = _arena()
		var king: BossFight = _king(Vector2(15, 0))
		var adds: BossAdds = _gang(
			arena, king, [Vector2(-9, 0), Vector2(-9, 1), Vector2(-9, 2)], on
		)
		for tick: int in 300:
			adds.step(arena, tick)
			adds.separate(king)
			if adds.tries > 0:
				first.append(tick)
				break
	assert_eq(first.size(), 2)
	assert_almost_eq(first[1], first[0], 12)


func test_sides_are_apart_and_not_the_bosss_own() -> void:
	var king: BossFight = _king(Vector2(3, 0))
	var arena: CombatArena = _arena()
	var at: Array[Vector2] = [Vector2(2.4, 0.2), Vector2(2.4, 0.6), Vector2(2.4, -0.4)]
	var adds: BossAdds = _gang(arena, king, at, true)
	var sides: GuardSides = adds.room.sides
	sides.plan(adds.fights, RIVET_AT, arena.walls)
	var got: Array[float] = []
	got.assign(sides.bearing.values())
	assert_eq(got.size(), 3)
	for i: int in 3:
		assert_gt(absf(angle_difference(got[i], 0.0)), sides.rules.boss_rad - 0.15)
		for j: int in range(i + 1, 3):
			assert_gt(absf(angle_difference(got[i], got[j])), sides.rules.side_rad - 0.15)


func test_no_side_leads_into_a_wall_and_the_last_man_comes_in_behind() -> void:
	var king: BossFight = _king(Vector2(15, 0))
	var arena: CombatArena = _arena()
	# Rivet in a corridor open to the west only.
	arena.walls.boxes = [
		Rect2(-3.0, -2.2, 6.0, 1.0), Rect2(-3.0, 1.2, 6.0, 1.0), Rect2(1.0, -2.0, 1.0, 4.0)
	]
	var at: Array[Vector2] = [Vector2(-3, 0), Vector2(-5, 0), Vector2(-7, 0)]
	var adds: BossAdds = _gang(arena, king, at, true)
	var sides: GuardSides = adds.room.sides
	sides.plan(adds.fights, RIVET_AT, arena.walls)
	var behind: int = 0
	for f: BossFight in adds.fights:
		assert_gt(absf(sides.bearing[f.body.id]), PI * 0.75, "from the west")
		behind += int(sides.ring[f.body.id] > sides.rules.place_m)
	assert_eq(behind, 2, "one in front, the others behind him")


## His aim is fixed from the first tick of the tell, so he stands; BossBeat frees it while he waits
## for his turn (here by hand), and only then may he step.
func test_a_guard_who_waits_his_turn_steps_out_of_the_bosss_shade() -> void:
	for waits: bool in [false, true]:
		var king: BossFight = _king(Vector2(0.4, 2.0))
		var arena: CombatArena = _arena()
		arena.rivet.pos = Vector2(-2.0, 1.0)
		var adds: BossAdds = _gang(arena, king, [Vector2(0.6, 0.6)], true)
		var f: BossFight = adds.fights[0]
		f.begin(f.spec.attacks[&"swipe"], arena.rivet.pos)
		adds.step(arena, 0)
		var before: Vector2 = f.body.pos
		for tick: int in range(1, 20):
			f.locked = not waits
			adds.step(arena, tick)
		assert_eq(f.state, BossFight.State.WINDUP, "his arm stays up")
		if not waits:
			assert_eq(f.body.pos, before, "a fixed aim: he does not move")
			continue
		var shade: Vector2 = adds.room.rules.shade(king)
		assert_gt(f.body.pos.distance_to(shade), before.distance_to(shade) + 0.3)
