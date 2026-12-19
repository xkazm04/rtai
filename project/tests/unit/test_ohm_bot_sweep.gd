extends GutTest

const RADIUS: float = 5.0

var _forced: int


func before_each() -> void:
	_forced = SoulsN39.forced


func after_each() -> void:
	SoulsN39.forced = _forced


func test_pruned_search_matches_sampled_cursors_in_a_mixed_group() -> void:
	var foes: Array[BotView.Hostile] = []
	for i: int in 8:
		var h: BotView.Hostile = BotView.Hostile.new()
		h.robot = i % 2 == 1
		h.archetype = &"shield_robot" if h.robot else &"patrol_cop"
		h.pos = Vector2.from_angle(0.82 * i) * (4.0 + i)
		foes.append(h)
	for enabled: int in [0, 1]:
		SoulsN39.forced = enabled
		for kind: StringName in [&"shield_robot", &"sentry_turret", NewFoes.POUNCER]:
			foes[3].archetype = kind
			for required: bool in [true, false]:
				_compare_grid(foes, required, enabled == 1)


func _compare_grid(foes: Array[BotView.Hostile], required: bool, circuit: bool) -> void:
	var actual: OhmBotSweep = OhmBotSweep.new(foes, RADIUS, required)
	var high: int = 0
	var maximum: int = 0
	for foe: BotView.Hostile in foes:
		maximum += 11 if foe.robot else 1
	for i: int in 32:
		var face: Vector2 = Vector2.from_angle(i * TAU / 32.0)
		for step: int in range(1, 9):
			var spot: Vector2 = face * minf(step * 1.2, 9.0)
			var full: int = _score(foes, spot, required, circuit)
			assert_eq(actual.score_at(Vector2.ZERO, spot, maximum, 0), full)
			var pruned: int = actual.score_at(Vector2.ZERO, spot, maximum, high)
			assert_eq(maxi(pruned, high), maxi(full, high))
			high = maxi(full, high)


func _score(foes: Array[BotView.Hostile], spot: Vector2, required: bool, circuit: bool) -> int:
	var bodies: int = 0
	var machines: int = 0
	var special: bool = false
	for h: BotView.Hostile in foes:
		if spot.distance_to(h.pos) > RADIUS:
			var p: Vector2 = Geometry2D.get_closest_point_to_segment(h.pos, -spot, spot)
			if not circuit or p.distance_to(h.pos) > SoulsN39.shipped().circuit_half_m:
				continue
		bodies += 1
		machines += int(h.robot)
		if h.archetype == &"sentry_turret" or (circuit and NewFoes.is_kind(h.archetype)):
			special = true
	if required and not special and machines < 2:
		return 0
	return bodies + machines * 10
