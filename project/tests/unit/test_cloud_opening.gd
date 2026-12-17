extends GutTest


func test_default_confirmations_and_pilot_share_the_opening() -> void:
	for autopilot: bool in [true, false]:
		var d := CloudBattle03.new()
		var pilot := CloudPilot03.new()
		var actors: Array[int] = []
		var commands: Array[int] = []
		var changes: Array[int] = []
		while d.turns <= 4 and d.tick < 900:
			if autopilot:
				pilot.decide(d)
				d.advance(pilot.option, pilot.tap)
			else:
				d.advance(-1, d.stage == d.Stage.CHOOSE)
			if d.stage == d.Stage.CAST and d.age == d.contact:
				actors.append(d.actor)
				commands.append(d.kind)
				changes.append(d.change[0])
		assert_eq(actors, [2, d.FOE, 1, 0])
		assert_eq(commands, [d.Action.STRIKE, d.Action.DIVE, d.Action.LINK, d.Action.STRIKE])
		assert_eq(changes, [0, -73, 62 if autopilot else 47, 0])
		assert_eq(d.tuned, [0, 1, 0])
		assert_eq(d.strikes, 2)


func test_first_order_can_be_replaced_and_the_hostile_reply_is_not_scripted() -> void:
	var d := CloudBattle03.new()
	assert_eq(d.actor, 2)
	assert_eq(d.watch.order.slice(0, 4), [2, 3, 1, 0])
	d.advance(d.Action.COVER, true)
	assert_eq(d.kind, d.Action.COVER)
	for i: int in d.duration:
		d.advance(-1, false)
	assert_eq(d.actor, d.FOE)
	assert_true(d.blocked)
	for i: int in d.contact:
		d.advance(-1, false)
	assert_eq(d.change[0], -CloudImpact03.incoming(false, false, 1, false))
	assert_eq(d.hp[d.FOE], d.MAX_HP[d.FOE])


func test_rifle_cycles_only_one_damage_event_for_each_burst() -> void:
	var d := CloudBattle03.new()
	var pilot := CloudPilot03.new()
	var counts: Array[int] = [0, 0]
	var hits: Array[int] = [0, 0]
	while d.tick < 1750 and counts[1] < 4:
		var before: int = d.hp[d.FOE]
		pilot.decide(d)
		d.advance(pilot.option, pilot.tap)
		if CloudRifle03.firing(d):
			counts[d.kind] += int(CloudRifle03.report(d))
			hits[d.kind] += int(before > d.hp[d.FOE])
	assert_eq(counts, [4, 4])
	assert_eq(hits, [1, 1])


func test_bore_and_visors_face_their_targets_even_with_a_moving_prow() -> void:
	var stage := Node3D.new()
	add_child_autofree(stage)
	var rivet := CloudFighter03.new()
	var daystar := CloudManta03.new()
	stage.add_child(rivet)
	stage.add_child(daystar)
	rivet.build(0)
	daystar.build()
	var d := CloudBattle03.new()
	var pilot := CloudPilot03.new()
	var frames: int = 0
	while d.turns <= 4 and d.tick < 900:
		pilot.decide(d)
		d.advance(pilot.option, pilot.tap)
		daystar.pose(d)
		var aim := daystar.prow.to_global(Vector3(0, 0, .53))
		rivet.pose(d, aim)
		if d.stage == d.Stage.CAST and d.age == d.contact:
			frames += 1
			var gaze: Vector3 = rivet.head.global_position.direction_to(aim)
			assert_gt(gaze.dot(rivet.head.global_basis.z.normalized()), .94)
			var to_rivet: Vector3 = daystar.prow.global_position.direction_to(
				rivet.chest.global_position
			)
			assert_gt(to_rivet.dot(daystar.prow.global_basis.z.normalized()), .93)
			if d.actor == 0:
				var shot: Vector3 = rivet.rifle.global_position.direction_to(aim)
				assert_gt(shot.dot(rivet.rifle.global_basis.z.normalized()), .99)
				assert_lt(rivet.position.distance_to(CloudFighter03.HOME[0]), .24)
	assert_eq(frames, 4)


func test_grips_remain_attached_through_aim_recoil_and_recovery() -> void:
	var bot := CloudFighter03.new()
	add_child_autofree(bot)
	bot.build(0)
	var d := CloudBattle03.new()
	var pilot := CloudPilot03.new()
	var error: float = 0.
	var poses: int = 0
	while d.turns <= 4 and d.tick < 900:
		pilot.decide(d)
		d.advance(pilot.option, pilot.tap)
		if d.actor != 0:
			continue
		bot.pose(d, CloudManta03.HOME + Vector3.UP * sin(.06 * d.tick))
		poses += 1
		for i: int in 2:
			var v: Vector3 = CloudRifle03.TRIGGER if i == 0 else CloudRifle03.FORE_END
			var socket: Vector3 = bot.rifle.to_global(v)
			var palm: Vector3 = bot.hands[i].to_global(Vector3.DOWN * CloudLimbs03.REACH[0])
			error = maxf(error, palm.distance_to(socket))
	assert_gt(poses, 90)
	assert_lt(error, .0001)


func test_command_rows_keep_their_mouse_targets_when_selected() -> void:
	var canvas := Control.new()
	add_child_autofree(canvas)
	var sheet := CloudCommands03.new(canvas, CloudInk03.new(canvas))
	for selected: int in 4:
		for i: int in 4:
			var row := Vector2(151., -209. + 55. * i)
			assert_eq(sheet.hover(row, selected), i)
			assert_eq(sheet.hover(row + Vector2.RIGHT * 143., selected), -1)
			assert_eq(sheet.hover(row + Vector2.DOWN * 28., selected), -1)


func test_downed_rivet_keeps_the_muzzle_and_magazine_above_deck() -> void:
	var bot := CloudFighter03.new()
	add_child_autofree(bot)
	bot.build(0)
	var d := CloudBattle03.new()
	d.hp[0] = 0
	var low: float = 1.
	for i: int in 180:
		d.advance(-1, false)
		bot.pose(d, CloudManta03.HOME)
		low = minf(low, bot.rifle.to_global(CloudRifle03.MUZZLE).y - .14)
		low = minf(low, bot.rifle.to_global(Vector3(0, -.57, .79)).y)
	assert_gt(low, 0.)
