extends GutTest
## n39 ghosts, round 2: the skill elements of the two "buttons". Ohm's drop closes a circuit
## back to Rivet (OhmCircuit: the bodies on the line between them), Tonnage's drop pins what
## survives under his fists (TonnagePin). Only with the lane's flag on.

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


func test_the_line_from_ohm_through_rivet_takes_the_bodies_standing_on_it() -> void:
	var on_line: Fighter = _spawn(Vector2(2.0, 0.3))
	var behind: Fighter = _spawn(Vector2(-7.0, -0.4))
	var too_far: Fighter = _spawn(Vector2(-10.5, 0.0))
	var beside: Fighter = _spawn(Vector2(2.0, 3.0))
	var in_ring: Fighter = _spawn(Vector2(9.0, 2.0))
	_drop(&"ohm", 9.0)
	var damage: float = ghost.strike.attacks.num(&"ohm", &"bolt_damage")
	assert_almost_eq(ghost.spot, Vector2(9.0, 0.0), Vector2.ONE * 0.3, "Ohm stands at the aim")
	assert_almost_eq(on_line.hp, 50.0 - damage, 0.001, "the line took him, as the ring would")
	assert_eq(beside.hp, 50.0, "3 m off the line: untouched")
	assert_almost_eq(in_ring.hp, 50.0 - damage, 0.001, "the ring's own are struck once")
	assert_almost_eq(behind.hp, 50.0 - damage, 0.001, "it runs on through Rivet to his back")
	assert_eq(too_far.hp, 50.0, "only as far behind him as Ohm stands in front")
	assert_eq(ghost.dump.circuit.hits, 2)
	assert_eq(ghost.dump.circuit.last_at.size(), 2)


func test_the_line_swings_with_rivet_during_the_charge() -> void:
	var first: Fighter = _spawn(Vector2(2.0, 0.0))
	var second: Fighter = _spawn(Vector2(2.0, 3.1))
	_drop(&"ohm", 9.0, Vector2(0.0, 4.0))
	assert_eq(first.hp, 50.0, "the line left him when Rivet stepped away")
	assert_lt(second.hp, 50.0, "and now runs through the other")


func test_a_boss_is_never_on_the_line_and_the_flag_off_has_no_line() -> void:
	var boss: Fighter = _spawn(Vector2(2.0, 0.0))
	arena.boss = boss
	_drop(&"ohm", 9.0)
	assert_eq(boss.hp, 50.0)
	_build(0)
	var body: Fighter = _spawn(Vector2(2.0, 0.0))
	_drop(&"ohm", 9.0)
	assert_eq(body.hp, 50.0, "the base: only the ring")
	assert_eq(ghost.dump.circuit.hits, 0)


func test_tonnage_pins_the_heavy_he_lands_on_and_only_that_one() -> void:
	var under: Fighter = _spawn(Vector2(6.5, 0.0))
	var rim: Fighter = _spawn(Vector2(10.5, 0.0))
	var cop: Fighter = _spawn(Vector2(6.0, 1.0), 1.0)
	_drop(&"tonnage", 6.0)
	var hold: int = SoulsN39.shipped().pin_hold_ticks
	assert_false(cop.alive(), "a cop dies anywhere in the circle")
	assert_lt(rim.hp, 50.0, "the rim is hit")
	assert_lt(under.hp, 50.0)
	assert_eq(squad.mind_for(under).stun_until, arena.tick + hold, "pinned under his fists")
	assert_lt(squad.mind_for(rim).stun_until, arena.tick + hold, "the rim walks on")
	assert_eq(ghost.dump.pin.pins, 1)
	assert_eq(ghost.dump.pin.last, [under] as Array[Fighter])


func test_no_pin_with_the_flag_off() -> void:
	_build(0)
	var under: Fighter = _spawn(Vector2(6.5, 0.0))
	_drop(&"tonnage", 6.0)
	assert_lt(under.hp, 50.0)
	assert_eq(ghost.dump.pin.pins, 0)
	assert_lte(squad.mind_for(under).stun_until, arena.tick)


func test_the_views_fade_on_their_own_clocks() -> void:
	assert_eq(OhmCircuitView.bolt_k(0), 1.0)
	assert_eq(OhmCircuitView.bolt_k(OhmCircuitView.BOLT_TICKS), 0.0)
	assert_eq(TonnagePinView.held_k(0, 90), 1.0)
	assert_eq(TonnagePinView.held_k(90, 90), 0.0)
	var line: PackedVector2Array = OhmCircuitView.thread(Vector2.ZERO, Vector2(320, 0), 6.0, 3)
	assert_eq(line[0], Vector2.ZERO)
	assert_eq(line[line.size() - 1], Vector2(320, 0))
	for p: Vector2 in line:
		assert_lte(absf(p.y), 6.0, "a kink never leaves the swing")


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
