extends GutTest

var _arena: CombatArena
var _f: BossFight
var _stance: BossStance
var _blade: PlayerMelee
var _finish: BossFinish


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(5)
	_arena = CombatArena.new(CombatTuning.shipped(), bus, rng.stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2(2, 0))
	_f.brain = BossBrain.new(_f, rng.stream(&"brain"))
	_arena.duel = Duel.make(true, false)
	_f.brain.defence = BossDefence.new(BossDefenceTable.shipped().rows[spec.id], _f.body.id)
	_stance = BossStance.enrol(_arena, _f)
	_blade = PlayerMelee.new()
	_finish = _f.brain.finish
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_finish.step(_arena, _f, _blade)


func test_a_slanted_cut_that_lands_can_still_take_the_opening() -> void:
	_stance.defence.riposte = true
	assert_true(_f.knock_down(84, 1.0))
	_arena.rivet.facing = Vector2(0.19, 0.982).normalized()
	assert_false(BossFinish.in_reach(_arena.rivet, _f.body))
	_damage(MeleeTable.CLAW)
	assert_false(_finish.active(), "no swing since the defence")
	_blade.combo.starts += 1
	_finish.step(_arena, _f, _blade)
	assert_false(_finish.active(), "the swing still has to land")
	_damage(&"gloria")
	assert_false(_finish.active(), "an old round cannot collect it")
	_damage(MeleeTable.CLAW)
	assert_true(_finish.active())


func test_first_press_after_a_parry_survives_the_recovery_tick() -> void:
	var timing: ParryTiming = ParryTiming.new(StanceTable.shipped())
	timing.step(true)
	assert_true(_stance.defence.parried(_f, timing))
	_blade.combo.starts += 1
	_finish.step(_arena, _f, _blade)
	assert_false(_finish.active())
	@warning_ignore("return_value_discarded")
	_f.step(1, Vector2.ZERO, 0.5)
	_stance.step(_arena, _f)
	_finish.step(_arena, _f, _blade)
	assert_true(_finish.active())


func _damage(id: StringName) -> void:
	_arena.damaged.emit(_f.body, 1.0, id, _f.body.pos, 1.0)
	_stance.step(_arena, _f)
	_finish.step(_arena, _f, _blade)


func test_wheel_guard_release_then_melee_reaches_a_boss_without_the_global_stance_flag() -> void:
	var stage: CollectCallStage = CollectCallStage.new(StageLayout.shipped())
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage.setup(World.build_context(bus, data, 22))
	var actions: PlayerActions = PlayerActions.shipped(true)
	stage.pilot = StagePilot.new(actions)
	stage.arena.rivet.pos = Vector2.ZERO
	stage.arena.rivet.facing = Vector2.RIGHT
	LaunchArgs.parse(["--boss-brain=on", "--defence-pays=on", "--stance=off"])
	var stance: BossStance = BossStance.enrol(stage.arena, _f)
	LaunchArgs.parse()
	_f.moves = BossMoves.new()
	_f.attack = BossAttack.new()
	_f.attack.parryable = true
	_f.state = BossFight.State.ACTIVE
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, actions)
	var guard: int = 1 << actions.bit(&"guard")
	var strike: int = 1 << actions.bit(&"melee")
	stage.pilot.drive(stage, TickInput.new(aim | guard))
	_finish.step(stage.arena, _f, stage.pilot.melee)
	assert_eq(stance.meet(stage.arena, _f, 10.0), 0.0)
	assert_eq(stance.defence.perfect_parries, 1)
	stage.pilot.drive(stage, TickInput.new(aim | guard | strike))
	assert_eq(stage.pilot.melee.combo.starts, 0)
	@warning_ignore("return_value_discarded")
	_f.step(1, Vector2.ZERO, 0.5)
	stance.step(stage.arena, _f)
	stage.pilot.drive(stage, TickInput.new(aim))
	_finish.step(stage.arena, _f, stage.pilot.melee)
	assert_false(_finish.active())
	stage.pilot.drive(stage, TickInput.new(aim | strike))
	_finish.step(stage.arena, _f, stage.pilot.melee)
	assert_eq(stage.pilot.melee.combo.starts, 1)
	assert_true(_finish.active())
