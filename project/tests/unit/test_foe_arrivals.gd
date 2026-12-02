extends GutTest
## wk 04 FoeArrivals (07's VC-17 ask): a wave asks for a car's crew; the car side unloads them
## beside the car as squad members, or reports the car lost and nobody spawns.

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -40, 80, 80), [], null, 0.45)
	arena.guard_map = map
	squad = ArenaSquad.new(map)
	arena.squad_ai = squad


func test_a_request_is_announced_and_waits() -> void:
	var seen: Array[int] = []
	@warning_ignore("return_value_discarded")
	squad.arrivals.requested.connect(func(r: FoeArrivals.Request) -> void: seen.append(r.id))
	var crew: Array[StringName] = [&"patrol_cop", &"patrol_cop"]
	var r: FoeArrivals.Request = squad.arrivals.request(
		&"cruiser", crew, Vector2(5, 0), Vector2.UP, 2
	)
	assert_eq(seen, [1])
	assert_eq(r.state, &"driving")
	assert_eq(squad.arrivals.pending().size(), 1)
	assert_eq(arena.hostiles.size(), 0, "nobody spawns before the car arrives")


func test_unload_spawns_the_crew_beside_the_car_as_squad_members() -> void:
	var crew: Array[StringName] = [&"patrol_cop", &"swat"]
	var r: FoeArrivals.Request = squad.arrivals.request(
		&"cruiser", crew, Vector2(5, 0), Vector2.RIGHT, 1
	)
	var out: Array[Fighter] = squad.arrivals.unload(r, squad, arena, Vector2(5, 0), Vector2.RIGHT)
	assert_eq(out.size(), 2)
	assert_eq(out[0].archetype, &"patrol_cop")
	assert_eq(out[1].archetype, &"swat")
	for f: Fighter in out:
		assert_true(squad.owns(f), "a crew member is a squad (wave) member")
		assert_almost_eq(f.pos.y, FoeArrivals.DOOR_OUT_M, 0.6, "on the car's right-hand side")
	assert_eq(r.state, &"unloaded")
	assert_eq(squad.arrivals.pending().size(), 0)
	assert_eq(squad.arrivals.unload(r, squad, arena, Vector2(5, 0), Vector2.RIGHT).size(), 2)
	assert_eq(arena.hostiles.size(), 2, "a second unload spawns nobody")


func test_a_lost_car_spawns_nobody() -> void:
	var crew: Array[StringName] = [&"patrol_cop"]
	var r: FoeArrivals.Request = squad.arrivals.request(&"van", crew, Vector2.ZERO, Vector2.UP, 3)
	squad.arrivals.lost(r)
	assert_eq(r.state, &"lost")
	assert_eq(squad.arrivals.unload(r, squad, arena, Vector2.ZERO, Vector2.UP).size(), 0)
	assert_eq(arena.hostiles.size(), 0)


func test_door_points_line_up_along_the_car() -> void:
	var a: Vector2 = FoeArrivals.door_point(Vector2.ZERO, Vector2.RIGHT, 0, 2)
	var b: Vector2 = FoeArrivals.door_point(Vector2.ZERO, Vector2.RIGHT, 1, 2)
	assert_almost_eq(a, Vector2(-0.55, 1.2), Vector2.ONE * 1e-5)
	assert_almost_eq(b, Vector2(0.55, 1.2), Vector2.ONE * 1e-5)
