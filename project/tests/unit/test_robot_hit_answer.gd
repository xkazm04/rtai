extends GutTest


## Record an invalid draw request at the view boundary so a missing rig can
## be tested before there is a renderer or a card to receive its material.
class DrawProbe:
	extends RobotHitAnswer
	var missing: int = 0

	func _dress(card: Sprite2D, h: Fighter, b: Blow, age: int) -> void:
		if card == null:
			missing += 1
			return
		super._dress(card, h, b, age)


var _arena: CombatArena
var _answer: DrawProbe
var _host: ArenaRobotRigs
var _robot: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--hit-answer=on"])
	_host = autofree(ArenaRobotRigs.new())
	_host.add_child(_host.deaths)
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_host.arena = _arena
	_answer = DrawProbe.new()
	_answer.bind(_host)
	_host.add_child(_answer)
	_robot = Fighter.make(Fighter.Kind.GUARD, 8, Vector2.RIGHT * 3.0, 10.0)
	_robot.machine = true
	_robot.archetype = &"sentry_turret"


func after_each() -> void:
	LaunchArgs.parse()


func test_resisted_plate_rings_back_then_settles_without_a_hold() -> void:
	for age: int in [-2, -1, 10, 11, 20]:
		assert_eq(RobotHitAnswer.recoil(age, -1, 0), 0.0)
	for age: int in [0, 1]:
		assert_eq(RobotHitAnswer.recoil(age, -1, 0), 1.0)
	assert_almost_eq(RobotHitAnswer.recoil(2, -1, 0), 0.65, 0.00001)
	assert_almost_eq(RobotHitAnswer.recoil(4, -1, 0), -0.35, 0.00001)
	assert_almost_eq(RobotHitAnswer.recoil(7, -1, 0), -0.175, 0.00001)


func test_effective_contact_obeys_the_actual_hold_and_releases_in_eight_ticks() -> void:
	for age: int in range(13):
		assert_eq(RobotHitAnswer.recoil(age, 1, 12), 1.0)
	assert_eq(RobotHitAnswer.recoil(16, 1, 12), 0.5)
	assert_eq(RobotHitAnswer.recoil(20, 1, 12), 0.0)
	assert_eq(RobotHitAnswer.recoil(5, 1, 1), 0.5)
	for read: int in [0, 1]:
		assert_eq(RobotHitAnswer.recoil(2, read, 0), 1.0)
		assert_almost_eq(RobotHitAnswer.recoil(8, read, 0), 0.432006, 0.00001)
		assert_eq(RobotHitAnswer.recoil(13, read, 0), 0.0)


func test_wound_captures_its_receiver_type_tick_and_world_direction() -> void:
	_arena.tick = 19
	_arena.hit_dir = Vector2.LEFT * 2.0
	_arena.wounded.emit(_robot, &"pistol")
	var blow: RobotHitAnswer.Blow = _answer._blows[_robot]
	assert_eq(_answer.process_priority, _host.process_priority + 1)
	assert_eq(blow.tick, 19)
	assert_eq(blow.read, -1)
	assert_eq(blow.direction, Vector2.LEFT)
	_arena.hit_dir = Vector2.ZERO
	_arena.rivet.pos = Vector2.ZERO
	_arena.tick = 24
	_arena.wounded.emit(_robot, &"rocket_launcher")
	blow = _answer._blows[_robot]
	assert_eq(blow.tick, 24)
	assert_eq(blow.direction, Vector2.RIGHT)
	assert_eq(blow.read, TypeStagger.read(_robot, &"rocket_launcher"))
	_arena.wounded.emit(_arena.rivet, &"pistol")
	assert_eq(_answer._blows.size(), 1)
	_arena.tick = 43
	_answer._process(0.0)
	assert_true(_answer._blows.has(_robot))
	assert_eq(_answer.missing, 0, "a fighter without a card receives no draw request")
	_arena.tick = 44
	_answer._process(0.0)
	assert_true(_answer._blows.is_empty())


func test_overload_records_each_new_lock_once_and_death_releases_the_card() -> void:
	var rig: CutRig = autofree(CutRig.new())
	_robot.set_meta(MeleeShutdown.PRIMED, 110)
	_arena.tick = 30
	_answer.overload(_robot, rig)
	_arena.tick = 31
	_answer.overload(_robot, rig)
	assert_eq(_answer._blows[_robot].tick, 30)
	_robot.set_meta(MeleeShutdown.PRIMED, 120)
	_answer.overload(_robot, rig)
	assert_eq(_answer._blows[_robot].tick, 31)
	_robot.hp = 0.0
	_answer._process(0.0)
	_arena.wounded.emit(_robot, &"pistol")
	assert_true(_answer._blows.is_empty())


func test_prologue_hit_sheet_follows_the_wound_clock_and_respects_a_knockdown() -> void:
	for kind: StringName in [&"sergeant_mulroney", &"appliance_warden"]:
		assert_true(HumanCardImpact.accepts(kind))
		assert_true(HumanCardFlinch.admits(kind, &"plasma_rifle"))
		assert_false(HumanCardFlinch.admits(kind, &"hand_cannon"))
		assert_false(HumanCardFlinch.admits(kind, &"flamethrower"))
		var pose: HumanCardFlinch = HumanCardFlinch.new()
		pose.start(kind, 18, Vector2.RIGHT, true)
		var path: String = CastCards.shipped().lookup(kind, "p70").hit
		assert_eq(pose.frame(40, path), path)
		assert_eq(pose.frame(47, path), "")
	LaunchArgs.parse(["--hit-answer=off"])
	assert_false(RobotHitAnswer.enabled())
	assert_false(HumanCardFlinch.admits(&"appliance_warden", &"pistol"))
	assert_false(HumanCardImpact.accepts(&"sergeant_mulroney"))


func test_card_uses_the_physical_hold_across_a_followup_and_releases_at_its_end() -> void:
	var rig: CutRig = autofree(CutRig.new())
	var card: FoeTurretCardView = autofree(FoeTurretCardView.new())
	card.texture = GradientTexture2D.new()
	rig.set_meta(FoeTurretCardView.CARD, card)
	_host._by_id[_robot.id] = rig
	_arena.areas = FightAreas.new()
	_arena.tick = 20
	_arena.hit_dir = Vector2.RIGHT
	_arena.wounded.emit(_robot, &"plasma_rifle")
	_robot.set_meta(TypeStagger.NEXT, 90)
	PlayerShock.stun_on(_arena.areas, _robot, 12, 32)
	_answer._process(0.0)
	assert_eq(card.material, _answer._metal)
	_arena.tick = 31
	_arena.wounded.emit(_robot, &"pistol")
	_answer._process(0.0)
	var has_kick: bool = card.get_instance_shader_parameter(&"kick") != null
	assert_true(has_kick)
	if not has_kick:
		return
	var kick: Vector2 = card.get_instance_shader_parameter(&"kick")
	assert_almost_eq(kick, Vector2(0.19, 0.1045), Vector2.ONE * 0.00001)
	_arena.tick = 34
	card.sync_tint(false)
	_answer._process(0.0)
	assert_eq(card.material, _answer._metal, "the release still has six ticks")
	_arena.tick = 40
	card.sync_tint(false)
	_answer._process(0.0)
	assert_null(card.material)


func test_mark_follows_the_atlas_and_mirrors_the_kick_around_the_mount() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = GradientTexture2D.new()
	card.hframes = 5
	card.vframes = 4
	var b: RobotHitAnswer.Blow = RobotHitAnswer.Blow.new()
	b.direction = Vector2.RIGHT
	b.read = -1
	_answer._dress(card, _robot, b, 0)
	for param: StringName in [&"grid", &"mount", &"stamp", &"kick"]:
		var present: bool = card.get_instance_shader_parameter(param) != null
		assert_true(present, "the live shader received %s" % param)
		if not present:
			return
	var grid: Vector2 = card.get_instance_shader_parameter(&"grid")
	assert_eq(grid, Vector2(5, 4))
	var mount: float = card.get_instance_shader_parameter(&"mount")
	assert_almost_eq(mount, 0.72, 0.00001)
	var stamp: float = card.get_instance_shader_parameter(&"stamp")
	assert_eq(stamp, 1.0)
	var kick: Vector2 = card.get_instance_shader_parameter(&"kick")
	assert_almost_eq(kick, Vector2(0.13, 0.0715), Vector2.ONE * 0.00001)
	_robot.archetype = &"war_machine"
	card.flip_h = true
	_answer._dress(card, _robot, b, 4)
	kick = card.get_instance_shader_parameter(&"kick")
	assert_almost_eq(kick, Vector2(0.0455, -0.025025), Vector2.ONE * 0.00001)
	mount = card.get_instance_shader_parameter(&"mount")
	assert_almost_eq(mount, 0.90, 0.00001)
	_answer._dress(card, _robot, b, 8)
	stamp = card.get_instance_shader_parameter(&"stamp")
	assert_eq(stamp, 0.0)


func test_shipping_default_and_explicit_on_off() -> void:
	LaunchArgs.parse([])
	assert_true(RobotHitAnswer.enabled())
	LaunchArgs.parse(["--hit-answer=off"])
	assert_false(RobotHitAnswer.enabled())
	LaunchArgs.parse(["--hit-answer=on"])
	assert_true(RobotHitAnswer.enabled())
