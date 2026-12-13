extends GutTest
## n39 ghosts: KerfChain beside the cut itself: the wave tally, the shared plan, the state.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghost: GhostDeploy
var row: GhostAttacks.DeployRow
var key: int
var tuning: SoulsN39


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
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghost = pilot.ghosts.deploy
	ghost.dump.stage_now = stage
	row = ghost.strike.attacks.deploy[&"kerf"]
	pilot.ghosts.forms.selected = &"kerf"
	key = 1 << pilot.actions.bit(&"ghost_deploy")
	tuning = SoulsN39.shipped()


func _spawn(at: Vector2, hp: float = 1.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.facing = Vector2.UP
	foe.max_hp = hp
	foe.hp = hp
	return foe


func _drive(bits: int = 0) -> void:
	stage.tick += 1
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 5.0)
	pilot.drive(stage, TickInput.new(aim | bits))


## Press and run to the first cut's tick (inclusive).
func _cut_first() -> void:
	_drive(key)
	for _i: int in row.charge_ticks:
		_drive()


func _run(ticks: int) -> void:
	for _i: int in ticks:
		_drive()


func test_the_wave_tally_counts_one_cast_and_every_kill() -> void:
	var tally: GhostDeployTally = GhostDeployTally.new()
	tally.begin(stage.tick)
	for x: float in [5.0, 7.0, 9.0]:
		@warning_ignore("return_value_discarded")
		_spawn(Vector2(x, 0))
	_drive(key)
	tally.sample(stage)
	for _i: int in row.charge_ticks + 2 * tuning.chain_gap_ticks:
		_drive()
		tally.sample(stage)
	var out: Dictionary = {}
	tally.append_wave(out)
	var casts: Dictionary = out["deploys"]
	var kills: Dictionary = out["deploy_kills"]
	var cast_n: int = casts.get(&"kerf", -1)
	var kill_n: int = kills.get(&"kerf", -1)
	assert_eq(cast_n, 1, "one press, one cast")
	assert_eq(kill_n, 3, "the chain's kills are Kerf's")


func test_the_plan_is_the_preview_and_orders_nearest_first() -> void:
	var first: Fighter = _spawn(Vector2(5, 0))
	var far: Fighter = _spawn(Vector2(9, 0))
	var near: Fighter = _spawn(Vector2(6.5, 0))
	var chain: KerfChain = ghost.dump.kerf.chain
	var plan: Array[Fighter] = chain.plan(ghost, Vector2.ZERO, first)
	assert_eq(plan, [near, far] as Array[Fighter])
	assert_true(first.alive() and far.alive() and near.alive(), "a plan cuts nobody")


func test_the_chain_is_in_the_state_only_while_it_runs() -> void:
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(5, 0))
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(7, 0))
	_cut_first()
	var running: StreamPeerBuffer = StreamPeerBuffer.new()
	ghost.dump.kerf.chain.write_state(running)
	assert_gt(running.get_size(), 0, "a pending cut is hashed")
	_run(tuning.chain_gap_ticks)
	var done: StreamPeerBuffer = StreamPeerBuffer.new()
	ghost.dump.kerf.chain.write_state(done)
	assert_eq(done.get_size(), 0, "nothing left to hash")
