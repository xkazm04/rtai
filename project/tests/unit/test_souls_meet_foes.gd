extends GutTest
## n39 ghosts, round 2: what a soul's strike does to the three new street kinds (the foes lane)
## in the middle of their attacks: a pouncer in the air, a winch hauling Rivet on its cable.
## The kinds are machines: they never fear a soul.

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


func test_kerfs_cut_takes_a_pouncer_out_of_the_air() -> void:
	var foe: Fighter = _leaping()
	var hp: float = arena.rivet.hp
	var struck: PackedVector2Array = strikes.strike(ghosts, &"kerf", foe, tuning)
	assert_eq(struck.size(), 1)
	assert_false(foe.alive(), "4 robot damage on a 4 hp pouncer")
	for i: int in 60:
		_tick()
	assert_eq(arena.rivet.hp, hp, "a dead pouncer's leap never lands")


func test_dents_shove_stops_a_leap_where_it_is() -> void:
	var foe: Fighter = _leaping()
	var hp: float = arena.rivet.hp
	@warning_ignore("return_value_discarded")
	strikes.strike(ghosts, &"dent", foe, tuning)
	assert_true(foe.alive())
	var row: GhostAttacks.DeployRow = ghosts.deploy.strike.attacks.deploy[&"dent"]
	for i: int in row.stagger_ticks + 2:
		_tick()
	assert_eq(arena.rivet.hp, hp, "the shoved pouncer never landed its leap")
	assert_false(NewFoes.brain_for(arena, foe).attacking(), "the held step cancelled the leap")


func test_tonnages_stamp_stops_a_pouncer_that_reached_him() -> void:
	var foe: Fighter = _leaping()
	foe.pos = arena.rivet.pos + Vector2(-2.0, 0.0)
	var hp: float = arena.rivet.hp
	var struck: PackedVector2Array = strikes.strike(ghosts, &"tonnage", foe, tuning)
	assert_eq(struck.size(), 1, "the pouncer is inside the stamp's ring")
	assert_false(NewFoes.brain_for(arena, foe).attacking(), "out of its leap on the stamp's tick")
	for i: int in tuning.answer_ring_stagger_ticks:
		_tick()
	assert_eq(arena.rivet.hp, hp)


func test_any_souls_hit_cuts_the_winchs_cable() -> void:
	for form: StringName in [&"kerf", &"ohm", &"dent"]:
		before_each()
		var foe: Fighter = _hauling()
		var brain: WinchBrain = NewFoes.brain_for(arena, foe) as WinchBrain
		assert_true(brain.latched, "Rivet is on the cable")
		@warning_ignore("return_value_discarded")
		strikes.strike(ghosts, form, foe, tuning)
		var at: Vector2 = arena.rivet.pos
		for i: int in 3:
			_tick()
		assert_false(brain.latched, "%s cut the cable" % form)
		assert_eq(arena.rivet.pos, at, "%s: Rivet is no longer hauled" % form)


func test_a_leap_parried_in_the_first_ticks_of_the_guard_is_a_perfect_parry_for_the_souls() -> void:
	# The stance's parry takes a blow before the guard counts a block; the night's one
	# definition (Perfect, the rivet lane) still sees it, and SoulAnswer asks that.
	assert_eq(_parried_leaps(2), 1, "the guard came up two ticks before the leap landed")
	before_each()
	assert_eq(_parried_leaps(30), 0, "a guard held up early blocks the blow, not perfectly")
	assert_gt(arena.guard.melee_blocks, 0)


## A pouncer's leap met by a guard raised `lead` ticks before contact (--stance on): how many
## perfect parries SoulAnswer read.
func _parried_leaps(lead: int) -> int:
	arena.duel = Duel.make(true, false)
	DuelParry.arm(arena, arena.guard)
	var row: NewFoeTable.Row = NewFoeTable.shipped().row(NewFoes.POUNCER)
	var step_m: float = row.num("leap_mps") * SimClock.TICK_DT
	var reach: float = row.num("contact_m") + arena.rivet.radius_m + step_m * lead
	var foe: Fighter = _leaping()
	var seen: int = 0
	for i: int in 80:
		now += 1
		stage.tick = now
		arena.guard.step(foe.pos.distance_to(arena.rivet.pos) <= reach, true)
		arena.step(now)
		seen += int(ghosts.answer.parried(arena.guard))
	return seen


func test_ohms_fork_holds_a_winch_beside_the_body_he_strikes() -> void:
	var foe: Fighter = _hauling()
	var brain: WinchBrain = NewFoes.brain_for(arena, foe) as WinchBrain
	var cop: Fighter = squad.spawn_member(arena, foe.pos + Vector2(0, 1.5), &"contractor")
	cop.pos = foe.pos + Vector2(0, 1.5)
	@warning_ignore("return_value_discarded")
	strikes.strike(ghosts, &"ohm", cop, tuning)
	for i: int in 3:
		_tick()
	assert_false(brain.latched, "a shorted winch lets its cable go")


func test_the_new_kinds_do_not_run_from_a_soul() -> void:
	var foe: Fighter = _foe(NewFoes.POUNCER)
	var cop: Fighter = squad.spawn_member(arena, Vector2(1, 0), &"contractor")
	cop.pos = Vector2(1, 0)
	var dread: SoulDread = ghosts.deploy.dump.dread
	dread.watch(arena)
	arena.damage(cop, 99.0, arena.rivet.id, &"deploy_kerf", KerfStage.KILL_KIND)
	var none: Array[Fighter] = []
	dread.react(ghosts.deploy, cop.pos, none)
	assert_ne(squad.mind_for(foe).agent.state, EnemyAgent.State.PANIC)
