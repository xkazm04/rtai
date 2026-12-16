extends GutTest
## One long crossing can change while it is under way. The gunner finishes its own
## tell and takes the ordinary recovery step just as a shield passes in front.

var _cli: PackedStringArray
var _rng: RandomNumberGenerator
var _arena: GauntletCombat
var _squad: ArenaSquad
var _carrier: Fighter
var _partner: Fighter


class Walk:
	var gap: float = INF
	var speed: float = 0.0
	var events: Array[int] = []
	var cooldown: int


func before_each() -> void:
	_cli = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _street(mode: String, sign_y: float, boss: bool = false) -> void:
	LaunchArgs.parse(
		["--squad-tactics=on", "--squad-n40=on", "--squad-n41=on", "--mind-n42=" + mode]
	)
	_rng = RngRegistry.new(11).stream(&"combat")
	_arena = GauntletCombat.new(CombatTuning.shipped(), Events, _rng)
	var bounds: Rect2 = Rect2(-20, -5.55, 40, 11.1)
	_arena.guard_map = GuardRouteMap.new(bounds, [], null, 0.45)
	_squad = ArenaSquad.new(_arena.guard_map)
	_arena.squad_ai = _squad
	_squad.pit.bounds = bounds
	_arena.run = GauntletRun.new()
	_arena.rivet.pos = Vector2.ZERO
	var roster: Array[StringName] = [&"robot_gunner", &"shield_robot"]
	if boss:
		roster.append(GauntletComposer.BOSS)
	_arena.note_roster(&"gauntlet", roster)
	_arena.wave_live = true
	_partner = _squad.spawn_member(_arena, Vector2.ZERO, &"robot_gunner")
	_partner.pos = Vector2(9.5, 0)
	_partner.facing = Vector2.LEFT
	_carrier = _squad.spawn_member(_arena, Vector2.ZERO, &"shield_robot")
	_carrier.pos = Vector2(12, sign_y * 0.1)
	_carrier.facing = Vector2.LEFT


func _walk(ticks: int) -> Walk:
	var result: Walk = Walk.new()
	for t: int in ticks:
		_arena.tick += 1
		@warning_ignore("return_value_discarded")
		_squad.assign(_arena)
		if _squad.step(_partner, _arena, _rng) != null:
			result.events.append(_arena.tick)
		@warning_ignore("return_value_discarded")
		_squad.step(_carrier, _arena, _rng)
		result.gap = minf(result.gap, _partner.pos.distance_to(_carrier.pos))
		result.speed = maxf(result.speed, _squad.minds[_partner.id].agent.vel.length())
	result.cooldown = _partner.cooldown
	return result


func test_both_sides_leave_room_for_the_same_complete_step() -> void:
	_street("off", 1.0)
	var base: Walk = _walk(210)
	assert_lt(base.gap, 0.2)
	assert_gt(base.events.size(), 0)
	for side: float in [-1.0, 1.0]:
		_street("on", side)
		var walk: Walk = _walk(210)
		assert_gt(walk.gap, 0.9)
		assert_almost_eq(walk.speed, base.speed, 0.001)
		assert_eq(walk.cooldown, base.cooldown)
		assert_eq(walk.events, base.events)


func test_boss_wave_keeps_the_old_direction_and_timing() -> void:
	_street("off", 1.0)
	var base: Walk = _walk(210)
	var last: Vector2 = _partner.pos
	_street("on", 1.0, true)
	var boss: Walk = _walk(210)
	assert_eq(_partner.pos, last)
	assert_eq(boss.gap, base.gap)
	assert_eq(boss.events, base.events)
	assert_eq(boss.cooldown, base.cooldown)


func test_a_change_needs_a_visible_partner_and_space_for_the_full_step() -> void:
	_street("on", 1.0)
	var first: Walk = _walk(1)
	assert_gt(first.gap, 2.0)
	var e: EnemyAgent = _squad.minds[_partner.id].agent
	var open: GuardRouteMap = _arena.guard_map
	var boxes: Array[Rect2] = [Rect2(e.pos + Vector2(-0.2, -2.0), Vector2(0.4, 0.3))]
	var blocked: GuardRouteMap = GuardRouteMap.new(_squad.pit.bounds, boxes, null, 0.45)
	_carrier.pos = e.pos + Vector2(-0.4, 1)
	assert_eq(SquadShoulder.step_side(e, _squad, open, Vector2.DOWN), Vector2.UP)
	assert_eq(SquadShoulder.step_side(e, _squad, blocked, Vector2.DOWN), Vector2.DOWN)
	_carrier.pos = e.pos + Vector2(0.4, 1)
	assert_eq(SquadShoulder.step_side(e, _squad, open, Vector2.DOWN), Vector2.DOWN)
	_carrier.pos = e.pos + Vector2(-0.4, 1)
	e.sees = false
	assert_eq(SquadShoulder.step_side(e, _squad, open, Vector2.DOWN), Vector2.DOWN)
	e.sees = true
	_carrier.exposed = false
	assert_eq(SquadShoulder.step_side(e, _squad, open, Vector2.DOWN), Vector2.DOWN)
	_carrier.exposed = true
	_carrier.hp = 0.0
	assert_eq(SquadShoulder.step_side(e, _squad, open, Vector2.DOWN), Vector2.DOWN)


func test_the_opposite_step_must_not_pass_through_another_partner() -> void:
	_street("on", 1.0)
	var blocker: Fighter = _squad.spawn_member(_arena, Vector2.ZERO, &"robot_thug")
	blocker.pos = _partner.pos + Vector2.UP
	var first: Walk = _walk(1)
	assert_gt(first.gap, 2.0)
	var e: EnemyAgent = _squad.minds[_partner.id].agent
	_carrier.pos = e.pos + Vector2(-0.4, 1)
	var dir: Vector2 = SquadShoulder.step_side(e, _squad, _arena.guard_map, Vector2.DOWN)
	assert_eq(dir, Vector2.DOWN)
