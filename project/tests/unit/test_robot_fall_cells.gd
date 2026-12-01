extends GutTest

var previous: ViewMode
var host: ArenaRobotRigs


func before_each() -> void:
	previous = ViewMode.shared()
	LaunchArgs.parse(["--robot-wrecks=on"])
	host = add_child_autofree(ArenaRobotRigs.new())
	host.rigs = autofree(CharacterRigs.new())
	host.rigs.add_child(host.rigs.rest)
	host.rigs.add_child(host.rigs.pool())
	host.pipe = DeathPipe.make(ReactTable.shipped())
	host.arena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(11).stream(&"combat")
	)


func after_each() -> void:
	ViewMode._shared = previous
	LaunchArgs.parse()


func _kill(kind: StringName, blunt: bool) -> RobotDeathFall:
	var h: Fighter = Fighter.make(
		Fighter.Kind.GUARD, host.arena.hostiles.size() + 1, Vector2(-4, 2), 8
	)
	h.archetype = kind
	h.machine = true
	h.facing = Vector2.LEFT
	host.arena.hostiles.append(h)
	host._process(0.0)
	h.hp = 0.0
	h.hurt_tick = host.arena.tick
	h.hurt_dir = Vector2.LEFT
	var weapon: StringName = &"stomp" if blunt else &"pistol"
	host.arena.kill_landed.emit(h, weapon, Vector2.LEFT, h.pos, &"shot")
	host._process(0.0)
	return host.deaths.fx_of(h.id) as RobotDeathFall


func _at(fx: RobotDeathFall, age: int) -> void:
	host.arena.tick = fx.born + age
	host._process(0.0)
	fx.step()


func _strip(kind: StringName, blunt: bool) -> void:
	var fx: RobotDeathFall = _kill(kind, blunt)
	assert_not_null(fx, kind)
	if fx == null:
		return
	var start: int = 24 if blunt else 18
	var end: int = 40 if blunt else 42
	_at(fx, start - 1)
	assert_true(fx.pivot.visible, kind)
	assert_null(fx.cell, kind)
	_at(fx, start)
	assert_not_null(fx.cell, kind)
	if fx.cell == null:
		return
	assert_false(fx.pivot.visible, kind)
	assert_false(fx.source.visible, kind)
	assert_true(fx.cell.is_visible_in_tree(), kind)
	assert_eq(fx.cell.texture.resource_path, CastCards.current(kind).fall, kind)
	assert_eq(fx.cell.frame_coords, Vector2i(fx.source.frame_coords.x, 0), kind)
	assert_eq(fx.cell.flip_h, fx.source.flip_h, kind)
	assert_eq(fx.cell.offset, fx.source.offset, kind)
	assert_eq(fx.cell.scale, fx.source.scale, kind)
	assert_eq(fx.cell.rotation, 0.0, kind)
	_at(fx, end - 1)
	assert_eq(fx.cell.frame_coords.y, 1, kind)
	_at(fx, end)
	assert_eq(fx.cell.frame_coords.y, 2, kind)
	_at(fx, 180)
	assert_eq(fx.cell.frame_coords.y, 2, kind)
	assert_eq(fx.landed.position, Vector2.ZERO if kind == &"sentry_turret" else fx.pivot.position)


func test_each_machine_uses_its_own_registered_fall_at_both_pitches() -> void:
	for pitch: String in ["tilt70", "tilt"]:
		ViewMode.select(pitch)
		for kind: StringName in RobotDeathFx.HEIGHT_M:
			_strip(kind, false)


func test_a_blunt_blow_buckles_before_its_drawn_fall() -> void:
	ViewMode.select("tilt70")
	LaunchArgs.parse(["--robot-wrecks=on", "--robot-death-as=blunt"])
	for kind: StringName in RobotDeathFx.HEIGHT_M:
		_strip(kind, true)


func test_a_landed_wreck_tracks_a_pitch_change_without_another_fall() -> void:
	ViewMode.select("tilt70")
	var fx: RobotDeathFall = _kill(&"sentry_turret", false)
	_at(fx, 50)
	var old_pose: Node2D = fx.landed
	var old_texture: Texture2D = fx.cell.texture
	ViewMode.select("tilt")
	_at(fx, 51)
	assert_false(is_instance_valid(old_pose))
	assert_ne(fx.cell.texture, old_texture)
	assert_eq(fx.cell.texture.resource_path, CastCards.current(&"sentry_turret").fall)
	assert_eq(fx.cell.frame_coords.y, 2)
	assert_eq(fx.landed.position, Vector2.ZERO)
	assert_false(fx.pivot.visible)


func test_a_late_fall_sheet_keeps_the_impact_pose_until_its_own_strip_arrives() -> void:
	ViewMode.select("tilt70")
	var fx: RobotDeathFall = _kill(&"robot_gunner", false)
	var fall: Texture2D = fx.source.texture
	fx.source.texture = null
	fx.pose(18)
	assert_null(fx.cell)
	fx.source.texture = (fx.body.get_child(0) as Sprite2D).texture
	fx.pose(19)
	assert_null(fx.cell)
	assert_true(fx.pivot.visible)
	fx.source.texture = fall
	fx.pose(42)
	assert_eq(fx.cell.texture, fall)
	assert_eq(fx.cell.frame_coords.y, 2)


func test_comparison_keeps_the_riddled_standing_copy() -> void:
	LaunchArgs.parse()
	assert_true(RobotDeathDecay.enabled())
	ViewMode.select("tilt70")
	LaunchArgs.parse(["--robot-wrecks=off"])
	var fx: RobotDeathFall = _kill(&"robot_gunner", false)
	_at(fx, 90)
	assert_null(fx.cell)
	assert_true(fx.pivot.visible)
	assert_almost_eq(absf(fx.pivot.rotation), RobotDeathFall.LIE_RAD, 0.001)
