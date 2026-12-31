extends GutTest
## n45 hit-felt: which hits on Rivet push the camera and which cost him oil (HitFelt). A round is a
## nick, a boss's blow a real one, fire never shakes.

const ROUND: float = 0.012
const BLOW: float = 0.26


func test_a_blow_always_pushes_and_a_stream_of_rounds_rests() -> void:
	assert_true(HitFelt.pushes(ROUND, &"pistol", 100, 100 - HitFelt.LIGHT_REST_TICKS))
	assert_false(
		HitFelt.pushes(ROUND, &"pistol", 100, 99), "a round a tick later is not a new push"
	)
	assert_true(HitFelt.pushes(BLOW, &"boss_airstrike", 100, 99), "a hard blow never waits")


func test_fire_never_pushes() -> void:
	var pushed: int = 0
	for t: int in 120:
		pushed += int(HitFelt.pushes(ROUND, &"burn", t, -100))
	assert_eq(pushed, 0, "two seconds of burning leave the camera still")


func test_only_a_hard_blow_costs_oil() -> void:
	assert_false(HitFelt.spills(ROUND, &"pistol"))
	assert_true(HitFelt.spills(BLOW, &"boss_airstrike"))
	assert_true(HitFelt.spills(HitFelt.HARD_SHARE, &"pounce"), "the edge counts")
	assert_false(HitFelt.spills(BLOW, HitFelt.TAZER), "player_hit already spilled it")


func test_nothing_is_mounted_with_the_flag_off() -> void:
	assert_false(LaunchArgs.on(HitFelt.FLAG), "off by default")
	var host: Node = autofree(Node.new())
	assert_null(HitFelt.attach(host, _arena(), null, func() -> FeelCam: return null))
	assert_eq(host.get_child_count(), 0)


func test_a_boss_blow_tints_pushes_and_sends_no_player_hit() -> void:
	var arena: CombatArena = _arena()
	arena.tick = 50
	var cam: FeelCam = FeelCam.attach(arena, null)
	var felt: HitFelt = autofree(HitFelt.make(arena, null, func() -> FeelCam: return cam))
	felt.settings = PlayerSettings.new()
	watch_signals(Events)
	var foe: Fighter = Fighter.make(Fighter.Kind.GUARD, 9, Vector2.ONE, 1.0)
	arena.damaged.emit(foe, 1.0, &"claw", foe.pos, 1.0)
	assert_eq(cam.kicks, 0, "a foe's hurt is not his")
	arena.damaged.emit(arena.rivet, arena.rivet.max_hp * BLOW, &"boss_airstrike", Vector2.ZERO, 1.0)
	assert_eq(cam.kicks, 1)
	assert_eq(felt.tone.hit_tick, 50)
	assert_signal_not_emitted(Events, "player_hit", "quests count that one")


func test_the_players_settings_count() -> void:
	var arena: CombatArena = _arena()
	arena.tick = 50
	var cam: FeelCam = FeelCam.attach(arena, null)
	var felt: HitFelt = autofree(HitFelt.make(arena, null, func() -> FeelCam: return cam))
	felt.settings = PlayerSettings.new()
	cam.reduced_motion = true
	arena.damaged.emit(arena.rivet, 20.0, &"boss_airstrike", Vector2.ZERO, 1.0)
	assert_eq(cam.kicks, 0, "reduced motion: no push")
	assert_eq(felt.tone.hit_tick, 50, "the edge is not motion")
	felt.settings.hit_reaction = false
	cam.reduced_motion = false
	arena.tick = 90
	arena.damaged.emit(arena.rivet, 20.0, &"boss_airstrike", Vector2.ZERO, 1.0)
	assert_eq(cam.kicks, 0, "hit reaction off: neither")
	assert_eq(felt.tone.hit_tick, 50)


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(7).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), Events, rng)
