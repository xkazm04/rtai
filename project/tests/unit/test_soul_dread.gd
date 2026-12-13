extends GutTest
## n39 ghosts: humans break and run (the squad's own panic) when a soul strikes a body beside
## them or lands on top of them (SoulDread); machines stand; nothing with the flag off.

const S := EnemyAgent.State

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var ghost: GhostDeploy
var dread: SoulDread
var tuning: SoulsN39
var none: Array[Fighter] = []


func before_each() -> void:
	SoulsN39.forced = 1
	_build()


func after_each() -> void:
	SoulsN39.forced = -1


func _build() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	arena = stage.arena
	arena.rivet.pos = Vector2.ZERO
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	stage.pilot = StagePilot.new(PlayerActions.shipped(false))
	ghost = stage.pilot.ghosts.deploy
	ghost.dump.stage_now = stage
	dread = ghost.dump.dread
	tuning = SoulsN39.shipped()


func _spawn(at: Vector2) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = 10.0
	foe.hp = 10.0
	return foe


## A soul standing at `soul_at` wounds `body`; `spared` are left alone.
func _strike(body: Fighter, soul_at: Vector2, spared: Array[Fighter] = none) -> void:
	ghost.spot = soul_at
	dread.watch(arena)
	body.hp -= 1.0
	dread.react(ghost, soul_at, spared)


func _panics(foe: Fighter) -> bool:
	var mind: SquadMind = squad.mind_for(foe)
	return mind.motion == S.PANIC and mind.agent.state == S.PANIC


func test_a_witness_beside_a_struck_body_breaks_and_runs() -> void:
	var struck: Fighter = _spawn(Vector2(5, 0.5))
	var witness: Fighter = _spawn(Vector2(6, 1.5))
	_strike(struck, Vector2(5, 0))
	assert_true(_panics(witness), "the squad's own panic run")
	var mind: SquadMind = squad.mind_for(witness)
	assert_eq(mind.agent.timer, tuning.dread_flee_ticks)
	assert_false(mind.agent.token, "he gives up his turn to shoot")
	assert_eq(dread.routs, 1)
	var goal: Vector2 = mind.destination()
	assert_true(goal.is_finite(), "he has somewhere to run")
	assert_gt((goal - witness.pos).dot(witness.pos - ghost.spot), 0.0, "away from the soul")


func test_the_struck_body_a_machine_and_a_far_human_stand() -> void:
	var struck: Fighter = _spawn(Vector2(5, 0))
	var robot: Fighter = _spawn(Vector2(6, 0))
	robot.machine = true
	var far: Fighter = _spawn(Vector2(5 + tuning.dread_reach_m + 1.0, 0))
	_strike(struck, Vector2(4, 0))
	assert_false(_panics(struck), "the struck body has its own hit reaction")
	assert_false(_panics(robot), "machines do not fear")
	assert_false(_panics(far), "out of reach")
	assert_eq(dread.routs, 0)


func test_a_strike_that_wounds_nobody_frightens_nobody() -> void:
	var near: Fighter = _spawn(Vector2(5, 1))
	ghost.spot = Vector2(5, 0)
	dread.watch(arena)
	dread.react(ghost, ghost.spot, none)
	assert_false(_panics(near), "a whiff is not a death beside him")


func test_flag_off_nobody_runs() -> void:
	SoulsN39.forced = 0
	_build()
	var struck: Fighter = _spawn(Vector2(5, 0.5))
	var witness: Fighter = _spawn(Vector2(6, 1))
	_strike(struck, Vector2(5, 0))
	dread.behold(ghost, ghost.strike.attacks.deploy[&"tonnage"])
	stage.tick += 60
	dread.step(ghost)
	assert_false(_panics(witness))
	assert_eq(dread.routs, 0)


func test_an_area_soul_landing_routs_the_humans_inside_its_circle() -> void:
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[&"tonnage"]
	var inside: Fighter = _spawn(Vector2(3, 0))
	var outside: Fighter = _spawn(Vector2(row.radius_m + 2.0, 0))
	ghost.spot = Vector2.ZERO
	dread.behold(ghost, row)
	assert_false(_panics(inside), "he has not taken it in yet")
	stage.tick += tuning.dread_react_ticks - 1
	dread.step(ghost)
	assert_false(_panics(inside), "one tick short of his reaction")
	stage.tick += 1
	dread.step(ghost)
	assert_true(_panics(inside))
	assert_false(_panics(outside))
	var timer: int = squad.mind_for(inside).agent.timer
	var left: int = row.charge_ticks - tuning.dread_react_ticks
	assert_eq(timer, left + tuning.dread_behold_ticks, "to the dump and a little past it")
	var idle: StreamPeerBuffer = StreamPeerBuffer.new()
	dread.write_state(idle)
	assert_eq(idle.get_size(), 0, "nothing pending is hashed")


func test_a_pending_reaction_is_in_the_state() -> void:
	ghost.spot = Vector2.ZERO
	dread.behold(ghost, ghost.strike.attacks.deploy[&"tonnage"])
	var pending: StreamPeerBuffer = StreamPeerBuffer.new()
	dread.write_state(pending)
	assert_gt(pending.get_size(), 0)


func test_kerf_arriving_routs_nobody() -> void:
	var near: Fighter = _spawn(Vector2(1, 0))
	ghost.spot = Vector2.ZERO
	dread.behold(ghost, ghost.strike.attacks.deploy[&"kerf"])
	stage.tick += tuning.dread_react_ticks
	dread.step(ghost)
	assert_false(_panics(near), "Kerf has no circle: his cut is the surprise")


func test_the_bodies_the_chain_is_about_to_cut_are_spared() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var next: Fighter = _spawn(Vector2(6.5, 0))
	var witness: Fighter = _spawn(Vector2(5, 2))
	var queue: Array[Fighter] = [next]
	_strike(first, Vector2(4, 0), queue)
	assert_false(_panics(next), "he is Kerf's already")
	assert_true(_panics(witness))


func test_a_second_strike_keeps_one_rout_and_the_longer_clock() -> void:
	var struck: Fighter = _spawn(Vector2(5, 0))
	var witness: Fighter = _spawn(Vector2(6, 0))
	_strike(struck, Vector2(4, 0))
	squad.mind_for(witness).agent.timer = 5
	_strike(struck, Vector2(4, 0))
	assert_eq(dread.routs, 1, "one rout per panic")
	assert_eq(squad.mind_for(witness).agent.timer, tuning.dread_flee_ticks)


func test_a_stunned_body_is_left_to_its_stun() -> void:
	var struck: Fighter = _spawn(Vector2(5, 0))
	var witness: Fighter = _spawn(Vector2(6, 0))
	squad.mind_for(witness).stun_until = arena.tick + 30
	_strike(struck, Vector2(4, 0))
	assert_false(_panics(witness))


func test_a_real_tonnage_dump_routs_the_survivors_beside_its_dead() -> void:
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy[&"tonnage"]
	var dead: Fighter = _spawn(Vector2(row.radius_m - 0.5, 0))
	dead.hp = 1.0
	var survivor: Fighter = _spawn(Vector2(row.radius_m + 1.5, 0))
	var pilot: StagePilot = stage.pilot
	pilot.ghosts.forms.selected = &"tonnage"
	var key: int = 1 << pilot.actions.bit(&"ghost_deploy")
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 0.5)
	stage.tick += 1
	pilot.drive(stage, TickInput.new(aim | key))
	for _i: int in row.charge_ticks + 1:
		stage.tick += 1
		pilot.drive(stage, TickInput.new(aim))
	assert_false(dead.alive(), "the dump kills inside the circle")
	assert_true(_panics(survivor), "the man just outside it runs")
