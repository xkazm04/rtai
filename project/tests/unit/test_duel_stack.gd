extends GutTest
## n39 unify: the one switch (DuelStack) and the per-boss owners of a tell (BossDuelRow).

const LANE: PackedStringArray = ["--boss-brain=on"]
const KRONK: PackedStringArray = ["--boss=kronk", "--duel-stack=on"]


func after_each() -> void:
	LaunchArgs.parse()


func _fight(id: StringName, flags: PackedStringArray) -> BossFight:
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(id)
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start()
	f.body.facing = Vector2.RIGHT
	return f


func _step(f: BossFight, at: Vector2) -> void:
	f.brain.feed(f, at)
	@warning_ignore("return_value_discarded")
	f.step(f.now() + 1, at, 0.4)


func test_the_flag_or_the_umbrella_asks_for_the_stack() -> void:
	assert_false(DuelStack.wanted([]))
	assert_true(DuelStack.wanted(["--duel-stack=on"]))
	assert_true(DuelStack.wanted(["--duel-stack"]))
	assert_false(DuelStack.wanted(["--duel-stack=off"]))
	assert_true(DuelStack.wanted(["--n39=on"]))
	assert_false(DuelStack.wanted(["--n39=off"]))
	assert_false(DuelStack.wanted(["--n39=on", "--duel-stack=off"]), "an explicit off wins")
	assert_false(DuelStack.wanted(["--duel-stack-x=on"]))


func test_the_stack_implies_the_boss_side_everywhere_and_rivets_side_in_the_arena() -> void:
	LaunchArgs.parse(["--duel-stack=on"])
	for flag: String in DuelStack.BOSS_SIDE:
		assert_true(LaunchArgs.on(flag), flag)
	for flag: String in DuelStack.RIVET_SIDE:
		assert_false(LaunchArgs.on(flag), "no boss arena: %s stays as it was" % flag)
	LaunchArgs.parse(["--n39=on", "--boss=king"])
	assert_true(DuelStack.on())
	for flag: String in DuelStack.BOSS_SIDE + DuelStack.RIVET_SIDE:
		assert_true(LaunchArgs.on(flag), flag)
	assert_false(BossTellView.zones_shown(), "the body tells: the floor zones are off")
	assert_true(DuelStack.rivet_side(["--boss=torque", "--duel-stack=on"]))
	assert_false(DuelStack.rivet_side(["--duel-stack=on"]))


func test_a_flag_named_on_the_command_line_keeps_its_value_and_off_is_the_base() -> void:
	LaunchArgs.parse(["--duel-stack=on", "--boss=king", "--boss-track=off", "--stance=off"])
	assert_false(LaunchArgs.on("--boss-track"))
	assert_false(LaunchArgs.on("--stance"))
	assert_true(LaunchArgs.on("--defence-pays"))
	LaunchArgs.parse(["--boss=king"])
	assert_false(DuelStack.on())
	for flag: String in DuelStack.BOSS_SIDE + DuelStack.RIVET_SIDE:
		assert_false(LaunchArgs.on(flag), flag)
	assert_null(BossDuelRow.of(&"king"), "no row is read with the stack off")


func test_every_duel_boss_has_one_owner_per_concern() -> void:
	var t: DataTable = DataTable.open(BossDuelRow.PATH, BossDuelRow.SCHEMA)
	var rows: Dictionary[StringName, BossDuelRow] = BossDuelRow.read(t)
	assert_true(t.ok(), ", ".join(t.errors()))
	for id: StringName in BossDefenceTable.IDS:
		var row: BossDuelRow = rows.get(id)
		assert_not_null(row, id)
		if row == null:
			continue
		assert_has([BossDuelRow.OWN, BossDuelRow.SHARED], row.windup, id)
		assert_has([BossDuelRow.OWN, BossDuelRow.SHARED], row.check, id)
		assert_has([BossDuelRow.OWN, BossDuelRow.SHARED], row.between, id)
		assert_has([BossDuelRow.OWN, BossDuelRow.OPENING], row.perfect, id)
		assert_has([BossDuelRow.OWN, BossDuelRow.BRACE], row.stream, id)
		assert_not_null(BossTrackRow.shipped(id), "%s has a tracking row" % id)


func test_track_alone_owns_everything_as_before() -> void:
	var f: BossFight = _fight(&"king", ["--boss-brain=on", "--boss-track=on"])
	assert_null(f.track.duel)
	assert_true(f.track.owns_windup())
	assert_true(f.track.owns_between())


## The lane's tuned aim and lock are the boss's own: the same tell, tick for tick, as without
## the shared tracker (BossFight.locked is his own lock again).
func test_a_boss_that_owns_its_tell_winds_up_exactly_as_in_its_lane() -> void:
	var cases: Dictionary[StringName, StringName] = {
		&"king": &"press_jab",
		&"servo": &"rotor_swipe",
		&"torque": &"lunge",
		&"kronk": &"claw_jab",
		&"krump": &"sabre_cut",
	}
	for id: StringName in cases:
		if BossDuelRow.shipped(id).windup != BossDuelRow.OWN:
			continue
		var lane: Array[Vector3] = _tell(_fight(id, LANE), cases[id])
		var f: BossFight = _fight(id, ["--boss=%s" % id, "--duel-stack=on"])
		assert_false(f.track.owns_windup(), id)
		var far: BossAttack = f.spec.attacks[cases[id]]
		assert_eq(BossTrackCheck.fits(f, far, far.max_m), far.fits(far.max_m), "his lane's picks")
		var stack: Array[Vector3] = _tell(f, cases[id])
		assert_eq(stack, lane, "%s %s" % [id, cases[id]])


## The two tests the n38 merge left pending (test_boss_track.gd): they hold once Kronk's crane
## (KronkPress) is the one owner of his slam ring.
func test_crane_respects_the_actual_boom_length() -> void:
	var f: BossFight = _fight(&"kronk", KRONK)
	var crane: KronkMoves = f.moves as KronkMoves
	var w: KronkTuning = crane.tuning
	assert_false(f.track.owns_windup(), "the crane, not the shared tracker, owns his tell")
	var at: Vector2 = Vector2.RIGHT * (w.reach_max_m + 1.0)
	f.begin(f.spec.attacks[&"magnet_slam"], at)
	_step(f, at)
	assert_almost_eq(f.origin.distance_to(f.body.pos), w.reach_max_m, 0.001)
	var first: float = f.origin.x
	var ticks: int = 0
	while f.state == BossFight.State.WINDUP and f.t < crane.press.lock_t:
		_step(f, Vector2.RIGHT * 1.0)
		ticks += 1
		var reach: float = f.origin.distance_to(f.body.pos)
		assert_between(reach, w.reach_min_m - 0.001, w.reach_max_m + 0.001)
	assert_gt(ticks, 3, "the ring follows before it locks")
	assert_lt(f.origin.x, first, "it came after Rivet")
	var spot: Vector2 = f.origin
	_step(f, Vector2.RIGHT * 9.0)
	assert_eq(f.origin, spot, "one owner: nothing moves the ring after the crane locks it")


func test_aborted_slam_cannot_leave_a_stuck_magnet() -> void:
	var f: BossFight = _fight(&"kronk", KRONK)
	var crane: KronkMoves = f.moves as KronkMoves
	watch_signals(f)
	f.begin(f.spec.attacks[&"magnet_slam"], Vector2.RIGHT * 6.0)
	for i: int in 8:
		if f.state != BossFight.State.WINDUP:
			break
		_step(f, Vector2.RIGHT * 30.0)
	assert_eq(f.state, BossFight.State.IDLE, "his own crane drops the slam (no shared CHECK)")
	assert_eq(crane.press.cancels, 1)
	_step(f, Vector2.RIGHT * 30.0)
	assert_false(crane.magnet.stuck)
	assert_signal_not_emitted(f, "attack_active")


## aim angle, origin distance and the lock, each tick of a tell at a Rivet who walks a curve.
func _tell(f: BossFight, id: StringName) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var at: Vector2 = Vector2(3.0, 0.0)
	f.brain.feed(f, at)
	f.begin(f.spec.attacks[id], at)
	while f.state == BossFight.State.WINDUP and out.size() < 200:
		at = at.rotated(0.02)
		_step(f, at)
		if f.state != BossFight.State.WINDUP:
			break
		var aim: float = snappedf(f.aim.angle(), 0.0001)
		out.append(Vector3(aim, snappedf(f.origin.length(), 0.001), float(f.locked)))
	return out


func test_the_umbrella_alone_turns_the_stance_book_on_in_the_street_too() -> void:
	LaunchArgs.parse(["--n39=on"])
	assert_true(LaunchArgs.on("--stance"), "the street gets timed parries, breaks and finishers")
	assert_false(LaunchArgs.on("--duel-kit"), "the duel kit stays the arena's")
	assert_not_null(Duel.from_flags().stance, "every CombatArena (gauntlet, quest 1) has the book")
	LaunchArgs.parse(["--n39=on", "--stance=off"])
	assert_false(LaunchArgs.on("--stance"), "an explicit off wins")
	LaunchArgs.parse(["--n39=on", "--duel-stack=off"])
	assert_true(LaunchArgs.on("--stance"), "the umbrella's own, with or without the stack")
	assert_false(DuelStack.on())
	for args: PackedStringArray in [[], ["--n39=off"], ["--duel-stack=on"]]:
		LaunchArgs.parse(args)
		assert_false(LaunchArgs.on("--stance"), "no umbrella: %s" % [args])
		var base: Duel = Duel.from_flags()
		assert_true(base == null or base.stance == null, "the base street: %s" % [args])
