extends GutTest
## n45 (--riot-mill-n45): a big riot rank comes on Rivet instead of standing off, a man far behind
## does not call it back, and two foes of different size do not stand in one another.

const ON: String = "--riot-mill-n45=on"
const OFF: String = "--riot-mill-n45=off"

var _arena: CombatArena


func after_each() -> void:
	LaunchArgs.parse()


func _open(flag: String) -> void:
	LaunchArgs.parse([flag])
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-40, -6, 80, 12), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.rivet.hp = 100000.0
	_arena.rivet.max_hp = 100000.0


func _man(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, at, id)
	h.pos = at
	h.facing = at.direction_to(_arena.rivet.pos)
	return h


func _rank(count: int, x: float) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for i: int in count:
		out.append(_man(&"riot_cop", Vector2(x, (i - (count - 1) * 0.5) * 1.1)))
	return out


func _step(ticks: int) -> void:
	for i: int in ticks:
		_arena.step(_arena.tick + 1)


## How many of `men` are farther than `m` from Rivet.
func _beyond(men: Array[Fighter], m: float) -> int:
	var n: int = 0
	for h: Fighter in men:
		n += int(h.pos.distance_to(_arena.rivet.pos) > m)
	return n


func test_ten_abreast_come_on() -> void:
	_open(ON)
	var men: Array[Fighter] = _rank(10, 20.0)
	_step(600)
	assert_eq(_beyond(men, 7.0), 0, "ten seconds for twenty metres: everybody is there")


func test_off_ten_abreast_stand_off() -> void:
	_open(OFF)
	var men: Array[Fighter] = _rank(10, 20.0)
	_step(600)
	assert_gt(_beyond(men, 7.0), 4, "the fault this mends: the rank halts out there")


func test_a_man_far_behind_does_not_call_the_rank_back() -> void:
	for flag: String in [ON, OFF]:
		_open(flag)
		var men: Array[Fighter] = _rank(4, 12.0)
		var late: Fighter = _man(&"riot_cop", Vector2(34, 0))
		_step(120)
		var near: int = 4 - _beyond(men, 12.0)
		assert_eq(near, 4 if flag == ON else 0, flag)
		assert_lt(late.pos.x, 30.0, "he comes too")


func test_nobody_in_the_rank_steps_back() -> void:
	_open(ON)
	var men: Array[Fighter] = _rank(9, 16.0)
	men[2].pos.x = 13.0
	var last: float = 13.0
	for i: int in 120:
		_step(1)
		assert_lte(men[2].pos.x, last + 0.02)
		last = men[2].pos.x


func test_a_man_and_the_war_machine_do_not_share_a_spot() -> void:
	for id: StringName in [&"swat", &"riot_cop", &"rocket_trooper"]:
		_open(ON)
		var big: Fighter = _man(&"war_machine", Vector2(12, 0))
		var man: Fighter = _man(id, Vector2(12.1, 0.1))
		_step(240)  # long enough for a tell begun on the spot: nobody walks in his tell
		assert_gt(big.pos.distance_to(man.pos), 0.9, id)


func test_who_walks_makes_way_for_who_stands() -> void:
	_open(ON)
	var pit: EnemyPit = _arena.squad_ai.pit
	var gunner: EnemyAgent = EnemyAgent.make(
		1, pit.roster.archetype(&"robot_gunner"), Vector2(5, 0)
	)
	var thug: EnemyAgent = EnemyAgent.make(2, pit.roster.archetype(&"robot_thug"), Vector2(5.4, 0))
	pit.agents = [gunner, thug]
	assert_gt(pit.apart.out_of(thug, Vector2.ZERO, pit).x, 1.0)
	thug.vel = Vector2(-2, 0)
	assert_lt(pit.apart.out_of(gunner, Vector2.ZERO, pit).x, 0.0, "the smaller one too")
