extends GutTest
## n45 (--free-spot-n45): where a boss's parked car is drawn, there is its solid box.

var _before: TestStateGuard


func before_each() -> void:
	_before = TestStateGuard.snapshot()


## The arena session adds its input actions: what it left goes with it.
func after_each() -> void:
	_before.restore()


func test_torques_cars_are_solid_where_they_are_drawn() -> void:
	LaunchArgs.parse(["--boss=torque", "--free-spot-n45=on"])
	var s: ArenaSession = ArenaSession.open(Events, Data, 1)
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var ground: Rect2 = s.stage.plan.area(String(spec.arena.area)).rect
	var at: Vector2 = ground.get_center()
	var hook: BossHook = _hook(s)
	BossFloor.settle(s.stage, spec.arena, at)
	hook.engage(s.stage, s.world.context().rng, spec, at + spec.arena.boss_at, ground)
	var lot: TorqueLot = (hook.fight.moves as TorqueMoves).lot
	assert_eq(lot.cars.size(), spec.arena.parked.size())
	for i: int in lot.cars.size():
		var pk: BossSpec.Parked = spec.arena.parked[i]
		var drawn: Vector2 = BossFloor.clear_of(s.stage.walls, at + pk.at, pk.head)
		assert_almost_eq(lot.cars[i].get_center(), drawn, Vector2(0.01, 0.01), "car %d" % i)
	s.close()


func _hook(s: ArenaSession) -> BossHook:
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			return h
	return null
