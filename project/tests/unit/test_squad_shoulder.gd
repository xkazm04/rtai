extends GutTest
## Distinct support places only during ordinary street fights. These fixtures
## exercise the actual carrier movement and the ally's corresponding preference.

const W := SquadDecision.Why

var _cli: PackedStringArray
var _rng: RandomNumberGenerator
var _arena: GauntletCombat
var _squad: ArenaSquad
var _bot: Fighter
var _mind: SquadMind
var _ally: Fighter


func before_each() -> void:
	_cli = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _street(mode: String = "on", boxes: Array[Rect2] = [], boss: bool = false) -> void:
	LaunchArgs.parse(
		["--squad-tactics=on", "--squad-n40=on", "--squad-n41=on", "--mind-n42=" + mode]
	)
	_rng = RngRegistry.new(16).stream(&"combat")
	_arena = GauntletCombat.new(CombatTuning.shipped(), Events, _rng)
	var bounds: Rect2 = Rect2(-20, -5.55, 40, 11.1)
	_arena.guard_map = GuardRouteMap.new(bounds, boxes, null, 0.45)
	_squad = ArenaSquad.new(_arena.guard_map)
	_arena.squad_ai = _squad
	_squad.pit.bounds = bounds
	_arena.rivet.pos = Vector2(12, 0)
	_arena.run = GauntletRun.new()
	var roster: Array[StringName] = [&"shield_robot", &"robot_gunner"]
	if boss:
		roster.append(GauntletComposer.BOSS)
	_arena.note_roster(&"gauntlet", roster)
	_arena.wave_live = true
	_bot = _member(&"shield_robot", Vector2.ZERO)
	_mind = _squad.mind_for(_bot)
	_ally = _member(&"robot_gunner", Vector2(1.5, 0))


func _member(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = _squad.spawn_member(_arena, at, id)
	h.pos = at
	h.facing = Vector2.RIGHT
	return h


func _tick() -> void:
	_arena.tick += 1
	@warning_ignore_start("return_value_discarded")
	_squad.assign(_arena)
	_squad.step(_bot, _arena, _rng)
	@warning_ignore_restore("return_value_discarded")


func test_the_carrier_steps_around_a_partner_then_holds_the_same_side() -> void:
	_street()
	_tick()
	var shoulder: SquadShoulder = _mind.shield.shoulder
	assert_not_null(shoulder)
	assert_eq(shoulder.partner, _ally.id)
	assert_eq(_mind.decision.why, W.MAKE_ROOM)
	var side: float = shoulder.side
	var gap: float = _ally.pos.distance_to(_bot.pos)
	var peak: float = 0.0
	for i: int in 140:
		_tick()
		gap = minf(gap, _ally.pos.distance_to(_bot.pos))
		peak = maxf(peak, _mind.agent.vel.length())
		assert_eq(shoulder.side, side)
	assert_gt(_bot.pos.x, _ally.pos.x + 0.9)
	assert_gt(gap, 0.85)
	assert_lte(peak, _mind.agent.arch.speed_mps + 0.001)
	assert_eq(_mind.decision.why, W.SCREEN)


func test_the_same_alignment_in_stock_crosses_the_partners_position() -> void:
	_street("off")
	var gap: float = INF
	for i: int in 140:
		_tick()
		gap = minf(gap, _ally.pos.distance_to(_bot.pos))
	assert_lt(gap, 0.15)
	assert_null(_mind.shield.shoulder)


func test_a_boss_wave_uses_the_same_stock_path() -> void:
	_street("on", [], true)
	_tick()
	assert_null(_mind.decision)
	assert_null(_mind.shield.shoulder)
	assert_almost_eq(_bot.pos.y, 0.0, 0.001)


func test_a_partner_behind_a_wall_does_not_change_the_walk() -> void:
	_street("on", [Rect2(0, 1, 4, 0.5)])
	_ally.pos = Vector2(1.5, 3.0)
	_tick()
	assert_eq(_mind.shield.shoulder.partner, -1)


func test_a_lost_partner_releases_the_side_and_the_trace_explains_it() -> void:
	_street()
	_tick()
	_ally.hp = 0.0
	_tick()
	assert_eq(_mind.shield.shoulder.partner, -1)
	assert_eq(_mind.decision.why, W.PARTNER_LOST)


func test_follower_slots_are_exclusive_and_the_third_member_keeps_walking() -> void:
	_street()
	_ally.hp = 0.0
	var a: Fighter = _member(&"swat", Vector2(-2, 0))
	var b: Fighter = _member(&"contractor", Vector2(-2, 1))
	var c: Fighter = _member(&"contractor", Vector2(-2, -1))
	_tick()
	for h: Fighter in [a, b, c]:
		var mind: SquadMind = _squad.minds[h.id]
		mind.agent.strafe_sign = 1.0
		@warning_ignore("return_value_discarded")
		_squad.shield_cover.velocity(mind, _squad, _arena.guard_map, 0.0)
	var left: Vector2 = _squad.minds[a.id].mobile_goal
	var right: Vector2 = _squad.minds[b.id].mobile_goal
	assert_true(left.is_finite())
	assert_true(right.is_finite())
	assert_gt(left.distance_to(right), 0.9)
	assert_false(_squad.minds[c.id].mobile_goal.is_finite())


func test_an_approaching_neighbour_cannot_flip_the_side_each_tick() -> void:
	_street()
	_tick()
	var picked: int = _mind.shield.shoulder.partner
	var side: float = _mind.shield.shoulder.side
	var arrival: Fighter = _member(&"robot_gunner", Vector2(0, 0.6))
	for i: int in 18:
		arrival.pos.y *= -1.0
		_tick()
		assert_eq(_mind.shield.shoulder.partner, picked)
		assert_eq(_mind.shield.shoulder.side, side)
	_squad.minds[picked].stun_until = _arena.tick + 60
	_tick()
	assert_eq(_mind.shield.shoulder.partner, arrival.id)


func test_near_the_kerb_only_an_in_bounds_side_is_eligible() -> void:
	_street()
	_bot.pos.y = -5.2
	_ally.pos.y = -5.2
	_arena.rivet.pos.y = -5.2
	_tick()
	var next: Vector2 = _mind.shield.shoulder.goal
	assert_true(_squad.pit.bounds.has_point(next))
	assert_gt(next.y, _bot.pos.y)


func test_a_locked_tell_ignores_the_partners_next_move() -> void:
	_street()
	_tick()
	var target: Vector2 = _mind.shield.shoulder.goal
	var at: Vector2 = _bot.pos
	_bot.swing_left = 10
	_ally.pos = Vector2(-1, 1)
	for i: int in 10:
		_tick()
		assert_eq(_bot.pos, at)
		assert_eq(_mind.shield.shoulder.goal, target)
	assert_eq(_mind.shield.lunge_left, FoeShield.LUNGE_TICKS)


func test_a_moving_partner_does_not_cross_through_the_carrier() -> void:
	_street()
	_ally.hp = 0.0
	var partner: Fighter = _member(&"contractor", Vector2(1.25, 0))
	var gap: float = INF
	for i: int in 140:
		_tick()
		@warning_ignore("return_value_discarded")
		_squad.step(partner, _arena, _rng)
		gap = minf(gap, _bot.pos.distance_to(partner.pos))
	assert_gt(_bot.pos.x, partner.pos.x + 0.9)
	assert_gt(gap, 0.9)
