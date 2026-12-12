extends GutTest
## n39 impact: with --impact the struck robot's plate snaps further off the blow
## (RobotHitAnswer.IMPACT_SNAP); off, the n36 kick is unchanged.

var _answer: RobotHitAnswer
var _host: ArenaRobotRigs
var _robot: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--hit-answer=on"])
	_host = autofree(ArenaRobotRigs.new())
	_host.add_child(_host.deaths)
	_host.arena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat")
	)
	_answer = RobotHitAnswer.new()
	_answer.bind(_host)
	_host.add_child(_answer)
	_robot = Fighter.make(Fighter.Kind.GUARD, 8, Vector2.RIGHT * 3.0, 10.0)
	_robot.machine = true
	_robot.archetype = &"robot_thug"


func after_each() -> void:
	ImpactFlag.mode = &""
	LaunchArgs.parse()


func _kick() -> Vector2:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = GradientTexture2D.new()
	var b: RobotHitAnswer.Blow = RobotHitAnswer.Blow.new()
	b.direction = Vector2.RIGHT
	_answer._dress(card, _robot, b, 0)
	var kick: Vector2 = card.get_instance_shader_parameter(&"kick")
	return kick


func test_off_the_plate_kicks_as_before() -> void:
	ImpactFlag.mode = &"off"
	assert_almost_eq(_kick().x, 0.13, 0.00001)


func test_on_the_plate_snaps_further_off_the_blow() -> void:
	ImpactFlag.mode = &"on"
	assert_gt(RobotHitAnswer.IMPACT_SNAP, 1.3)
	assert_almost_eq(_kick().x, 0.13 * RobotHitAnswer.IMPACT_SNAP, 0.00001)
