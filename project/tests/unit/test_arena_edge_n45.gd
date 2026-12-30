extends GutTest
## n45 (--arena-edge-n45): kerb, slabs and houses beside a boss's floor. Paint only.

const BOSSES: Array[StringName] = [&"king", &"torque", &"kronk", &"krump", &"servo"]
## Rivet went this far off the floor at most in 24 bot fights.
const SEEN_OUT_M: float = 5.9


func test_every_boss_arena_has_a_yard_wider_than_rivet_was_seen_to_go() -> void:
	var plan: ArenaPlan = ArenaPlan.shipped()
	for id: StringName in BOSSES:
		var area: ArenaPlan.Area = plan.area(String(BossSpec.shipped(id).arena.area))
		var edge: ArenaEdge = autofree(ArenaEdge.of(plan, area.rect.get_center()))
		assert_not_null(edge, id)
		assert_true(edge.yard.encloses(area.rect.grow(SEEN_OUT_M)), "%s: room to stand" % id)
		assert_true(edge.floors.has(area.rect), "%s: a kerb round his floor" % id)
		assert_true(edge.fronts.all(func(f: String) -> bool: return GauntletFrontage.FRONTS.has(f)))


func test_a_house_inside_a_yard_stands_on_a_solid_box() -> void:
	var plan: ArenaPlan = ArenaPlan.shipped()
	var walls: ArenaWalls = ArenaWalls.from_stations(ArenaStations.shipped(), plan.base)
	var edge: ArenaEdge = autofree(ArenaEdge.of(plan, plan.area("boulevard").rect.get_center()))
	for b: Rect2 in edge.blocks:
		var foot: Vector2 = Vector2(b.get_center().x, b.end.y - 0.5)
		assert_ne(walls.push_out(foot, 0.1), foot, "nobody stands where the front is")


func test_a_floor_without_a_row_gets_none() -> void:
	assert_null(ArenaEdge.of(ArenaPlan.shipped(), Vector2(500.0, 500.0)))


func test_the_switch_off_adds_nothing() -> void:
	var floor: ArenaFloorView = autofree(ArenaFloorView.new())
	ArenaEdge.attach(floor, Vector2.ZERO)
	assert_eq(floor.get_child_count(), 0)
