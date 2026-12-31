extends GutTest
## n45 souls-feel: a soul key pressed a moment early is kept, the soul on the street makes room
## for it, and a key that brings nothing says so. Off, a press is what it was.

var stage: CollectCallStage
var pilot: StagePilot
var ghost: GhostDeploy
var squad: ArenaSquad


func before_each() -> void:
	SoulsFeel.forced = 1
	_open()


func after_each() -> void:
	SoulsFeel.forced = -1


func _open() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	var arena: CombatArena = stage.arena
	arena.rivet.pos = Vector2.ZERO
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghost = pilot.ghosts.deploy


func _drive(slot: int = 0) -> void:
	stage.tick += 1
	var word: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 6.0)
	if slot > 0:
		word |= 1 << pilot.actions.bit(GhostNumberKeys.ACTIONS[slot - 1])
	pilot.drive(stage, TickInput.new(word))


func _until(id: StringName, most: int) -> int:
	for i: int in most:
		if ghost.form == id and ghost.phase == GhostDeploy.Phase.ACTIVE:
			return i
		_drive()
	return -1


func test_a_second_soul_comes_as_soon_as_the_first_has_struck() -> void:
	_drive(2)
	_drive()
	_drive(4)
	assert_eq(ghost.form, &"tonnage", "the first soul keeps his strike")
	assert_eq(ghost.early.form, &"ohm")
	assert_eq(ghost.refusals, 0, "a kept press is no refusal")
	var waited: int = _until(&"ohm", 80)
	assert_between(waited, 1, 45)
	assert_eq(ghost.strike.release_form, &"tonnage", "and he has struck")
	assert_eq(ghost.early.form, &"")
	assert_false(ghost.early.leaving)


func test_off_the_second_press_is_refused_as_before() -> void:
	SoulsFeel.forced = 0
	_open()
	_drive(2)
	_drive()
	_drive(4)
	assert_eq(ghost.refusals, 1)
	assert_eq(ghost.last_refusal, &"busy")
	assert_eq(_until(&"ohm", 120), -1)


func _foe(at: Vector2) -> Fighter:
	stage.arena.hostiles.clear()
	var foe: Fighter = squad.spawn_member(stage.arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = 1000.0
	foe.hp = 1000.0
	return foe


func test_kerf_waits_for_a_foe_one_step_outside_his_reach() -> void:
	var foe: Fighter = _foe(Vector2(9.8, 0.0))
	_drive(3)
	assert_eq(ghost.early.form, &"kerf")
	assert_eq(ghost.refusals, 0)
	for i: int in 10:
		_drive()
	assert_eq(ghost.phase, GhostDeploy.Phase.IDLE, "his reach stays what it is")
	foe.pos = Vector2(8.8, 0.0)
	_drive()
	assert_eq(ghost.form, &"kerf")
	assert_eq(ghost.dump.kerf.target, foe)


func test_kerf_waits_for_a_foe_behind_a_wall_to_step_out() -> void:
	var foe: Fighter = _foe(Vector2(7.0, 0.0))
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes = [Rect2(3.0, -1.0, 1.0, 2.0)]
	walls.kinds = ["wall_high"]
	stage.arena.walls = walls
	_drive(3)
	assert_eq(ghost.early.form, &"kerf")
	_drive()
	assert_eq(ghost.phase, GhostDeploy.Phase.IDLE, "never through the wall")
	stage.arena.walls = ArenaWalls.new()
	_drive()
	assert_eq(ghost.dump.kerf.target, foe)


func test_kerf_gives_up_once_and_says_so() -> void:
	@warning_ignore("return_value_discarded")
	_foe(Vector2(9.8, 0.0))
	_drive(3)
	for i: int in SoulPress.STEP_IN_TICKS + 5:
		_drive()
	assert_eq(ghost.early.form, &"")
	assert_eq(ghost.refusals, 1)
	assert_eq(ghost.last_refusal, &"no_target")
	assert_false(ghost.cooldowns.has(&"kerf"))


func test_kerf_does_not_wait_for_a_foe_who_is_far() -> void:
	@warning_ignore("return_value_discarded")
	_foe(Vector2(12.0, 0.0))
	_drive(3)
	assert_eq(ghost.refusals, 1)


func test_the_last_of_two_kept_presses_goes() -> void:
	_drive(2)
	_drive()
	_drive(4)
	_drive()
	_drive(1)
	assert_eq(ghost.early.form, &"dent")
	assert_gt(_until(&"dent", 60), 0)


func test_a_clock_nearly_run_out_is_waited_for_and_a_long_one_is_not() -> void:
	ghost.cooldowns[&"ohm"] = SoulPress.SOON_TICKS + 10
	_drive(4)
	assert_eq(ghost.last_refusal, &"cooldown")
	assert_eq(ghost.refusals, 1)
	ghost.cooldowns[&"ohm"] = 10
	_drive()
	_drive(4)
	assert_eq(ghost.refusals, 1)
	assert_between(_until(&"ohm", 20), 5, 10)


func test_the_clock_of_a_soul_who_makes_room_is_whole() -> void:
	_drive(2)
	_drive()
	_drive(4)
	var waited: int = _until(&"ohm", 80)
	var whole: int = ghost.strike.attacks.deploy[&"tonnage"].cooldown_ticks
	assert_eq(ghost.cooldowns[&"tonnage"], whole - waited - 2)


func test_a_locked_key_says_so_and_off_it_is_silent() -> void:
	for id: StringName in pilot.ghosts.forms.table.deploy_slots:
		pilot.ghosts.forms.table.form(id).unlock = &"never"
	pilot.ghosts.forms.locks.on = true
	_drive(1)
	assert_eq(ghost.last_refusal, GhostLocks.LOCKED)
	assert_eq(ghost.refused_form, &"dent")
	SoulsFeel.forced = 0
	ghost.early = SoulPress.new()
	_drive()
	_drive(2)
	assert_eq(ghost.refusals, 1)


func test_rivets_death_drops_the_kept_press() -> void:
	_drive(2)
	_drive()
	_drive(4)
	stage.arena.rivet.hp = 0.0
	_drive()
	_drive()
	assert_eq(ghost.early.form, &"")


func test_each_refusal_has_its_picture() -> void:
	assert_eq(SoulPressView.reason(&"cooldown"), SoulPressView.Say.CLOCK)
	assert_eq(SoulPressView.reason(&"locked"), SoulPressView.Say.LOCKED)
	assert_eq(SoulPressView.reason(&"no_target"), SoulPressView.Say.NOBODY)
	assert_almost_eq(SoulPressView.back_share(120, 480), 0.75, 0.001)
