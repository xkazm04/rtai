extends GutTest
## n39 ghosts: what a paid perfect defence does (SoulAnswer.pay): the refund, the riding
## soul's answer, the gap, the flag and the state.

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


func test_a_paid_defence_refunds_every_cooling_soul() -> void:
	ghosts.deploy.cooldowns[&"kerf"] = 400
	ghosts.deploy.cooldowns[&"ohm"] = tuning.answer_refund_ticks - 10
	answer.pay(ghosts, SoulAnswer.PARRY)
	assert_eq(ghosts.deploy.cooldowns[&"kerf"], 400 - tuning.answer_refund_ticks)
	assert_false(ghosts.deploy.cooldowns.has(&"ohm"), "a short cooldown is over")
	assert_eq(answer.refunded, 2 * tuning.answer_refund_ticks - 10)
	assert_eq(answer.paid, 1)
	assert_eq(answer.answers, 0, "nobody in reach: the refund is the whole pay")


func test_the_riding_soul_answers_the_nearest_attacker() -> void:
	var near: Fighter = _spawn(Vector2(3, 0))
	var far: Fighter = _spawn(Vector2(7, 0))
	ghosts.forms.selected = &"kerf"
	answer.pay(ghosts, SoulAnswer.PARRY)
	assert_false(near.alive(), "Kerf cuts him")
	assert_true(far.alive())
	assert_eq(answer.answers, 1)
	assert_false(answer.paid_held, "the street holds no boss: Rivet's paid ring is the one ring")
	assert_eq(answer.answer_kills, 1)
	assert_eq(answer.answer_form, &"kerf")
	assert_eq(answer.answer_to.size(), 1)


func test_the_soul_that_struck_last_is_the_one_riding() -> void:
	ghosts.forms.selected = &"kerf"
	ghosts.deploy.strike.release_form = &"dent"
	assert_eq(SoulAnswer.riding(ghosts), &"dent")
	var foe: Fighter = _spawn(Vector2(2, 0), 50.0)
	answer.pay(ghosts, SoulAnswer.DODGE)
	assert_gt(foe.pos.x, 3.0, "Dent shoves him off")
	assert_gt(squad.mind_for(foe).stun_until, arena.tick, "and he staggers")


func test_ohm_forks_and_tonnage_stamps_a_ring() -> void:
	var a: Fighter = _spawn(Vector2(4, 0), 50.0)
	var b: Fighter = _spawn(Vector2(5, 1), 50.0)
	ghosts.deploy.strike.release_form = &"ohm"
	answer.pay(ghosts, SoulAnswer.PARRY)
	assert_lt(a.hp, 50.0, "the attacker takes the bolt")
	assert_eq(b.hp, 50.0, "the fork does not wound")
	assert_gt(squad.mind_for(b).stun_until, arena.tick, "it holds the body beside him")
	assert_eq(answer.answer_to.size(), 2, "the view still draws the fork")
	var close: Fighter = _spawn(Vector2(1.5, 0), 50.0)
	ghosts.deploy.strike.release_form = &"tonnage"
	var second: SoulAnswer = SoulAnswer.new()
	second.pay(ghosts, SoulAnswer.PARRY)
	assert_lt(close.hp, 50.0)
	assert_gt(close.pos.x, 1.5, "thrown out of the ring")
	assert_almost_eq(a.hp, 50.0 - ghosts.deploy.strike.attacks.num(&"ohm", &"bolt_damage"), 0.001)


func test_a_second_perfect_inside_the_gap_is_not_paid() -> void:
	@warning_ignore("return_value_discarded")
	_spawn(Vector2(3, 0), 50.0)
	ghosts.deploy.cooldowns[&"kerf"] = 500
	var s: Shot = Shot.new()
	s.from_rivet = false
	s.vel = Vector2.LEFT * 30.0
	s.pos = Vector2(0.2, 0.0)
	arena.shots.append(s)
	stage.tick += 1
	pilot.motion.iframe_from = -1
	pilot.motion.iframe_to = -1
	answer.pay(ghosts, SoulAnswer.DODGE)
	answer.step(ghosts)
	assert_eq(answer.paid, 1)
	assert_eq(ghosts.deploy.cooldowns[&"kerf"], 500 - tuning.answer_refund_ticks, "one refund")


func test_flag_off_nothing_is_read_paid_or_hashed() -> void:
	SoulsN39.forced = 0
	_build()
	ghosts.deploy.cooldowns[&"kerf"] = 400
	for _i: int in 5:
		stage.tick += 1
		answer.step(ghosts)
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	answer.write_state(ghosts, out)
	assert_eq(out.get_size(), 0, "flag off: not a byte in the state")
	assert_eq(ghosts.deploy.cooldowns[&"kerf"], 400)
	assert_eq(answer.perfect_parries + answer.perfect_dodges, 0)


func test_the_pilot_steps_the_answer_and_hashes_it_with_the_flag_on() -> void:
	ghosts.deploy.cooldowns[&"kerf"] = 400
	var s: Shot = Shot.new()
	s.from_rivet = false
	s.vel = Vector2.LEFT * 30.0
	s.pos = Vector2(0.2, 0.0)
	arena.shots.append(s)
	pilot.motion.iframe_from = -1
	pilot.motion.iframe_to = -1
	stage.tick += 1
	pilot.drive(stage, TickInput.new(0))
	assert_eq(answer.perfect_dodges, 1, "GhostPilot.drive steps the answer")
	assert_lt(ghosts.deploy.cooldowns[&"kerf"], 400 - tuning.answer_refund_ticks + 1)
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	ghosts.write_state(out)
	var tag: String = "soul_answer".to_ascii_buffer().hex_encode()
	assert_true(out.data_array.hex_encode().contains(tag), "the answer is in the state")
