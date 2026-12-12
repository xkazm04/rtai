extends GutTest

var _actions: PlayerActions = PlayerActions.shipped()
var _me: Fighter = Fighter.make(Fighter.Kind.RIVET, 1, Vector2.ZERO, 100.0)
var _boss: Fighter = Fighter.make(Fighter.Kind.BOSS, 2, Vector2.RIGHT, 100.0)


func test_press_keeps_attacking_and_moving_without_a_defensive_input() -> void:
	assert_eq(BossBotStyle.named("press").id, BossBotStyle.PRESS)
	for gap: float in [0.0, _me.radius_m + BossBotDuel.SKIN_M, BossBotDuel.SWING_M, 5.0]:
		_boss.pos.x = gap + _boss.radius_m
		for t: int in 12:
			var cmd: TickInput = BossBotPress.sample(_me, _boss, _actions, t)
			assert_ne(Vector2i(cmd.move_x, cmd.move_y), Vector2i.ZERO)
			assert_false(cmd.is_pressed(_actions.bit(&"guard")))
			assert_false(cmd.is_pressed(_actions.bit(&"roll")))
			assert_eq(cmd.is_pressed(_actions.bit(&"fire")), gap > BossBotDuel.SWING_M)
			var cut: bool = gap <= BossBotDuel.SWING_M and t % 4 == 0
			assert_eq(cmd.is_pressed(_actions.bit(&"melee")), cut)
			if gap > BossBotDuel.SWING_M:
				assert_gt(cmd.move_x, 0)


func test_a_pinned_bot_tries_the_other_side_and_keeps_its_attack() -> void:
	var walk: BossBotDetour = BossBotDetour.new()
	var attack: int = 1 << _actions.bit(&"fire")
	for t: int in 30:
		var cmd: TickInput = TickInput.new(attack, 0, -127)
		walk.round_cover(cmd, Vector2.ZERO, Vector2.RIGHT)
		assert_eq(cmd.move_y, -127 if t < 29 else 123)
		assert_eq(cmd.move_x, 0 if t < 29 else 31)
		assert_eq(cmd.buttons, attack)
	walk.clear()
	for t: int in 80:
		var cmd: TickInput = TickInput.new(attack, 0, 127)
		walk.round_cover(cmd, Vector2.DOWN * t * 0.02, Vector2.RIGHT)
		assert_eq(cmd.move_y, 127)
		assert_eq(cmd.move_x, 0)
