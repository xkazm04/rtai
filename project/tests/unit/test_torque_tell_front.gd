extends GutTest
## n40 bossart (--bossart-n40): while Torque tells or strikes with Rivet a step in front of him,
## his card sorts over Rivet; between blows, or with the flag off, the depth sort is as before.


func after_each() -> void:
	BossArtN40.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(4).stream(spec.rng), Vector2.ZERO)
	f.start()
	return f


func test_his_tell_sorts_over_a_rivet_in_front() -> void:
	BossArtN40.forced = 1
	var f: BossFight = _fight()
	var hero: Vector2 = f.body.pos + Vector2(0.4, 1.0)
	f.state = BossFight.State.IDLE
	assert_eq(TorqueTellFront.z(f, hero, null), 0, "between blows: behind Rivet")
	f.state = BossFight.State.WINDUP
	assert_eq(TorqueTellFront.z(f, hero, null), TorqueBodyView.FRONT_Z, "his tell over Rivet")
	f.state = BossFight.State.ACTIVE
	assert_eq(TorqueTellFront.z(f, hero, null), TorqueBodyView.FRONT_Z, "and the blow")
	var aside: Vector2 = f.body.pos + Vector2(3.0, 1.0)
	assert_eq(TorqueTellFront.z(f, aside, null), 0, "Rivet aside covers nothing")


func test_off_the_depth_sort_is_untouched() -> void:
	BossArtN40.forced = 0
	var f: BossFight = _fight()
	f.state = BossFight.State.WINDUP
	var hero: Vector2 = f.body.pos + Vector2(0.4, 1.0)
	assert_eq(TorqueTellFront.z(f, hero, null), TorqueBodyView.depth(f.body.pos, hero, null))
	var behind: Vector2 = f.body.pos + Vector2(0.0, -1.0)
	assert_eq(TorqueTellFront.z(f, behind, null), TorqueBodyView.FRONT_Z, "nearer: over him")
