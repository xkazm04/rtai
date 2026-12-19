extends GutTest
## A contractor in a narrow block with both usual destinations cut off and a
## partner ahead. The partner should get time to cross before the next decision.

const START: Vector2 = Vector2(154.69, -2.98)
const PLAYER: Vector2 = Vector2(146.91, 2.25)
const PARTNER: Vector2 = Vector2(149.73, 0.23)
const WAIT: int = 18

var _pit: EnemyPit
var _map: GuardRouteMap
var _actor: Fighter
var _mind: SquadMind
var _mate: EnemyAgent


func before_each() -> void:
	LaunchArgs.parse(["--mind-n42=on"])
	var rng: RandomNumberGenerator = RngRegistry.new(27).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	var boxes: Array[Rect2] = [
		Rect2(139, -5.5, 12, 2),
		Rect2(139, 3.5, 12, 2),
		Rect2(152.5, 1.85, 3, 1.7),
		Rect2(156.7, -5.85, 4.6, 1.9)
	]
	var bounds: Rect2 = Rect2(110, -5.55, 51.55, 11.1)
	_map = GuardRouteMap.new(bounds, boxes, null, 0.45)
	var squad: ArenaSquad = ArenaSquad.new(_map)
	arena.squad_ai = squad
	_pit = squad.pit
	_pit.tactics = SquadTactics.new()
	_pit.rivet_pos = PLAYER
	_pit.bounds = bounds
	_actor = squad.spawn_member(arena, START, &"contractor")
	_actor.pos = START
	_mind = squad.mind_for(_actor)
	_mind.decision = SquadDecision.new()
	_mind.agent.sees = true
	_mind.agent.token = true
	_actor.cooldown = 0
	_mate = squad.mind_for(squad.spawn_member(arena, PARTNER, &"riot_cop")).agent
	_mate.pos = PARTNER
	_pit.agents.assign([_mind.agent, _mate])


func after_each() -> void:
	LaunchArgs.parse()


func _step(count: int) -> Vector2:
	var speed: Vector2
	for tick: int in count:
		_pit.tick += 1
		speed = _mind.sig.velocity(_mind, _pit, _map)
	return speed


func test_wait_then_take_a_smaller_step_within_the_block() -> void:
	assert_eq(SquadLanes.blocker(_mind.agent, _pit), _mate)
	assert_eq(FoeSigShift._next_spot(_mind.agent, _pit, _map), START)
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	var speed: Vector2 = _step(1)
	assert_almost_eq(speed.length(), _mind.agent.arch.sig.shift_mps, 0.001)
	assert_eq(_mind.decision.why, SquadDecision.Why.BLOCKED)
	var goal: Vector2 = _mind.agent.goal
	assert_true(_map.clear_line(START, goal))
	assert_true(_map.clear_line(goal, PLAYER))
	assert_true(_pit.bounds.has_point(goal))
	_mind.agent.pos = goal
	assert_null(SquadLanes.blocker(_mind.agent, _pit))


func test_no_early_step_after_an_interruption_or_during_recovery() -> void:
	_actor.cooldown = 10
	assert_eq(_step(WAIT), Vector2.ZERO)
	_actor.cooldown = 0
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	_pit.tick += 10
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	_mind.agent.token = false
	assert_eq(_step(WAIT), Vector2.ZERO)
	_mind.agent.token = true
	assert_eq(_step(WAIT - 1), Vector2.ZERO)


func test_no_new_destination_on_an_unmarked_wave_or_a_deliberate_hold() -> void:
	_pit.tactics.allies.reeling = true
	assert_eq(_step(WAIT), Vector2.ZERO)
	_pit.tactics.allies.reeling = false
	_mind.decision = null
	assert_eq(_step(WAIT), Vector2.ZERO)


func test_no_move_when_a_partner_has_already_crossed() -> void:
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	_mate.pos.y += 1.0
	assert_eq(_step(1), Vector2.ZERO)
	assert_eq(_mind.agent.goal, START)


func test_a_claim_can_delay_the_short_step_until_the_next_check() -> void:
	var goal: Vector2 = START + START.direction_to(PLAYER).orthogonal() * FoeSigShift.SHORT_M
	var holder: EnemyAgent = EnemyAgent.make(23, _mate.arch, goal)
	holder.state = EnemyAgent.State.COVER
	_pit.agents.append(holder)
	_pit.bounds.position.y = -4.0
	assert_eq(_step(WAIT), Vector2.ZERO)
	assert_eq(_mind.decision.why, SquadDecision.Why.TAKEN)
	holder.state = EnemyAgent.State.DEAD
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	assert_gt(_step(1).length(), 0.0)
	assert_eq(_mind.agent.goal, goal)


func test_no_short_step_through_a_wall_even_with_a_visible_partner() -> void:
	_pit.bounds = Rect2(110, -4.0, 51.55, 9.55)
	var wall: Array[Rect2] = [Rect2(155.1, -2.0, 0.5, 0.5), Rect2(152.5, 1.85, 3, 1.7)]
	_map = GuardRouteMap.new(_pit.bounds, wall, null, 0.45)
	assert_true(_map.clear_line(START, PARTNER))
	assert_eq(FoeSigShift._next_spot(_mind.agent, _pit, _map), START)
	assert_eq(_step(WAIT), Vector2.ZERO)
	assert_eq(_mind.agent.goal, START)


func test_a_contractor_already_on_the_move_continues() -> void:
	_mind.agent.vel = Vector2(0, -0.5)
	assert_eq(_step(WAIT), Vector2.ZERO)
	_mind.agent.vel = Vector2.ZERO
	assert_eq(_step(WAIT - 1), Vector2.ZERO)
	assert_gt(_step(1).length(), 0.0)


func test_do_not_crowd_a_moving_partner_or_their_destination() -> void:
	var goal: Vector2 = START + START.direction_to(PLAYER).orthogonal() * FoeSigShift.SHORT_M
	var partner: EnemyAgent = EnemyAgent.make(24, _mate.arch, goal)
	partner.state = EnemyAgent.State.ENGAGE
	_pit.agents.append(partner)
	_pit.bounds.position.y = -4.0
	assert_eq(_step(WAIT), Vector2.ZERO)
	partner.pos.x += 2.0
	partner.state = EnemyAgent.State.FLANK
	assert_eq(_step(WAIT), Vector2.ZERO)
	partner.goal.x += 2.0
	assert_gt(_step(WAIT).length(), 0.0)
