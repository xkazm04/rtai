extends GutTest
## --hunt-n43 (BodySettle): a pushed body stops at the near face of a wall, a tackle slides.

const WALL: Rect2 = Rect2(5.0, -5.0, 1.0, 10.0)
const RADIUS: float = 0.45


func _walls() -> ArenaWalls:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(WALL)
	walls.kinds.append("wall_high")
	return walls


func _foe(at: Vector2) -> Fighter:
	var foe: Fighter = Fighter.make(Fighter.Kind.GUARD, 3, at, 1.0)
	foe.radius_m = RADIUS
	return foe


func test_a_throw_into_a_wall_stops_at_its_near_face() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(4.4, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(1.2, 0.4)
	var before: Vector2 = _walls().push_out(foe.pos, RADIUS)
	assert_gt(before.x, WALL.end.x, "the old rule takes the shortest way out: the far side")
	foe.pos = settle.place(foe, _walls())
	for i: int in 20:
		settle.begin([foe])
		settle.slide([foe])
		foe.pos = settle.place(foe, _walls())
	assert_almost_eq(foe.pos.x, WALL.position.x - RADIUS, 0.001)
	assert_almost_eq(foe.pos.y, 0.4, 0.001, "and he still slides along it")


func test_an_ordinary_step_is_the_old_rule() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(4.4, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(0.25, 0.0)
	assert_eq(settle.place(foe, _walls()), _walls().push_out(foe.pos, RADIUS))


func test_a_tackle_is_slid_to_its_whole_length_and_eases_out() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2.ZERO)
	settle.throw(foe, Vector2(1.6, 0.0))
	var last: float = INF
	for i: int in 10:
		var from: Vector2 = foe.pos
		settle.slide([foe])
		var step: float = foe.pos.distance_to(from)
		assert_lt(step, last, "each tick shorter than the one before")
		assert_lt(step, BodySettle.STEP_M + 0.01)
		last = step
	assert_almost_eq(foe.pos.x, 1.6, 0.001)
	settle.slide([foe])
	assert_almost_eq(foe.pos.x, 1.6, 0.001, "and then it is over")


func test_a_shove_from_anywhere_is_slid_and_not_jumped() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(-20.0, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(0.0, 2.6)
	foe.pos = settle.place(foe, _walls())
	assert_lt(foe.pos.y, BodySettle.STEP_M + 0.01, "the first tick of it")
	for i: int in 30:
		var from: float = foe.pos.y
		settle.begin([foe])
		settle.slide([foe])
		foe.pos = settle.place(foe, _walls())
		assert_lt(foe.pos.y - from, BodySettle.STEP_M + 0.01)
	assert_almost_eq(foe.pos.y, 2.6, 0.001, "the whole length of it")


func test_a_man_killed_by_the_blow_is_thrown_like_a_living_one() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(-20.0, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(0.0, 2.0)
	foe.hp = 0.0
	settle.fall(foe, _walls())
	assert_lt(foe.pos.y, BodySettle.STEP_M + 0.01)
	for i: int in 30:
		settle.begin([foe])
		settle.slide([foe])
		settle.fall(foe, _walls())
	assert_almost_eq(foe.pos.y, 2.0, 0.001)


func test_a_street_blow_slides_rivet_as_far_as_it_used_to_jump_him() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.settle = BodySettle.new()
	arena.settle.throw(arena.rivet, Vector2(1.6, 0.0))
	@warning_ignore("return_value_discarded")
	ArenaBodies.resolve(arena, Vector2.ZERO)
	assert_almost_eq(arena.rivet.pos.x, 0.29, 0.01)
	for i: int in 20:
		@warning_ignore("return_value_discarded")
		ArenaBodies.resolve(arena, Vector2.ZERO)
	assert_almost_eq(arena.rivet.pos.x, 1.6, 0.001)


func test_a_boss_never_presses_rivet_through_the_wall_behind_him() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.walls = _walls()
	arena.rivet.pos = Vector2(WALL.position.x - arena.rivet.radius_m, 0.0)
	var boss: Fighter = Fighter.make(Fighter.Kind.GUARD, 9000, arena.rivet.pos, 100.0)
	boss.body_class = &"boss"
	boss.pos.x -= 0.1
	arena.hostiles.append(boss)
	@warning_ignore("return_value_discarded")
	ArenaBodies.resolve(arena, Vector2.ZERO)
	var old: Vector2 = arena.walls.push_out(arena.rivet.pos, arena.rivet.radius_m)
	assert_gt(old.x, WALL.end.x, "the fault: out by the shortest way is the far side")
	arena.rivet.pos = Vector2(WALL.position.x - arena.rivet.radius_m, 0.0)
	arena.settle = BodySettle.new()
	for i: int in 30:
		@warning_ignore("return_value_discarded")
		ArenaBodies.resolve(arena, Vector2.ZERO)
		arena.rivet.pos = arena.walls.push_out(arena.rivet.pos, arena.rivet.radius_m)
		assert_lt(arena.rivet.pos.x, WALL.position.x)


func test_a_man_shot_at_a_wall_falls_away_from_it_and_is_not_put_there() -> void:
	var solids: Array[Rect2] = [WALL]
	var rest: GauntletRest = GauntletRest.new(Rect2(-30.0, -30.0, 60.0, 60.0), solids)
	var foe: Fighter = _foe(Vector2(WALL.position.x - RADIUS, 0.0))
	var lie: Vector2 = rest.body_position(foe)
	assert_gt(lie.distance_to(foe.pos), 1.0)
	rest.ease_m = BodySettle.LAY_M
	rest.place(foe)
	assert_almost_eq(foe.pos.distance_to(lie), WALL.position.x - RADIUS - lie.x - 0.15, 0.001)
	for i: int in 20:
		rest.place(foe)
	assert_almost_eq(foe.pos.distance_to(lie), 0.0, 0.001)
	foe.pos = Vector2(WALL.position.x - RADIUS, 0.0)
	rest.ease_m = INF
	rest.place(foe)
	assert_eq(foe.pos, lie, "the flag off: there at once, as before")


func test_a_prop_on_the_kerb_never_puts_a_man_out_of_the_street() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(2.7, -5.85, 4.6, 1.9))
	walls.kinds.append("wall_high")
	var settle: BodySettle = BodySettle.new()
	settle.ground = GauntletRest.new(Rect2(-30.0, -6.0, 60.0, 12.0), walls.boxes)
	var spot: Vector2 = Vector2(5.6, -5.4)
	assert_lt(walls.push_out(spot, RADIUS).y, -6.0, "the fault: behind the prop, off the street")
	var at: Vector2 = settle.entry(spot, RADIUS, walls)
	assert_true(settle.ground.open_at(at, RADIUS), "he joins the fight on the street")
	var foe: Fighter = _foe(at)
	settle.begin([foe])
	foe.pos += Vector2(0.0, -0.4 if at.y < 0.0 else 0.4)
	foe.pos = settle.place(foe, walls)
	assert_true(settle.ground.open_at(foe.pos, RADIUS))
	assert_lt(foe.pos.distance_to(at), 0.5, "and is not carried across the prop")


## Gauntlet seed 220, tick 3056: he dashed into the corner of a prop and the street's wall.
func test_a_step_into_a_corner_never_ends_behind_the_wall() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(-2.0, 4.2, 4.0, 2.0))
	walls.boxes.append(Rect2(-30.0, 6.0, 60.0, 1.0))
	walls.kinds.append_array(["wall_high", "wall_high"])
	var from: Vector2 = Vector2(-2.4, 5.5)
	var to: Vector2 = Vector2(-1.5, 5.75)
	var old: Vector2 = walls.push_out(to, RADIUS)
	assert_gt(old.y, 7.0, "the fault: the prop's way out leads through the wall")
	var at: Vector2 = from
	for i: int in 20:
		at = BodySettle.step_of(at, at + (to - from), RADIUS, walls)
		assert_lt(at.y, 6.0)
	var far: Vector2 = Vector2(0.0, 9.0)
	assert_eq(BodySettle.step_of(from, far, RADIUS, walls), far, "a question about a far spot")


func test_a_boss_does_not_stay_in_a_prop_on_the_kerb() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(4.4, -5.85, 4.6, 1.9))
	walls.kinds.append("wall_high")
	var settle: BodySettle = BodySettle.new()
	settle.ground = GauntletRest.new(Rect2(-30.0, -6.0, 60.0, 12.0), walls.boxes)
	var boss: Fighter = _foe(Vector2(6.7, -5.05))
	boss.radius_m = 0.95
	var most: float = 0.0
	for i: int in 60:
		var was: Vector2 = boss.pos
		boss.pos = settle.unwedge(boss)
		most = maxf(most, was.distance_to(boss.pos))
	assert_true(settle.ground.open_at(boss.pos, boss.radius_m), "he stands on the street")
	assert_lt(most, 0.08, "and walked there")
	assert_eq(settle.unwedge(boss), boss.pos)
	boss.pos = Vector2(6.7, -5.05)
	for i: int in 90:  # he walks at Rivet, who stands beyond the prop
		settle.begin([boss])
		boss.pos.y += 0.1 if boss.pos.y < -5.0 else 0.0
		boss.pos = settle.unwedge(boss)
	assert_true(settle.ground.open_at(boss.pos, boss.radius_m), "his own walk does not hold him")


func test_a_man_keeps_walking_along_the_kerb_and_round_a_prop() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(4.0, 3.0, 2.0, 2.0))
	walls.kinds.append("wall_high")
	var settle: BodySettle = BodySettle.new()
	settle.ground = GauntletRest.new(Rect2(-30.0, -6.0, 60.0, 12.0), walls.boxes)
	var along: Fighter = _foe(Vector2(-4.0, -5.5))
	var corner: Fighter = _foe(Vector2(0.0, 2.7))
	corner.id = along.id + 1
	for i: int in 120:
		settle.begin([along, corner])
		along.pos += Vector2(0.05, -0.02)  # leaning on the kerb
		corner.pos += Vector2(0.05, 0.0)  # clipping the prop's corner
		along.pos = settle.place(along, walls)
		corner.pos = settle.place(corner, walls)
	assert_almost_eq(along.pos.x, 2.0, 0.01, "the kerb does not hold him")
	assert_gt(corner.pos.x, 5.0, "nor the prop's corner")


func test_nothing_is_built_with_the_flag_off() -> void:
	assert_null(BodySettle.make())
