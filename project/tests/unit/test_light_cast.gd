extends GutTest
## n43 light: which lamp a body's shadow falls away from (LightCast), and the strip it is drawn on.


func before_each() -> void:
	LightN43.forced = 1


func after_each() -> void:
	LightN43.forced = -1


func _lamp(at: Vector2, key: int, reach: float = 8.0) -> LightCast.Lamp:
	var l: LightCast.Lamp = LightCast.Lamp.new()
	l.at = at
	l.reach = reach
	l.key = key
	return l


func test_the_table_loads_and_names_only_kinds_the_lights_have() -> void:
	var cast: LightCast = LightCast.shipped()
	assert_between(cast.max_bodies, 1, 8, "at most eight bodies")
	assert_lt(cast.len_min, cast.len_max)
	var layer: LightLayer = autofree(LightLayer.new())
	var made: Array[StringName] = [&"enemy_muzzle_flash", &"rivet_muzzle_pool"]
	for kind: StringName in cast.throws:
		assert_true(layer.kinds.has(kind) or made.has(kind), "%s is a light kind" % kind)


func test_a_shadow_is_strongest_near_the_lamp_and_gone_at_its_reach() -> void:
	var l: LightCast.Lamp = _lamp(Vector2.ZERO, 0)
	assert_gt(l.strength(Vector2(2, 0)), l.strength(Vector2(6, 0)))
	assert_eq(l.strength(Vector2(8.1, 0)), 0.0)
	assert_eq(l.strength(Vector2(0.05, 0)), 0.0, "straight overhead throws nothing")


func test_a_cone_throws_only_inside_its_beam() -> void:
	var l: LightCast.Lamp = _lamp(Vector2.ZERO, 0)
	l.cone = deg_to_rad(24.0)
	assert_gt(l.strength(Vector2(3, 0)), 0.5)
	assert_eq(l.strength(Vector2(0, 3)), 0.0)


func test_a_body_keeps_its_lamp_until_another_is_clearly_stronger() -> void:
	var cast: LightCast = LightCast.shipped()
	var both: Array[LightCast.Lamp] = [_lamp(Vector2(-5.5, 0), 1), _lamp(Vector2(5.5, 0), 2)]
	assert_eq(cast.pick(both, Vector2(0.2, 0), 1).key, 1, "just past the middle: the old lamp")
	assert_eq(cast.pick(both, Vector2(2.0, 0), 1).key, 2, "well past it: the new one")
	assert_null(cast.pick(both, Vector2(0, 30), -1), "out of every lamp's reach")


func test_a_passing_headlight_and_a_shot_take_over_from_the_street_lamp() -> void:
	var cast: LightCast = LightCast.shipped()
	var layer: LightLayer = autofree(LightLayer.new())
	var lamp: int = layer.add(&"street_lamp", Vector2(0, -64), 0.0, 0)
	var at: Vector2 = Vector2.ZERO
	var alone: Array[LightCast.Lamp] = cast.lamps(layer.pool, layer.kinds, 0)
	assert_eq(cast.pick(alone, at, -1).key, lamp)
	for kind: StringName in [&"headlight", &"muzzle_flash", &"explosion"]:
		var i: int = layer.add(kind, Vector2(-96, 0), 0.0, 0)
		var both: Array[LightCast.Lamp] = cast.lamps(layer.pool, layer.kinds, 0)
		assert_eq(cast.pick(both, at, lamp).at, Vector2(-3, 0), "%s wins" % kind)
		layer.pool.used[i] = 0


func test_a_shadow_grows_with_the_distance_and_stays_short() -> void:
	var cast: LightCast = LightCast.shipped()
	assert_lt(cast.length_k(1.0, 3.4), cast.length_k(3.0, 3.4))
	assert_eq(cast.length_k(60.0, 3.4), cast.len_max)


func test_the_pools_lights_become_lamps_and_a_spent_flash_does_not() -> void:
	var cast: LightCast = LightCast.shipped()
	var layer: LightLayer = autofree(LightLayer.new())
	assert_gt(layer.add(&"lamp_disc", Vector2(64, 32), 0.0, 0), -1)
	assert_gt(layer.add(&"muzzle_flash", Vector2.ZERO, 0.0, 0), -1)
	var now: Array[LightCast.Lamp] = cast.lamps(layer.pool, layer.kinds, 1)
	assert_eq(now.size(), 2)
	assert_eq(now[0].at, Vector2(2, 1), "metres")
	assert_true(now[1].timed)
	assert_eq(cast.lamps(layer.pool, layer.kinds, 40).size(), 1)


func test_the_flag_swaps_in_the_lights_that_carry() -> void:
	var on: LightLayer = autofree(LightLayer.new())
	LightN43.forced = 0
	var off: LightLayer = autofree(LightLayer.new())
	for kind: StringName in [&"lamp_pool", &"shop_spill", &"headlight"]:
		var far: float = on.kinds[kind]["radius_m"]
		var near: float = off.kinds[kind]["radius_m"]
		assert_gt(far, near, "%s carries further under the flag" % kind)


func test_the_head_end_lies_away_from_the_light_and_the_feet_stay() -> void:
	for a: float in [0.0, 0.7, 1.6, 3.0, 4.4]:
		var dir: Vector2 = Vector2.from_angle(a)
		var t: Transform2D = LampShadowBody.ground_basis(dir, 0.8, Vector2(100, 50))
		assert_almost_eq(t * Vector2.ZERO, Vector2(100, 50), Vector2.ONE * 0.001)
		var head: Vector2 = t * Vector2(0, -50) - Vector2(100, 50)
		assert_almost_eq(head, dir * 40.0, Vector2.ONE * 0.01)
		assert_gte((t.x).length(), LampShadowBody.PROFILE_K - 0.001, "never a sliver")


func test_with_the_flag_off_nothing_is_mounted() -> void:
	LightN43.forced = 0
	var layer: CanvasLayer = add_child_autofree(CanvasLayer.new())
	LampShadows.attach(layer)
	assert_eq(layer.get_child_count(), 0)
	LightN43.forced = 1
	LampShadows.attach(layer)
	assert_eq(layer.get_child_count(), 1)


func test_a_roll_and_a_leap_leave_the_contact_shadow_alone() -> void:
	var rig: CutRig = autofree(CutRig.new())
	rig.plan = BodyPlan.new()
	assert_eq(LampShadows.grounded(rig), 1.0, "standing")
	rig.clips.roll_t = 0.2
	assert_eq(LampShadows.grounded(rig), 0.0, "balled up in a roll")
	rig.clips.roll_t = 0.0
	rig.set_meta(RigCastShadows.CAST_LIFT, -400.0)
	assert_eq(LampShadows.grounded(rig), 0.0, "in the air")
