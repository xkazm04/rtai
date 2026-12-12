extends GutTest
## n39 ghosts: a body Dent's drop shoves out of the lane hits the hostiles standing where it
## lands (DentBowl); only with the lane's flag on.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghost: GhostDeploy
var row: GhostAttacks.DeployRow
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
	row = ghost.strike.attacks.deploy[&"dent"]
	pilot.ghosts.forms.selected = &"dent"
	tuning = SoulsN39.shipped()


func _spawn(at: Vector2, hp: float = 50.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = hp
	foe.hp = hp
	return foe


## Press Dent along +x and run to the ram's tick.
func _ram() -> void:
	var key: int = 1 << pilot.actions.bit(&"ghost_deploy")
	var aim: int = PlayerCommand.pack_aim(Vector2.RIGHT, pilot.actions, 8.0)
	stage.tick += 1
	pilot.drive(stage, TickInput.new(aim | key))
	for _i: int in row.charge_ticks:
		stage.tick += 1
		pilot.drive(stage, TickInput.new(aim))


func test_a_shoved_body_hits_the_man_standing_where_it_lands() -> void:
	var rammed: Fighter = _spawn(Vector2(4, 1.2))
	var beside: Fighter = _spawn(Vector2(4, 1.2 + row.shove_m + 0.8))
	var far: Fighter = _spawn(Vector2(4, 1.2 + row.shove_m + tuning.bowl_reach_m + 2.0))
	_ram()
	assert_lt(rammed.hp, 50.0, "the lane's own victim")
	assert_gt(rammed.pos.y, 3.0, "shoved out of the lane to his own side")
	assert_almost_eq(beside.hp, 50.0 - tuning.bowl_damage, 0.001, "bowled by the thrown body")
	assert_gt(squad.mind_for(beside).stun_until, arena.tick, "and held")
	assert_gt(beside.pos.y, 1.2 + row.shove_m + 0.8, "knocked on, away from the body")
	assert_eq(far.hp, 50.0, "out of the bowl's reach")
	var bowl: DentBowl = ghost.dump.bowl
	assert_eq(bowl.last_at.size(), 1, "the view is told where the bowl landed")
	assert_eq(bowl.last_tick, stage.tick)
	assert_gt(bowl.last_dir[0].y, 0.0, "and which way the man was knocked")


func test_a_bowled_kill_is_dents_kill() -> void:
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(4, 1.2), 1.0)
	var beside: Fighter = _spawn(Vector2(4, 1.2 + row.shove_m + 0.8), tuning.bowl_damage)
	_ram()
	assert_false(beside.alive())
	assert_eq(ghost.strike.release_kills, 2, "the lane's kill and the bowled one")
	assert_eq(ghost.dump.bowl.hits, 1)
	assert_eq(ghost.dump.bowl.kills, 1)


func test_one_man_between_two_thrown_bodies_is_hit_once() -> void:
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(4, 1.2))
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(4.6, 1.2))
	var beside: Fighter = _spawn(Vector2(4.3, 1.2 + row.shove_m + 0.8))
	_ram()
	assert_almost_eq(beside.hp, 50.0 - tuning.bowl_damage, 0.001)


func test_flag_off_the_shove_stops_at_the_body() -> void:
	SoulsN39.forced = 0
	_build()
	var rammed: Fighter = _spawn(Vector2(4, 1.2))
	var beside: Fighter = _spawn(Vector2(4, 1.2 + row.shove_m + 0.8))
	_ram()
	assert_lt(rammed.hp, 50.0)
	assert_eq(beside.hp, 50.0, "flag off: nobody is bowled")


func test_the_bowl_burst_lives_for_its_ticks() -> void:
	assert_eq(DentBowlView.burst_k(-1), 0.0)
	assert_eq(DentBowlView.burst_k(0), 1.0)
	assert_eq(DentBowlView.burst_k(DentBowlView.TICKS), 0.0)
