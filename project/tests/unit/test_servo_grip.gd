extends GutTest
## Pose regressions use the real fitted gloves and equipped action clock.


func _duel(key: StringName) -> DuelState3D:
	var d := DuelState3D.new(&"servo")
	d.equip(key)
	d.tick = d.INTRO
	d.left = 500
	d.player = d.boss + Vector2.DOWN * (2.88 if key == &"sword" else 8.67)
	return d


func _mount(d: DuelState3D) -> DuelWorker3D:
	var worker := DuelWorker3D.new()
	add_child(worker)
	worker.setup(DuelKit3D.new(), d.gear)
	worker.animate(d)
	return worker


func test_return_cut_starts_on_opposite_hip_and_overhead_uses_both_hands() -> void:
	var d := _duel(&"sword")
	var w := _mount(d)
	var contacts: Array[int] = []
	var low: float = 8.
	var angle: float = 0.
	var clearance: float = 8.
	for step: int in 100:
		var old := w.grip.frame.basis
		d.step(Vector2.ZERO, d.STRIKE)
		w.animate(d)
		var blade := w.grip.frame.basis.z
		var point := Geometry3D.get_closest_point_to_segment(
			w.helmet.global_position, w.grip.root, w.grip.edge
		)
		clearance = minf(clearance, point.distance_to(w.helmet.global_position))
		angle = maxf(angle, old.z.angle_to(blade))
		low = minf(low, w.grip.edge.y)
		if d.combo == 2 and d.gear.age(d) == 0:
			assert_gt(blade.x, .27)
			assert_lt(blade.y, -.11)
		if d.combo == 3 and d.gear.age(d) == 5:
			var palm := w.glove[1].to_global(Vector3.DOWN * .421)
			assert_lt(blade.z, -.31)
			assert_lt(palm.distance_to(w.grip.root), .491)
		if &"slash" in d.cues:
			contacts.append(d.combo)
		if d.gear.shots >= 3 and d.gear.age(d) >= 18:
			break
	assert_eq(contacts, [1, 2, 3])
	assert_gt(low, .12)
	assert_lt(angle, 1.0)
	assert_gt(clearance, .29)
	w.free()


func test_visuals_freeze_on_the_hit_and_move_again_on_release() -> void:
	var d := _duel(&"sword")
	var w := _mount(d)
	for step: int in d.gear.stroke.contact + 1:
		d.step(Vector2.ZERO, d.STRIKE)
		w.animate(d)
	var held := w.grip.frame.global_transform
	assert_gt(d.freeze, 0)
	for step: int in d.freeze:
		d.step(Vector2.ZERO, 0)
		w.animate(d)
		assert_eq(w.grip.frame.global_transform, held)
	d.step(Vector2.ZERO, 0)
	w.animate(d)
	assert_ne(w.grip.frame.global_transform, held)
	w.free()


func test_each_bore_is_seated_on_its_mesh_and_points_at_the_live_release() -> void:
	for key: StringName in [&"pistol", &"machine_gun"]:
		var d := _duel(key)
		var w := _mount(d)
		var g := w.grip
		var point := DuelKit3D.at(d.boss, 3.8) + Vector3.RIGHT * .63
		var fired: int
		for step: int in 48:
			d.step(Vector2.RIGHT * .26, d.STRIKE)
			w.animate(d)
			if not (&"fire" in d.cues or &"spray" in d.cues):
				continue
			fired += 1
			var start := g.sight(point)
			var local := g.frame.to_local(start)
			var ray := start.direction_to(point)
			assert_lt(g.frame.global_basis.z.angle_to(ray), .001)
			if key == &"machine_gun":
				var offset := local - ServoHardware3D.MG_TIP
				assert_lt(absf(offset.length() - .101), .001)
				assert_gt(offset.y, .07)
				var palm := w.glove[1].to_global(Vector3.DOWN * .421)
				var support := g.frame.to_global(ServoHardware3D.SIDE_GRIP)
				assert_lt(palm.distance_to(support), .145)
			else:
				assert_lt(local.distance_to(ServoHardware3D.PISTOL_TIP), .001)
		assert_gt(fired, 1)
		w.free()


func test_empty_cell_leaves_the_socket_and_fresh_one_returns() -> void:
	for key: StringName in [&"pistol", &"machine_gun"]:
		var d := _duel(key)
		d.gear.units = 1
		var w := _mount(d)
		var holder := w.grip._loader
		var empty := false
		var distance := 0.
		for step: int in 118:
			d.step(Vector2.ZERO, 0 if d.gear.shots else d.STRIKE)
			w.animate(d)
			empty = empty or (holder._empty.visible and not holder._loaded.visible)
			if holder._empty.visible:
				var pos := holder._empty.global_position
				distance = maxf(distance, pos.distance_to(w.grip.root))
		assert_true(empty)
		assert_gt(distance, .7)
		assert_true(holder._loaded.visible)
		assert_false(holder._empty.visible)
		assert_eq(holder._loaded.position, holder._base)
		assert_eq(d.gear.units, d.gear.spec.capacity)
		w.free()


func test_pilot_gets_in_reach_before_committing_the_chain() -> void:
	var d := DuelState3D.new(&"servo")
	d.equip(&"sword")
	d.approach = d.ARRIVAL
	for step: int in 2600:
		DuelPilot3D.step(d)
		if d.ended():
			break
	assert_eq(d.hull, 0)
	assert_eq(d.gear.shots, d.gear.impacts + d.gear.reply.blocked)
	assert_gt(d.gear.reply.pierced, 0)
	assert_gt(d.gear.reply.blocked, 0)


func test_wrist_roll_settles_without_flipping_the_edge_on_the_return() -> void:
	var d := _duel(&"sword")
	var w := _mount(d)
	var settled := 0
	for step: int in 45:
		var old := w.grip.frame.basis.get_rotation_quaternion()
		d.step(Vector2.ZERO, d.STRIKE)
		w.animate(d)
		if d.combo == 2:
			break
		if d.gear.age(d) >= d.gear.stroke.contact + 5:
			var current := w.grip.frame.basis.get_rotation_quaternion()
			assert_lt(old.angle_to(current), .47)
			settled += 1
	assert_gte(settled, 5)
	w.free()


func test_spent_cell_keeps_its_trajectory_after_a_turn_and_lands_flat() -> void:
	for key: StringName in [&"pistol", &"machine_gun"]:
		var d := _duel(key)
		d.gear.units = 1
		var w := _mount(d)
		var loader := w.grip._loader
		var last: Vector3
		var count := 0
		var flat := false
		for step: int in 100:
			d.step(Vector2.ZERO, 0 if d.gear.shots else d.STRIKE)
			w.animate(d)
			var part := loader._empty
			if not part.visible:
				continue
			if not count:
				d.player = d.boss * 2. - d.player
			var pos := part.global_position
			if count:
				assert_lt(pos.distance_to(last), .31)
			if count >= 33:
				var basis := part.global_basis.orthonormalized()
				var axis := basis.x if key == &"machine_gun" else basis.z
				flat = absf(axis.y) > .999
				assert_gt(pos.y, .12)
			last = pos
			count += 1
		assert_gt(count, 35)
		assert_true(flat)
		w.free()
