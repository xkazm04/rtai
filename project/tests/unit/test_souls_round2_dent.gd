extends GutTest
## n39 ghosts, round 2: Dent's drop sets off the car on its lane (DentCarBomb), a pin needs a
## squad body, and humans run from a full form's strike (SoulDread through GhostPilot).

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghost: GhostDeploy
var ctx: WorldContext


func before_each() -> void:
	_build(1)


func after_each() -> void:
	SoulsN39.forced = -1


func _build(flag: int) -> void:
	SoulsN39.forced = flag
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	ctx = World.build_context(bus, data, 24)
	stage.setup(ctx)
	arena = stage.arena
	arena.rivet.pos = Vector2.ZERO
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghost = pilot.ghosts.deploy


func _spawn(at: Vector2, hp: float = 50.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = hp
	foe.hp = hp
	return foe


## Press `form` along +x at `reach` m and run to its dump tick; `step_to` moves Rivet there
## one tick before the dump (INF = he stands).
func _drop(form: StringName, reach: float, step_to: Vector2 = Vector2.INF) -> void:
	pilot.ghosts.forms.selected = form
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[form]
	var key: int = 1 << pilot.actions.bit(&"ghost_deploy")
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, reach)
	stage.tick += 1
	pilot.drive(stage, TickInput.new(aim | key))
	for i: int in row.charge_ticks:
		if i == row.charge_ticks - 1 and step_to.is_finite():
			arena.rivet.pos = step_to
		stage.tick += 1
		pilot.drive(stage, TickInput.new(aim))


## A sedan parked beside Dent's lane (+x, 8 m) and a man in cover behind it, off the lane.
func _car_and_a_man_behind_it() -> Array:
	var svc: VehicleService = autofree(VehicleService.new())
	svc.setup(ctx)
	stage.vehicles = svc
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2(5.0, 2.0), Vector2.RIGHT)
	var man: Fighter = _spawn(Vector2(5.0, 4.5))
	return [car, man]


func test_dents_ram_sets_off_the_car_on_its_lane_and_takes_the_man_behind_it() -> void:
	var set_up: Array = _car_and_a_man_behind_it()
	var car: VehicleBody = set_up[0]
	var man: Fighter = set_up[1]
	_drop(&"dent", 8.0)
	var dent: DentStage = pilot.ghosts.dent
	assert_eq(car.state, VehicleBody.State.WRECK, "the car went up")
	assert_almost_eq(man.hp, 50.0 - dent.num(&"blast_damage"), 0.001, "the blast, not the ram")
	assert_eq(ghost.dump.car_bomb.last_tick, stage.tick, "the fireball is drawn at the car")
	assert_eq(ghost.dump.car_bomb.last_at, car.pos)
	assert_eq(ghost.dump.car_bomb.blasts, 1)
	assert_eq(DentCarBombView.burst_k(0), 0.0)
	assert_eq(DentCarBombView.burst_k(DentCarBombView.BURST_TICKS), 1.0)
	assert_eq(arena.rivet.hp, arena.rivet.max_hp, "his blast never hurts Rivet")


func test_a_car_out_of_the_lanes_reach_or_a_wreck_is_left_alone() -> void:
	var cars: Array[VehicleBody] = []
	var far: VehicleBody = VehicleBody.new(1, null, Vector2(5.0, 6.0), Vector2.RIGHT)
	var wreck: VehicleBody = VehicleBody.new(2, null, Vector2(5.0, 1.0), Vector2.RIGHT)
	wreck.state = VehicleBody.State.WRECK
	var near: VehicleBody = VehicleBody.new(3, null, Vector2(3.0, -2.0), Vector2.RIGHT)
	cars.append_array([far, wreck])
	var reach: float = SoulsN39.shipped().car_reach_m
	assert_null(DentCarBomb.pick(cars, Vector2.ZERO, Vector2(8.0, 0.0), reach))
	cars.append(near)
	assert_eq(DentCarBomb.pick(cars, Vector2.ZERO, Vector2(8.0, 0.0), reach), near)


func test_no_car_bomb_with_the_flag_off() -> void:
	_build(0)
	var set_up: Array = _car_and_a_man_behind_it()
	var car: VehicleBody = set_up[0]
	var man: Fighter = set_up[1]
	_drop(&"dent", 8.0)
	assert_ne(car.state, VehicleBody.State.WRECK)
	assert_eq(man.hp, 50.0)


func test_a_boss_behind_the_car_is_not_taken_by_the_car_bomb() -> void:
	var set_up: Array = _car_and_a_man_behind_it()
	var car: VehicleBody = set_up[0]
	var man: Fighter = set_up[1]
	arena.boss = man
	_drop(&"dent", 8.0)
	assert_eq(car.state, VehicleBody.State.WRECK, "the car still goes up")
	assert_eq(man.hp, 50.0, "a soul's new strikes never touch a boss")


func test_a_pin_needs_a_body_the_squad_owns() -> void:
	var loose: Fighter = arena.spawn_guard(Vector2(6.3, 0.0))
	loose.pos = Vector2(6.3, 0.0)
	loose.max_hp = 50.0
	loose.hp = 50.0
	_drop(&"tonnage", 6.0)
	assert_lt(loose.hp, 50.0, "the dump hit him")
	assert_eq(ghost.dump.pin.pins, 0, "but nothing can hold him: no pin, no clamp")
	assert_true(ghost.dump.pin.last.is_empty())


## Tonnage's full form: Q, the form settles, one slam, `after` ticks on.
func _slam(after: int) -> void:
	pilot.ghosts.transform_unlocked = true
	var keys: Array[StringName] = [&"power_hauler", &"melee"]
	var waits: Array[int] = [pilot.ghosts.forms.table.form(&"tonnage").enter_ticks + 2, after]
	for i: int in keys.size():
		stage.tick += 1
		pilot.drive(stage, TickInput.new(1 << pilot.actions.bit(keys[i])))
		for n: int in waits[i]:
			stage.tick += 1
			pilot.drive(stage, TickInput.new(0))


func test_humans_run_from_a_full_forms_strike_too() -> void:
	var struck: Fighter = _spawn(Vector2(1.6, 0.0), 1.0)
	var watcher: Fighter = _spawn(Vector2(4.9, 0.0))
	_slam(50)
	assert_true(pilot.ghosts.settled_in(&"tonnage"))
	assert_false(struck.alive(), "the slam killed the man at his feet")
	assert_eq(watcher.hp, 50.0, "the watcher stood outside the slam")
	assert_eq(squad.mind_for(watcher).motion, EnemyAgent.State.PANIC, "and ran from the form")


func test_nobody_runs_from_a_full_form_with_the_flag_off() -> void:
	_build(0)
	var struck: Fighter = _spawn(Vector2(1.6, 0.0), 1.0)
	var watcher: Fighter = _spawn(Vector2(4.9, 0.0))
	_slam(50)
	assert_false(struck.alive())
	assert_ne(squad.mind_for(watcher).motion, EnemyAgent.State.PANIC)
