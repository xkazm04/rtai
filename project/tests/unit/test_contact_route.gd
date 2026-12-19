extends GutTest
## The motion course is a measuring instrument. Its positions must still obey the actual
## motor, and its commanded wall push has to reproduce the stationary-body failure.

const KINDS: Array[StringName] = [
	&"patrol_cop",
	&"contractor",
	&"robot_thug",
	&"robot_gunner",
	&"riot_cop",
	&"swat",
	&"rocket_trooper",
	&"shield_robot",
	&"pouncer",
	&"winch",
	&"lobber",
	&"snapper"
]


func test_obstacle_track_keeps_speed_turn_and_position_outside_solid_boxes() -> void:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	for kind: StringName in KINDS:
		var body: Fighter = Fighter.new()
		var mind: SquadMind = SquadMind.new(body, pit.roster.archetype(kind))
		var path: ContactRoute = ContactRoute.new()
		var lost: int = -1
		var longest: int = 0
		var stopped: int = 0
		for tick: int in ContactRoute.END:
			var before: Vector2 = body.pos
			var facing: Vector2 = body.facing
			path.at(tick)
			path.drive(mind, body, Vector2.ZERO, pit)
			if not _valid(pit, mind.agent, facing):
				lost = tick
				break
			if path.shot == "door" and body.pos == before and mind.agent.vel.x > 1.0:
				stopped += 1
				longest = maxi(longest, stopped)
			else:
				stopped = 0
		assert_eq(lost, -1, "%s first invalid tick" % kind)
		assert_gte(longest, 30, "%s pushing into the closed door" % kind)


func test_sentry_scans_without_translating() -> void:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	var body: Fighter = Fighter.new()
	var mind: SquadMind = SquadMind.new(body, pit.roster.archetype(&"sentry_turret"))
	var path: ContactRoute = ContactRoute.new()
	var displacements: int = 0
	var reversed: bool = false
	for tick: int in ContactRoute.END:
		path.at(tick)
		path.drive(mind, body, Vector2.ZERO, pit)
		if body.pos != Vector2.ZERO or not mind.agent.vel.is_zero_approx():
			displacements += 1
		reversed = reversed or body.facing.x < -0.9
	assert_eq(displacements, 0)
	assert_true(reversed)


func _valid(pit: EnemyPit, actor: EnemyAgent, previous: Vector2) -> bool:
	for box: Rect2 in pit.cover:
		if box.grow(actor.radius() - 0.0001).has_point(actor.pos):
			return false
	var turn: float = absf(previous.angle_to(actor.facing))
	return (
		turn <= actor.arch.turn_rad_per_tick + 0.0001
		and actor.vel.length() <= ContactRoute.SPEED + 0.0001
	)
