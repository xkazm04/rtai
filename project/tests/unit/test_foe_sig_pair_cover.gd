extends GutTest
## n34 foes F2: FoeSigPairCover picks a box corner on Rivet's side as the SWAT flank point.

var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
var box: Rect2 = Rect2(12, 6, 1, 1)
var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [box], null, 0.45)
var pit: EnemyPit


func before_each() -> void:
	LaunchArgs.parse(["--foe-flank=cover"])
	pit = EnemyPit.new(roster, null)
	pit.bounds = Rect2(-29, -29, 58, 58)
	pit.rivet_pos = Vector2(10, 0)


func after_each() -> void:
	LaunchArgs.parse()


func _swat(id: int, at: Vector2) -> EnemyAgent:
	var e: EnemyAgent = EnemyAgent.new()
	e.id = id
	e.arch = roster.archetype(&"swat")
	e.pos = at
	return e


func test_the_flank_is_a_corner_that_sees_rivet_off_the_holder_line() -> void:
	var holder: EnemyAgent = _swat(1, Vector2(0, 0))
	var mover: EnemyAgent = _swat(2, Vector2(4, 3))
	var budget: int = map.cover_searches
	var goal: Vector2 = FoeSigPairCover.goal(holder, mover, pit, map)
	assert_true(goal.is_finite())
	assert_eq(map.cover_searches, budget, "the squad's cover budget is not spent")
	assert_true(map.clear_line(goal, pit.rivet_pos))
	assert_false(box.has_point(goal))
	assert_lt(goal.distance_to(box.get_center()), 1.6, "a corner of the box")
	var hold: Vector2 = pit.rivet_pos.direction_to(holder.pos)
	var bearing: float = rad_to_deg(absf(hold.angle_to(pit.rivet_pos.direction_to(goal))))
	assert_gte(bearing, FoeSigPairCover.MIN_DEG)
	assert_gte(mover.pos.distance_to(goal), FoeSigPairCover.MIN_LEG_M)


func test_no_corner_on_the_holder_line_or_too_close() -> void:
	var holder: EnemyAgent = _swat(1, Vector2(12, 12))
	var mover: EnemyAgent = _swat(2, Vector2(4, 3))
	assert_false(
		FoeSigPairCover.goal(holder, mover, pit, map).is_finite(), "same bearing as holder"
	)
	holder.pos = Vector2(0, 0)
	mover.pos = Vector2(12.5, 5)
	assert_false(FoeSigPairCover.goal(holder, mover, pit, map).is_finite(), "no real leg")


func test_off_and_row_default_keep_the_street_flank() -> void:
	var holder: EnemyAgent = _swat(1, Vector2(0, 0))
	var mover: EnemyAgent = _swat(2, Vector2(4, 3))
	LaunchArgs.parse(["--foe-flank=off"])
	assert_false(FoeSigPairCover.goal(holder, mover, pit, map).is_finite())
	LaunchArgs.parse([])
	assert_eq(FoeSigPairCover.on(mover.arch.sig), mover.arch.sig.flank_cover)
	assert_eq(FoeSigPairCover.goal(holder, mover, pit, null), Vector2.INF)


func test_corners_push_out_along_the_diagonal() -> void:
	var points: Array[Vector2] = FoeSigPairCover.corners(Rect2(0, 0, 2, 2), 1.0)
	assert_eq(points.size(), 4)
	assert_almost_eq(points[0], Vector2(-0.7071, -0.7071), Vector2(0.001, 0.001))
	assert_almost_eq(points[2], Vector2(2.7071, 2.7071), Vector2(0.001, 0.001))
