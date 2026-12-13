extends GutTest
## n39 bossart (--boss-poses): Servo strikes his tell in the first 0.2 s and holds it, the vault
## has a tell of its own (pads back and out, a crouch), and the rack wings sweep with the blow.
## Off, ServoStrike is the n38 one.

const RIVET_R: float = 0.6


func after_each() -> void:
	BossPoseFlag.forced = -1


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(0)
	f.body.facing = Vector2.LEFT
	return f


## `id`'s tell run `ticks` ticks on a Rivet 3 m ahead.
func _told(id: StringName, ticks: int) -> BossFight:
	var f: BossFight = _servo()
	var a: BossAttack = f.spec.attacks[id]
	var at: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	f.begin(a, at)
	f.locked = a.lead > 0
	for i: int in ticks:
		@warning_ignore("return_value_discarded")
		f.step(1 + i, at, RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP)
	return f


func _pad(f: BossFight, s: float) -> Vector2:
	var fwd: Vector2 = f.body.facing
	return ServoStrike.reach(f, s, fwd, fwd.orthogonal())


func test_the_tell_is_struck_by_tick_twelve_and_held() -> void:
	BossPoseFlag.forced = 1
	var early: BossFight = _told(&"rotor_dash_lead", ServoStrike.SNAP_TICKS)
	var late: BossFight = _told(&"rotor_dash_lead", early.attack.windup - 1)
	assert_almost_eq(_pad(early, 1.0).length(), _pad(late, 1.0).length(), 0.001, "held")
	assert_almost_eq(_pad(early, 1.0).length(), ServoStrike.DASH_IN_M, 0.001, "the whole tuck")
	BossPoseFlag.forced = 0
	var slow: BossFight = _told(&"rotor_dash_lead", ServoStrike.SNAP_TICKS)
	assert_lt(_pad(slow, 1.0).length(), ServoStrike.DASH_IN_M * 0.6, "n38: still growing")


func test_the_vault_swings_its_pads_back_and_the_dash_tucks_them() -> void:
	BossPoseFlag.forced = 1
	var vault: BossFight = _told(&"rotor_vault", ServoStrike.SNAP_TICKS)
	var dash: BossFight = _told(&"rotor_dash_lead", ServoStrike.SNAP_TICKS)
	var fwd: Vector2 = vault.body.facing
	var side: Vector2 = fwd.orthogonal()
	assert_lt(_pad(vault, 1.0).dot(fwd), -1.0, "the vault's pads go back")
	assert_gt(_pad(vault, 1.0).dot(side), 0.0, "and out")
	assert_almost_eq(_pad(dash, 1.0).dot(fwd), 0.0, 0.001, "the dash's stay level")
	assert_lt(_pad(dash, 1.0).dot(side), 0.0, "and come in")
	assert_lt(ServoStrike.lean(vault, 1.0), 0.0, "he crouches back to jump")
	assert_gt(ServoStrike.lean(dash, 1.0), 0.0, "he leans into the lane")


func test_the_wings_sweep_with_the_blow() -> void:
	BossPoseFlag.forced = 1
	var dash: BossFight = _told(&"rotor_dash_lead", ServoStrike.SNAP_TICKS)
	assert_gt(ServoStrike.sweep(dash, 1.0), 0.5, "both wings swept back like a dart")
	assert_eq(ServoStrike.sweep(dash, -1.0), ServoStrike.sweep(dash, 1.0))
	var vault: BossFight = _told(&"rotor_vault", ServoStrike.SNAP_TICKS)
	assert_lt(ServoStrike.sweep(vault, 1.0), -0.3, "cocked forward before the jump")
	var swipe: BossFight = _told(&"rotor_swipe", ServoStrike.SNAP_TICKS)
	assert_gt(ServoStrike.sweep(swipe, 1.0), 0.3, "the swipe's own wing goes back with its pad")
	assert_eq(ServoStrike.sweep(swipe, -1.0), 0.0, "the other wing stays")
	var spin: BossFight = _told(&"rotor_spin", ServoStrike.SNAP_TICKS)
	assert_gt(ServoStrike.sweep(spin, 1.0), 0.3, "the spin winds them like a pinwheel")
	assert_eq(ServoStrike.sweep(spin, -1.0), -ServoStrike.sweep(spin, 1.0))
	var idle: BossFight = _servo()
	assert_eq(ServoStrike.sweep(idle, 1.0), 0.0, "between blows the wings are square")


func test_a_drone_call_opens_the_racks() -> void:
	BossPoseFlag.forced = 1
	var summon: BossFight = _told(&"swarm_call", ServoStrike.SNAP_TICKS)
	var side: Vector2 = summon.body.facing.orthogonal()
	assert_almost_eq(ServoStrike.sweep(summon, 1.0), 0.3, 0.001, "both wings ease back")
	assert_eq(ServoStrike.sweep(summon, -1.0), ServoStrike.sweep(summon, 1.0))
	var out: float = ServoWingPose.CALL_PADS[&"swarm_call"].x
	assert_almost_eq(_pad(summon, 1.0).dot(side), out, 0.001, "pads wide")
	assert_almost_eq(_pad(summon, -1.0).dot(side), -out, 0.001)
	BossPoseFlag.forced = 0
	var plain: BossFight = _told(&"swarm_call", ServoStrike.SNAP_TICKS)
	assert_eq(_pad(plain, 1.0), Vector2.ZERO, "off: a call never moved a pad")


func test_each_drone_call_has_its_own_look() -> void:
	BossPoseFlag.forced = 1
	var seen: Array[Array] = []
	for id: StringName in ServoWingPose.CALL_WINGS:
		var f: BossFight = _told(id, ServoStrike.SNAP_TICKS)
		var fwd: Vector2 = f.body.facing
		var look: Array = [
			snappedf(ServoStrike.sweep(f, -1.0), 0.01),
			snappedf(ServoStrike.sweep(f, 1.0), 0.01),
			snappedf(_pad(f, 1.0).dot(fwd), 0.01),
			snappedf(_pad(f, 1.0).dot(fwd.orthogonal()), 0.01),
		]
		assert_false(seen.has(look), "%s shares its pose with another call" % id)
		seen.append(look)
	var carpet: BossFight = _told(&"carpet_call", ServoStrike.SNAP_TICKS)
	assert_gt(ServoStrike.sweep(carpet, -1.0), 0.5, "the carpet run banks: his left wing far back")
	assert_lt(ServoStrike.sweep(carpet, 1.0), -0.3, "and his right cocked forward")
	var ahead: Vector2 = carpet.body.facing
	assert_gt(_pad(carpet, 1.0).dot(ahead), 0.5, "the right pad out along the run")
	assert_lt(_pad(carpet, -1.0).dot(ahead), -0.5, "the left pulled in behind")
	var dive: BossFight = _told(&"dive_call", ServoStrike.SNAP_TICKS)
	assert_lt(ServoStrike.sweep(dive, 1.0), -0.5, "the dive: both wings forward, a pincer")
	assert_eq(ServoStrike.sweep(dive, -1.0), ServoStrike.sweep(dive, 1.0))
	var spit: BossFight = _told(&"rack_spit", ServoStrike.SNAP_TICKS)
	assert_gt(ServoStrike.sweep(spit, 1.0), 0.8, "the spit: folded back into a barrel")
	assert_gt(_pad(spit, 1.0).dot(spit.body.facing), 1.0, "the pads out ahead, side by side")


func test_off_the_wings_never_move() -> void:
	BossPoseFlag.forced = 0
	var dash: BossFight = _told(&"rotor_dash_lead", ServoStrike.SNAP_TICKS)
	assert_eq(ServoStrike.sweep(dash, 1.0), 0.0)
	var vault: BossFight = _told(&"rotor_vault", ServoStrike.SNAP_TICKS)
	assert_almost_eq(_pad(vault, 1.0).dot(vault.body.facing), 0.0, 0.001, "the n38 tuck")


func test_a_perfect_parry_slaps_both_wings_back() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _told(&"rotor_swipe", 3)
	var wings: ServoWings = ServoWings.new()
	wings.fight = f
	assert_eq(wings._turn(f.body.facing, -1.0), 0.0, "the swipe's other wing stays square")
	wings.stance = BossStance.new()
	wings.stance.parry_tick = f.now()
	var left: float = wings._turn(f.body.facing, -1.0)
	assert_almost_eq(absf(left), ServoWings.PARRY_FLOP, 0.001, "slapped back at the parry")
	wings.stance.parry_tick = f.now() - BossHurt.PARRY_TICKS
	assert_eq(wings._turn(f.body.facing, -1.0), 0.0, "home again")
	BossPoseFlag.forced = 0
	wings.stance.parry_tick = f.now()
	assert_eq(wings._turn(f.body.facing, -1.0), 0.0, "off: the n38 wings never move")
