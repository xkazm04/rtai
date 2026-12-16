extends GutTest
## No destination over a full search leg. A step away from the kerb must still
## be clear, and only the ordinary wave can try it.

const START: Vector2 = Vector2(26.0, -3.0)
const BOUNDS: Rect2 = Rect2(-32.0, -5.55, 64.0, 11.1)

var _args: PackedStringArray
var _arena: GauntletCombat
var _map: GuardRouteMap
var _squad: ArenaSquad
var _h: Fighter
var _mind: SquadMind


func before_each() -> void:
	_args = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_args)


func _street(mode: String = "on", boss: bool = false, blocked: bool = false) -> void:
	LaunchArgs.parse(["--squad-tactics=on", "--mind-n42=" + mode])
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(&"combat")
	_arena = GauntletCombat.new(CombatTuning.shipped(), Events, rng)
	var walls: Array[Rect2] = [Rect2(22.0, -6.0, 1.0, 12.0)]
	if blocked:
		walls.append(Rect2(24.0, -1.5, 4.0, 0.5))
	_map = GuardRouteMap.new(BOUNDS, walls, null, 0.45)
	_arena.guard_map = _map
	_squad = ArenaSquad.new(_map)
	_squad.pit.bounds = BOUNDS
	_squad.pit.cover = walls
	_squad.pit.rivet_pos = Vector2(-4.0, 0.0)
	_arena.squad_ai = _squad
	_arena.run = GauntletRun.new()
	var roster: Array[StringName] = [&"rocket_trooper"]
	if boss:
		roster.append(GauntletComposer.BOSS)
	_arena.note_roster(&"gauntlet", roster)
	_arena.wave_live = true
	_h = _squad.spawn_member(_arena, START, &"rocket_trooper")
	_h.pos = START
	_mind = _squad.mind_for(_h)
	_mind.agent.pos = START
	_mind.agent.sees = false


func _walk(ticks: int) -> void:
	for i: int in ticks:
		_arena.tick += 1
		_squad.pit.tick = _arena.tick
		@warning_ignore("return_value_discarded")
		_mind.rocket.step(_mind, _h, _arena, _squad, _map)


func test_walk_inward_only_after_a_full_empty_search() -> void:
	_street()
	_walk(SquadSight.LEG_TICKS)
	assert_eq(_h.pos, START)
	_walk(10)
	assert_gt(_h.pos.y, START.y + 0.15)
	assert_eq(_h.pos.x, START.x)
	assert_lte(_mind.agent.vel.length(), _mind.agent.arch.speed_mps)
	assert_false(_mind.rocket._site.is_finite())


func test_interrupted_search_starts_its_clock_again() -> void:
	_street()
	_walk(SquadSight.LEG_TICKS)
	_arena.tick += 1
	_walk(10)
	assert_eq(_h.pos, START)


func test_never_walk_into_a_second_obstacle() -> void:
	_street("on", false, true)
	_walk(SquadSight.LEG_TICKS + 10)
	assert_eq(_h.pos, START)


func test_stock_does_not_step() -> void:
	_street("off")
	_walk(SquadSight.LEG_TICKS + 10)
	assert_eq(_h.pos, START)


func test_boss_add_does_not_step() -> void:
	_street("on", true)
	_walk(SquadSight.LEG_TICKS + 10)
	assert_eq(_h.pos, START)


func _stopped() -> SquadMind:
	var h: Fighter = Fighter.new()
	h.id = 34
	h.pos = Vector2(114.75, 4.67)
	var m: SquadMind = SquadMind.new(h, _squad.pit.roster.archetype(&"riot_cop"))
	m.strafing = true
	m.agent.sees = true
	m.agent.vel = Vector2.LEFT * m.agent.arch.speed_mps
	m.sidestep = SquadDetour.new()
	_squad.pit.tick = 0
	_squad.pit.bounds = Rect2(85.0, -5.55, 42.0, 11.1)
	var walls: Array[Rect2] = [Rect2(109.7, 3.95, 4.6, 1.9), Rect2(115.85, 3.1, 2.3, 2.0)]
	_map = GuardRouteMap.new(_squad.pit.bounds, walls, null, 0.45)
	return m


func _jam(m: SquadMind) -> void:
	for i: int in SquadSight.LEG_TICKS:
		assert_false(m.sidestep.unstuck(m, _squad.pit, _map).is_finite())
		_squad.pit.tick += 1


func test_a_strafe_into_the_van_leaves_through_the_gap_and_cancels_on_lost_sight() -> void:
	_street()
	var m: SquadMind = _stopped()
	_jam(m)
	var v: Vector2 = m.sidestep.unstuck(m, _squad.pit, _map)
	assert_almost_eq(v, Vector2.UP * m.agent.arch.speed_mps, Vector2.ONE * 0.001)
	m.agent.sees = false
	_squad.pit.tick += 1
	assert_false(m.sidestep.unstuck(m, _squad.pit, _map).is_finite())
	assert_false(m.sidestep.bend.is_finite())


func test_a_moving_strafe_or_an_interrupted_one_does_not_change_direction() -> void:
	_street()
	var m: SquadMind = _stopped()
	_jam(m)
	m.agent.pos.y -= 0.2
	assert_false(m.sidestep.unstuck(m, _squad.pit, _map).is_finite())
	_squad.pit.tick += 2
	_jam(m)
	_squad.pit.tick += 1
	assert_false(m.sidestep.unstuck(m, _squad.pit, _map).is_finite())
