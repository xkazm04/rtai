extends GutTest

var yard: SurvivalYard
var run: GauntletRun
var waves: GauntletWaves
var picker: GauntletPilot


func before_each() -> void:
	run = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 7
	picker = GauntletPilot.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	yard = SurvivalYard.create(bus, data, run, picker)
	waves = GauntletWaves.attach(yard, run, picker, 2, SurvivalWaves.new(yard))


func after_each() -> void:
	yard.close()


func test_yard_floor_uses_painted_concrete_and_jointed_walls() -> void:
	var entry := preload("res://dev/survival/survival.gd").new()
	entry.session = yard
	var args: ArenaArgs = ArenaArgs.new()
	var floor_view: ArenaFloorView = autofree(entry._floor(args))
	assert_eq(
		floor_view.floor_texture.resource_path, "res://features/city/art/d5/ground/dock_yard.png"
	)
	assert_eq(floor_view.floor_repeat_m, 22.0)
	assert_true(floor_view.jointed_walls)
	args.values["--yard-floor"] = "dock"
	var dock: ArenaFloorView = autofree(entry._floor(args))
	assert_null(dock.floor_texture)
	assert_false(dock.jointed_walls)
	entry.free()


func test_ring_spreads_a_seeded_rotation_and_clamps_to_the_interior() -> void:
	var inside: Rect2 = Rect2(-20, -18, 40, 36)
	var ring: SurvivalRing = SurvivalRing.new(RngRegistry.new(7), inside, 21.0)
	assert_eq(ring.point(0, 4, 0.0), Vector2(20, 0))
	assert_true(ring.point(1, 4, 0.0).is_equal_approx(Vector2(0, 18)))
	assert_true(ring.point(2, 4, 0.0).is_equal_approx(Vector2(-20, 0)))
	assert_true(ring.point(3, 4, 0.0).is_equal_approx(Vector2(0, -18)))
	var a: Callable = yard.ring.for_roster(8)
	var repeat_ring: SurvivalRing = SurvivalRing.new(RngRegistry.new(7), yard.ring.bounds, 21)
	var b: Callable = repeat_ring.for_roster(8)
	var rotated: Callable = yard.ring.for_roster(8)
	var first: Vector2 = a.call(0)
	var other: Vector2 = rotated.call(0)
	assert_ne(first, other)
	for i: int in 8:
		var at: Vector2 = a.call(i)
		var next: Vector2 = a.call((i + 1) % 8)
		var repeated: Vector2 = b.call(i)
		assert_eq(at, repeated)
		assert_almost_eq(at.length(), 21.0, 0.0001)
		assert_almost_eq(at.angle_to(next), TAU / 8, 0.0001)


func test_seeded_rosters_can_open_in_each_octant() -> void:
	var octants: Dictionary[int, bool] = {}
	for _draw_index: int in 128:
		var placement: Callable = yard.ring.for_roster(4)
		var first: Vector2 = placement.call(0)
		var angle: float = fposmod(first.angle(), TAU)
		octants[floori(angle / (TAU / 8.0))] = true
	assert_eq(octants.size(), 8)


func test_yard_spawns_without_moving_and_staggers_the_same_composed_roster() -> void:
	var arena: CombatArena = yard.stage.arena
	assert_null(yard.street)
	assert_eq(arena.rivet.pos, Vector2.ZERO)
	assert_eq(yard.stage.walls.boxes.size(), 8)
	var view: BotViewArena = BotViewArena.new(yard.stage, yard.actions, true)
	view.refresh()
	assert_eq(view.forward(), Vector2.ZERO)
	var roster: Array[StringName] = GauntletComposer.shipped(RngRegistry.new(7)).compose(1)
	waves.step(yard.stage, 1)
	assert_eq(arena.hostiles.size(), 1)
	waves.step(yard.stage, 5)
	assert_eq(arena.hostiles.size(), 1)
	for i: int in range(1, roster.size()):
		waves.step(yard.stage, 1 + 5 * i)
	assert_eq(arena.hostiles.size(), roster.size())
	var delayed: int = run.waves[0]["spawn_delayed"]
	assert_eq(delayed, roster.size() - 1)
	for i: int in roster.size():
		var foe: Fighter = arena.hostiles[i]
		assert_eq(foe.archetype, roster[i])
		assert_almost_eq(foe.pos.length(), 21.0, 0.0001)
		assert_eq(yard.stage.walls.push_out(foe.pos, foe.radius_m), foe.pos)
	view.refresh()
	assert_eq(view.hostiles().size(), roster.size())


func test_timeout_stacks_and_only_a_clear_field_offers_both_picks() -> void:
	waves.manual_picks = true
	run.wave_timeout_s = 2
	waves.step(yard.stage, 1)
	for tick: int in range(2, 121):
		waves.step(yard.stage, tick)
	assert_eq(run.wave, 1)
	waves.step(yard.stage, 121)
	assert_eq(run.wave, 2)
	var timed_out: bool = run.waves[0].timed_out
	assert_true(timed_out)
	assert_eq(waves.live_wave_count(), 2)
	for tick: int in range(122, 240):
		waves.step(yard.stage, tick)
	assert_true(waves.pending.is_empty())
	for foe: Fighter in yard.stage.arena.hostiles:
		foe.hp = 0.0
	waves.step(yard.stage, 240)
	assert_eq(waves.owed_total, 2)
	assert_true(waves.choose(0))
	assert_true(waves.choose(0))
	assert_eq(run.picks.size(), 2)
	assert_true(waves.done)


func test_each_boundary_stops_rivet_and_the_bot_has_no_eastward_idle_goal() -> void:
	for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		var rivet: Fighter = yard.stage.arena.rivet
		rivet.pos = dir * 100
		waves.step(yard.stage, 1)
		assert_eq(rivet.pos, dir * (22 - rivet.radius_m))


func test_mobile_foes_walk_in_from_all_four_quadrants() -> void:
	var spawns: Dictionary[Fighter, Vector2] = {}
	for tick: int in 180:
		yard.step()
		for foe: Fighter in yard.stage.arena.hostiles:
			if not spawns.has(foe):
				spawns[foe] = foe.pos
	var approaching: Dictionary[Vector2, bool] = {}
	for foe: Fighter in spawns:
		var start: Vector2 = spawns[foe]
		if foe.pos.length() < start.length() - 0.5:
			approaching[start.sign()] = true
	assert_eq(approaching.size(), 4)


func test_walls_match_the_floor_and_stop_shots_on_every_side() -> void:
	var walls: ArenaWalls = yard.stage.walls
	var area: ArenaPlan.Area = yard.plan.area("yard")
	assert_eq(area.rect, Rect2(-22, -22, 44, 44))
	assert_eq(yard.stage.arena.guard_map.region().get_center(), Vector2.ZERO)
	for axis: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		assert_true(walls.blocks(axis * 20, axis * 24))
		assert_false(walls.blocks(axis * 19, axis * 20))
		assert_true(walls.push_out(axis * 21.9, 0.5).is_equal_approx(axis * 21.5))


func test_default_deadlines_and_restarting_after_a_pick() -> void:
	var arena: GauntletCombat = yard.stage.arena as GauntletCombat
	waves.manual_picks = true
	waves._limit = 10
	run.wave = 4
	waves.step(yard.stage, 0)
	assert_eq(run.wave, 5)
	assert_eq(waves.seconds_left(0), 90.0)
	for tick: int in range(1, 120):
		waves.step(yard.stage, tick)
	var departed: Fighter = arena.hostiles[0]
	var shot: Shot = Shot.new()
	shot.from_rivet = false
	shot.shooter_id = departed.id
	shot.weapon = &"assault-rifle"
	arena.shots.append(shot)
	for foe: Fighter in arena.hostiles:
		foe.hp = 0
	waves.step(yard.stage, 120)
	assert_false(waves.pending.is_empty())
	waves.step(yard.stage, 121)
	assert_eq(run.wave, 5)
	assert_true(waves.choose(0))
	for tick: int in range(122, 212):
		waves.step(yard.stage, tick)
	assert_eq(run.wave, 5)
	waves.step(yard.stage, 212)
	assert_eq(run.wave, 6)
	assert_eq(waves.seconds_left(212), 45.0)
	assert_eq(arena.hostiles.size(), 1)
	assert_false(arena.squad_ai.owns(departed))
	arena.damage(arena.rivet, arena.rivet.max_hp, shot.shooter_id, shot.weapon)
	assert_eq(run.death_by, departed.archetype)
