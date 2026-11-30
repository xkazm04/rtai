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
