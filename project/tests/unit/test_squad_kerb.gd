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
