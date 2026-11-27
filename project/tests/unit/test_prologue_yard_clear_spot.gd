extends GutTest

const RADIUS: float = 1.0


func _plan() -> PrologueYard:
	var plan: PrologueYard = PrologueYard.new()
	var wreck: PrologueYard.Wreck = PrologueYard.Wreck.new()
	wreck.id = "pocket"
	wreck.footprint = Rect2(0.0, 0.0, 10.0, 4.0)
	wreck.solids = [Rect2(0.0, 0.0, 3.0, 4.0), Rect2(6.0, 0.0, 3.0, 4.0)]
	plan.wrecks.append(wreck)
	return plan


func _gap(plan: PrologueYard, at: Vector2) -> float:
	var least: float = INF
	for solid: Rect2 in plan.wrecks[0].solids:
		var near: Vector2 = at.clamp(solid.position, solid.end)
		least = minf(least, at.distance_to(near))
	return least


func test_spot_in_the_pocket_comes_out_clear_of_both_solids() -> void:
	var plan: PrologueYard = _plan()
	var out: Vector2 = plan.clear_spot(Vector2(3.3, 2.0), RADIUS)
	assert_ne(out, Vector2(3.3, 2.0))
	assert_gte(_gap(plan, out), RADIUS - 0.001)


func test_spot_outside_every_footprint_is_unchanged() -> void:
	var at: Vector2 = Vector2(20.0, 20.0)
	assert_eq(_plan().clear_spot(at, RADIUS), at)


func test_spot_already_clear_inside_a_footprint_is_unchanged() -> void:
	var at: Vector2 = Vector2(4.5, 2.0)
	assert_eq(_plan().clear_spot(at, RADIUS), at)
