extends GutTest
## Minimum separation, cross-body fire and attacks at the edge of melee range.


func _stage(key: StringName, gap: float) -> DuelStage3D:
	var stage := DuelStage3D.new()
	stage.preview = true
	stage.boss_id = &"servo"
	stage.weapon = key
	add_child(stage)
	var d := stage.duel
	d.tick = d.INTRO
	d.player = d.boss + Vector2.DOWN * gap
	return stage


func _pincer(d: DuelState3D) -> void:
	for i: int in 3:
		d.tick += 16
		d.gear.reply.struck(d)
	d.move = d.gear.reply.choose(d)
	d.duration = d.move.tell
	d.left = d.duration - 15
	d.gear.focus = 0


func _attack(stage: DuelStage3D) -> void:
	var d := stage.duel
	for i: int in d.gear.stroke.contact + 1:
		d.step(Vector2.ZERO, d.STRIKE)
		stage._pose()


func test_a_point_blank_block_is_in_front_of_the_muzzle() -> void:
	for key: StringName in [&"pistol", &"machine_gun"]:
		var stage := _stage(key, 2.08)
		_pincer(stage.duel)
		_attack(stage)
		var g := stage.worker.grip
		var ray := g.impact - g.muzzle
		assert_has(stage.duel.cues, &"clang")
		assert_gt(ray.length(), .05, key)
		assert_lt(g.frame.global_basis.z.angle_to(ray), .002, key)
		stage.free()


func test_vaulting_a_crossed_rotor_keeps_the_hit_ahead_of_the_gun() -> void:
	for key: StringName in [&"pistol", &"machine_gun"]:
		var stage := _stage(key, 2.08)
		var d := stage.duel
		_pincer(d)
		d.air = 22 + d.gear.stroke.contact
		_attack(stage)
		var g := stage.worker.grip
		var ray := g.impact - g.muzzle
		assert_has(d.cues, &"clang")
		assert_gt(d.height(), 1.8)
		assert_gt(ray.length(), .05, key)
		assert_lt(g.frame.global_basis.z.angle_to(ray), .002, key)
		stage.free()


func test_a_close_turn_keeps_the_rotary_gun_in_both_hands() -> void:
	var stage := _stage(&"machine_gun", 2.08)
	_attack(stage)
	var w := stage.worker
	var g := w.grip
	var point := w.to_global(Vector3(1.48, 2.77, 2.11))
	var start := g.sight(point)
	var socket := g.frame.to_global(ServoHardware3D.SIDE_GRIP)
	w.support(socket)
	var hand := w.glove[1].to_global(Vector3.DOWN * .421)
	assert_lt(hand.distance_to(socket), .132)
	assert_lt(g.frame.global_basis.z.angle_to(point - start), .002)
	stage.free()


func test_the_distant_cut_leans_through_the_boot_without_stretching_the_steel() -> void:
	var near := _stage(&"sword", 3.8)
	_attack(near)
	var far := _stage(&"sword", 4.86)
	_attack(far)
	var g := far.worker.grip
	assert_has(far.duel.cues, &"hit")
	assert_gt(far.duel.distance(), 3.64)
	assert_gt(far.worker.coat.position.z - near.worker.coat.position.z, .25)
	var lead := far.worker.to_local(far.worker.boot[0].global_position)
	var planted := near.worker.to_local(near.worker.boot[0].global_position)
	assert_gt(lead.z - planted.z, .09)
	assert_almost_eq(g.edge.distance_to(g.root), ServoHardware3D.EDGE.length(), .001)
	far.free()
	near.free()
