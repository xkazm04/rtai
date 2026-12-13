extends GutTest
## n39 ghosts, round 2: a roll through a pouncer's leap or a lobber's canister is a blow that
## crossed Rivet (SoulFoes.crossing), so the night's dodge window can pay the souls for it.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghosts: GhostPilot
var strikes: SoulAnswerStrike = SoulAnswerStrike.new()
var tuning: SoulsN39
var now: int = 0


func before_each() -> void:
	SoulsN39.forced = 1
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	arena = stage.arena
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.guard = PlayerGuard.new()
	pilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	ghosts = pilot.ghosts
	ghosts.deploy.dump.stage_now = stage
	tuning = SoulsN39.shipped()
	arena.rivet.pos = Vector2(6, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func after_each() -> void:
	SoulsN39.forced = -1


func _foe(id: StringName) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, Vector2.ZERO, id)
	foe.pos = Vector2.ZERO
	foe.facing = Vector2.RIGHT
	return foe


func _tick() -> void:
	now += 1
	stage.tick = now
	arena.guard.step(false, true)
	arena.step(now)


func _until(foe: Fighter, phase: int, limit: int = 600) -> void:
	for i: int in limit:
		_tick()
		if NewFoes.brain_for(arena, foe).phase == phase:
			return
	fail_test("never reached phase %d" % phase)


func _leaping() -> Fighter:
	var foe: Fighter = _foe(NewFoes.POUNCER)
	_until(foe, PouncerBrain.P_CROUCH)
	_until(foe, PouncerBrain.P_LEAP, 80)
	return foe


func _hauling() -> Fighter:
	var foe: Fighter = _foe(NewFoes.WINCH)
	_until(foe, WinchBrain.P_REEL)
	return foe


func test_a_roll_through_a_pounce_is_a_blow_that_crossed_rivet() -> void:
	var foe: Fighter = _leaping()
	var seen: int = 0
	var who: int = 0
	for i: int in 60:
		if SoulFoes.crossing(arena) != 0:
			seen += 1
			who = SoulFoes.crossing(arena)
		_tick()
	assert_gt(seen, 0, "the leap reached him on some tick")
	assert_lte(seen, 4, "and only around the contact, not for the whole flight")
	assert_eq(who, foe.id)
	assert_true(ghosts.answer.dodged(arena, false) == false, "no roll, no dodge")


func test_a_canister_landing_on_rivet_crosses_him_and_one_beside_him_does_not() -> void:
	var foe: Fighter = _foe(NewFoes.LOBBER)
	foe.pos = Vector2(-6.0, 0.0)
	_tick()
	var brain: LobberBrain = NewFoes.brain_for(arena, foe) as LobberBrain
	brain.shell_to = arena.rivet.pos
	brain.shell_lands = arena.tick + 1
	assert_eq(SoulFoes.crossing(arena), foe.id)
	assert_true(ghosts.answer.dodged(arena, true), "rolled at the landing: a perfect dodge")
	assert_eq(ghosts.answer.from_id, foe.id, "the lobber is the one to answer")
	brain.shell_to = arena.rivet.pos + Vector2(0.0, 9.0)
	assert_eq(SoulFoes.crossing(arena), 0)
	brain.shell_to = arena.rivet.pos
	brain.shell_lands = arena.tick + 30
	assert_eq(SoulFoes.crossing(arena), 0, "still in the air")
