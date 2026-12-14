extends GutTest
## n40 souls: Tonnage's answer to a perfect defence lands on the attacker when Rivet's own ring
## holds nobody (TonnageAnswerReach); a body beside Rivet still gets the stamp round him. And when
## Dent's ready cue (DentReadyCarView) shows.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var ghosts: GhostPilot
var strikes: SoulAnswerStrike = SoulAnswerStrike.new()
var tuning: SoulsN39


func before_each() -> void:
	_build(1)


func after_each() -> void:
	SoulsN39.forced = -1
	SoulsN40.forced = -1


func _build(flag: int) -> void:
	SoulsN39.forced = 1
	SoulsN40.forced = flag
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	arena = stage.arena
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	var pilot: StagePilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghosts = pilot.ghosts
	ghosts.deploy.dump.stage_now = stage
	tuning = SoulsN39.shipped()
	arena.rivet.pos = Vector2.ZERO
	arena.rivet.facing = Vector2.RIGHT


func _cop(at: Vector2) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"patrol_cop")
	foe.pos = at
	foe.max_hp = 50.0
	foe.hp = 50.0
	return foe


func test_a_shooter_metres_away_gets_the_stamp() -> void:
	var shooter: Fighter = _cop(Vector2(8.0, 0.0))
	var beside: Fighter = _cop(Vector2(8.0, 1.5))
	var struck: PackedVector2Array = strikes.strike(ghosts, &"tonnage", shooter, tuning)
	assert_eq(struck.size(), 2, "the shooter and the man beside him")
	assert_lt(shooter.hp, 50.0)
	assert_lt(beside.hp, 50.0)
	assert_gt(shooter.pos.x, 8.0, "shoved on, away from Rivet")
	assert_eq(strikes.last_at, Vector2(8.0, 0.0), "the view opens the stamp's ring there")


func test_a_body_beside_rivet_still_gets_the_stamp_round_him() -> void:
	var shooter: Fighter = _cop(Vector2(8.0, 0.0))
	var near: Fighter = _cop(Vector2(1.5, 0.0))
	var struck: PackedVector2Array = strikes.strike(ghosts, &"tonnage", shooter, tuning)
	assert_eq(struck.size(), 1)
	assert_lt(near.hp, 50.0)
	assert_eq(shooter.hp, 50.0, "the n39 rule while someone stands in his ring")
	assert_eq(strikes.last_at, arena.rivet.pos)


func test_with_the_flag_off_the_stamp_stays_round_rivet() -> void:
	_build(0)
	var shooter: Fighter = _cop(Vector2(8.0, 0.0))
	var struck: PackedVector2Array = strikes.strike(ghosts, &"tonnage", shooter, tuning)
	assert_eq(struck.size(), 0, "the before: nobody in the ring, nothing hit")
	assert_eq(shooter.hp, 50.0)


func test_the_soul_stands_before_the_attacker_when_his_stamp_went_there() -> void:
	var at: Vector2 = SoulAnswerBody.stand(&"tonnage", Vector2.ZERO, Vector2(8.0, 0.0))
	assert_almost_eq(at.x, 8.0 - SoulAnswerBody.TONNAGE_AHEAD_M, 0.001)
	var close: Vector2 = SoulAnswerBody.stand(&"tonnage", Vector2.ZERO, Vector2(2.0, 0.0))
	assert_almost_eq(close.x, SoulAnswerBody.TONNAGE_AHEAD_M, 0.001, "in front of Rivet")
	SoulsN40.forced = 0
	var off: Vector2 = SoulAnswerBody.stand(&"tonnage", Vector2.ZERO, Vector2(8.0, 0.0))
	assert_almost_eq(off.x, SoulAnswerBody.TONNAGE_AHEAD_M, 0.001)


func test_the_ready_cue_shows_while_dent_is_his_and_ready() -> void:
	var act: StringName = ghosts.forms.table.form(&"dent").unlock
	ghosts.forms.apply_locks([] as Array[StringName])
	if act != &"":
		assert_false(DentReadyCarView.ready_for(ghosts), "Dent is not his yet")
	ghosts.forms.apply_locks([act] as Array[StringName])
	ghosts.forms.selected = &"tonnage"
	assert_true(DentReadyCarView.ready_for(ghosts), "his number key works with another selected")
	ghosts.deploy.cooldowns[&"dent"] = 30
	assert_false(DentReadyCarView.ready_for(ghosts), "on cooldown")
	ghosts.deploy.cooldowns.clear()
	_build(0)
	ghosts.forms.selected = &"dent"
	assert_false(DentReadyCarView.ready_for(ghosts), "nothing with the flag off")
