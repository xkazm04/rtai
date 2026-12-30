extends GutTest
## n45 bystander-steps: a bystander makes way for Rivet on his own feet. No shift over a hand's
## width without a walk drawing, then back to what he did.

const PX: float = SimConst.PX_PER_M
## Rivet's run (px a tick).
const RUN_PX: float = 8.0 * PX / 60.0
const STRIP: Rect2 = Rect2(0.0, 0.0, 800.0, 40.0)


func _place(key: int = 41) -> StreetPlace:
	var t: StreetLifeTable = StreetLifeTable.shared()
	var place: StreetPlace = StreetPlace.new(t, key, STRIP.get_center(), STRIP)
	assert_true(place.stage(t.scenes[&"argument"], 1, 400.0))
	return place


## Rivet runs along the pavement through the scene; the furthest anybody is carried in one tick
## while showing a standing drawing, and how often anybody showed a walk.
func _run_past(give_way: bool) -> Vector2:
	var place: StreetPlace = _place()
	var env: StreetEnv = StreetEnv.new()
	env.give_way = give_way
	var carried: float = 0.0
	var walked: int = 0
	var x: float = 100.0
	for tick: int in 260:
		env.tick = tick
		x += RUN_PX
		env.see_rivet(Vector2(x, 24.0), 1)
		var before: Array[Vector2] = []
		for p: StreetPerson in place.people:
			before.append(p.pos)
		place.step(env)
		for i: int in place.people.size():
			var p: StreetPerson = place.people[i]
			if p.pose == &"walk":
				walked += 1
			else:
				carried = maxf(carried, p.pos.distance_to(before[i]))
	return Vector2(carried, walked)


func test_nobody_is_dragged_along_on_a_standing_drawing() -> void:
	var on: Vector2 = _run_past(true)
	assert_lte(on.x, StreetGiveWay.HAND_PX)
	assert_gt(on.y, 10.0, "they stepped")


func test_without_the_switch_it_is_as_before() -> void:
	assert_gt(_run_past(false).x, StreetGiveWay.HAND_PX, "the glide this replaces")


func test_they_step_out_of_his_line_and_go_back() -> void:
	var place: StreetPlace = _place()
	var env: StreetEnv = StreetEnv.new()
	env.give_way = true
	var home: Array[Vector2] = []
	for p: StreetPerson in place.people:
		home.append(p.pos)
	var gaps: PackedFloat32Array = PackedFloat32Array()
	var x: float = 100.0
	for tick: int in 600:
		env.tick = tick
		x += RUN_PX
		env.see_rivet(Vector2(x, 20.0), 1)
		place.step(env)
		for p: StreetPerson in place.people:
			if absf(p.pos.x - x) < RUN_PX:
				@warning_ignore("return_value_discarded")
				gaps.append(absf(p.pos.y - 20.0))
	for gap: float in gaps:
		assert_gt(gap, 0.4 * PX, "beside him as he goes by, not under him")
	assert_gt(gaps.size(), 0)
	for i: int in place.people.size():
		assert_lt(place.people[i].pos.distance_to(home[i]), 0.7 * PX, "back at what he did")


## Wherever across the pavement Rivet runs: who ends beside him was run into, never walked there.
func test_nobody_walks_in_under_him() -> void:
	for line: float in [2.0, 8.0, 14.0, 20.0, 26.0, 32.0, 38.0]:
		var place: StreetPlace = _place()
		var env: StreetEnv = StreetEnv.new()
		env.give_way = true
		var x: float = 100.0
		for tick: int in 400:
			env.tick = tick
			x += RUN_PX
			env.see_rivet(Vector2(x, line), 1)
			var before: Array[Vector2] = []
			for p: StreetPerson in place.people:
				before.append(p.pos)
			place.step(env)
			for i: int in place.people.size():
				var p: StreetPerson = place.people[i]
				if p.pos.distance_to(env.rivet) < 0.6 * PX:
					assert_lt(before[i].distance_to(env.rivet), 0.6 * PX + 0.5, "line %s" % line)


func test_with_no_ground_to_give_he_stands_and_looks() -> void:
	var place: StreetPlace = _place()
	var env: StreetEnv = StreetEnv.new()
	env.give_way = true
	var p: StreetPerson = place.people[0]
	p.pos = Vector2(p.pos.x, STRIP.end.y)
	env.see_rivet(Vector2(p.pos.x - 64.0, STRIP.end.y - 6.0), 1)
	env.see_rivet(env.rivet + Vector2(RUN_PX, 0.0), 1)
	var was: Vector2 = p.pos
	place.step(env)
	assert_eq(p.pos, was, "against the kerb, he does not cross in front of him")
	assert_eq(p.pose, &"stand")
	assert_eq(p.face, StreetEnv.octant(env.rivet - p.pos))


func test_he_waits_turned_to_rivet_while_rivet_stands() -> void:
	var place: StreetPlace = _place()
	var env: StreetEnv = StreetEnv.new()
	env.give_way = true
	var at: Vector2 = Vector2(400.0, 24.0)
	for tick: int in 300:
		env.tick = tick
		env.see_rivet(at, 1)
		place.step(env)
	for p: StreetPerson in place.people:
		assert_gt(p.pos.distance_to(at), 2.0 * PX, "the room the street keeps")
		assert_eq(p.pose, &"stand")
		assert_eq(p.face, StreetEnv.octant(at - p.pos))
		assert_eq(p.item, &"")


func test_a_jump_of_metres_is_not_running() -> void:
	var env: StreetEnv = StreetEnv.new()
	env.see_rivet(Vector2.ZERO, 1)
	env.see_rivet(Vector2(RUN_PX, 0.0), 1)
	assert_almost_eq(env.going.x, 8.0 * PX, 0.1)
	env.see_rivet(Vector2(900.0, 0.0), 1)
	assert_eq(env.going, Vector2.ZERO)
