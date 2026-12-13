extends GutTest
## n39 ghosts: defence pays the souls (SoulAnswer). A perfect parry or dodge refunds the
## cooling souls and the riding soul answers; a held or mashed guard and the gap pay nothing.

var stage: CollectCallStage
var arena: CombatArena
var squad: ArenaSquad
var pilot: StagePilot
var ghosts: GhostPilot
var answer: SoulAnswer
var guard: PlayerGuard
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
	ghosts = pilot.ghosts
	ghosts.deploy.dump.stage_now = stage
	answer = ghosts.answer
	guard = PlayerGuard.new()
	tuning = SoulsN39.shipped()


func _spawn(at: Vector2, hp: float = 1.0) -> Fighter:
	var foe: Fighter = squad.spawn_member(arena, at, &"contractor")
	foe.pos = at
	foe.max_hp = hp
	foe.hp = hp
	return foe


## `ticks` ticks of the guard held (or not); returns how many of them read as a perfect parry.
func _guard(held: bool, ticks: int, block_on: int = -1) -> int:
	var perfect: int = 0
	for i: int in ticks:
		guard.step(held, true)
		perfect += int(answer.parried(guard))
		if i == block_on:
			guard.strain(0.0, true)  # a turned contact (n39 rivet: Perfect counts it)
	return perfect


func test_a_round_met_inside_the_fresh_window_is_a_perfect_parry() -> void:
	assert_eq(_guard(false, tuning.answer_rearm_ticks), 0)
	var last: int = tuning.answer_window_ticks - 1
	assert_eq(_guard(true, tuning.answer_window_ticks + 2, last), 1, "the window's last tick")


func test_a_round_met_one_tick_after_the_window_is_only_a_block() -> void:
	assert_eq(_guard(false, tuning.answer_rearm_ticks), 0)
	var late: int = tuning.answer_window_ticks
	assert_eq(_guard(true, tuning.answer_window_ticks + 4, late), 0)


func test_a_held_guard_pays_once_at_most() -> void:
	assert_eq(_guard(false, tuning.answer_rearm_ticks), 0)
	assert_eq(_guard(true, 4, 1), 1)
	var more: int = 0
	for _i: int in 20:
		more += _guard(true, 6, 2)
	assert_eq(more, 0, "holding the guard up is blocking, not parrying")


func test_a_mashed_guard_never_opens_the_window() -> void:
	assert_eq(_guard(false, tuning.answer_rearm_ticks), 0)
	assert_eq(_guard(true, 3), 0)
	var perfect: int = 0
	for _i: int in 40:
		perfect += _guard(false, 4)
		perfect += _guard(true, 4, 1)
	assert_eq(perfect, 0, "four ticks down is never the rearm")


func test_a_round_through_the_rolling_body_is_one_perfect_dodge_per_roll() -> void:
	var cop: Fighter = _spawn(Vector2(8, 0))
	var s: Shot = Shot.new()
	s.from_rivet = false
	s.shooter_id = cop.id
	s.vel = Vector2.LEFT * 30.0
	s.pos = Vector2(0.2, 0.1)
	arena.shots.append(s)
	assert_false(answer.dodged(arena, false), "no roll, no dodge")
	assert_true(answer.dodged(arena, true))
	assert_eq(answer.from_id, cop.id, "the shooter is the one to answer")
	assert_false(answer.dodged(arena, true), "one per roll")
	assert_false(answer.dodged(arena, false))
	assert_true(answer.dodged(arena, true), "the next roll can pay again")


func test_a_round_that_misses_wide_or_is_rivets_own_is_no_dodge() -> void:
	var wide: Shot = Shot.new()
	wide.from_rivet = false
	wide.vel = Vector2.LEFT * 30.0
	wide.pos = Vector2(0.0, arena.rivet.radius_m + tuning.answer_graze_m + 0.3)
	var own: Shot = Shot.new()
	own.from_rivet = true
	own.vel = Vector2.RIGHT * 30.0
	own.pos = Vector2(0.1, 0.0)
	arena.shots.append(wide)
	arena.shots.append(own)
	assert_false(answer.dodged(arena, true))


func test_a_landing_blow_slipped_in_the_roll_is_a_perfect_dodge() -> void:
	var thug: Fighter = _spawn(Vector2(1.2, 0))
	thug.swing_left = 1
	assert_true(answer.dodged(arena, true))
	assert_eq(answer.from_id, thug.id)


func test_a_broken_guard_coming_back_does_not_open_the_window() -> void:
	assert_eq(_guard(false, tuning.answer_rearm_ticks), 0)
	guard.strain(1000.0, false)
	assert_true(guard.broken(), "the whole meter went: the guard is broken")
	var perfect: int = 0
	var raised: int = 0
	for _i: int in 900:
		guard.step(true, true)
		perfect += int(answer.parried(guard))
		if guard.up():
			raised += 1
			guard.strain(0.0, true)  # a turned contact (n39 rivet: Perfect counts it)
	assert_gt(raised, 0, "the held guard came back by itself")
	assert_eq(perfect, 0, "holding the button through a break is not a parry")
