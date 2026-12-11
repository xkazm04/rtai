extends GutTest
## Servo's duel in motion (--boss-brain; ServoDuel): he closes in where he used to back off, a
## swipe lunges after a Rivet who backs away, the spin answers a blade chain and waits out a roll
## in place, and the swarm call leads its mark.

const RIVET_R: float = 0.6

var _duel: ServoDuel = ServoDuel.shipped()


## Servo with the duel applied and a brain, as BossHook builds him under --boss-brain.
func _servo(seed_v: int, phase: int = 0) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(seed_v)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(phase)
	return f


func _steps(f: BossFight, from: int, ticks: int, at: Vector2) -> float:
	var taken: float = 0.0
	for i: int in ticks:
		taken += f.step(from + i, at, RIVET_R)
	return taken


func test_he_closes_in_and_strikes_where_he_used_to_back_off() -> void:
	var f: BossFight = _servo(4)
	var at: Vector2 = f.body.pos + Vector2(-14.0, 0.0)
	var seen: Array[StringName] = []
	@warning_ignore("return_value_discarded")
	f.attack_windup.connect(func(a: StringName) -> void: seen.append(a))
	var closest: float = INF
	for i: int in 300:
		@warning_ignore("return_value_discarded")
		f.step(i, at, RIVET_R)
		closest = minf(closest, f.body.pos.distance_to(at))
	gut.p("5 s on a standing Rivet at 14 m: closest %.1f m, tells %s" % [closest, seen])
	assert_lt(closest, ServoMoves.KEEP_M - ServoMoves.BAND_M, "inside the band he used to hold")
	var blows: int = 0
	for id: StringName in seen:
		blows += 1 if ServoDuel.call_of(id) == &"" else 0
	assert_gt(blows, 0, "a blow of his own body, not only the swarm")


func test_a_blade_chain_is_answered_with_the_spin() -> void:
	var f: BossFight = _servo(4)
	var m: ServoMoves = f.moves as ServoMoves
	var at: Vector2 = f.body.pos + Vector2(-(f.body.radius_m + 1.0), 0.0)
	f.ready_at[&"rotor_swipe"] = 100000  # nothing else may start
	f.ready_at[&"rotor_backhand"] = 100000
	@warning_ignore("return_value_discarded")
	f.step(0, at, RIVET_R)
	assert_eq(f.state, BossFight.State.IDLE, "the gap is not over")
	@warning_ignore("return_value_discarded")
	f.hurt(_duel.shove_hp + 1.0)
	@warning_ignore("return_value_discarded")
	f.step(1, at, RIVET_R)
	assert_eq(f.state, BossFight.State.WINDUP)
	assert_eq(f.attack.id, _duel.shove_attack, "the spin, before the gap is over")
	assert_eq(m.duel.shoves, 1)
	var told: int = m.telemetry()["shoves"]
	assert_eq(told, 1)


func test_a_far_hit_is_no_shove() -> void:
	var f: BossFight = _servo(4)
	var at: Vector2 = f.body.pos + Vector2(-(_duel.shove_within_m + 2.0), 0.0)
	@warning_ignore("return_value_discarded")
	f.step(0, at, RIVET_R)
	@warning_ignore("return_value_discarded")
	f.hurt(_duel.shove_hp * 3.0)
	@warning_ignore("return_value_discarded")
	f.step(1, at, RIVET_R)
	assert_eq((f.moves as ServoMoves).duel.shoves, 0, "gunfire from range is not a blade chain")


func test_the_swarm_call_leads_the_mark_and_launches() -> void:
	var f: BossFight = _servo(4)
	var m: ServoMoves = f.moves as ServoMoves
	var call: BossAttack = f.spec.attacks[&"swarm_call"]
	var at: Vector2 = f.body.pos + Vector2(-16.0, 0.0)
	var vel: Vector2 = Vector2(0.0, 6.0)
	f.brain.seen.vel = vel
	f.begin(call, at + vel * (call.lead * SimClock.TICK_DT))
	f.locked = true
	@warning_ignore("return_value_discarded")
	_steps(f, 1, call.windup + 2, at)
	assert_almost_eq(m.mark, at + vel * (call.lead * SimClock.TICK_DT), Vector2(0.01, 0.01))
	assert_gt(m.swarm.alive(), 0, "the wave is up")
	assert_eq(m.marks_made, 1)


func test_a_swipe_lunges_after_a_rivet_who_backs_off() -> void:
	var f: BossFight = _servo(4)
	var swipe: BossAttack = f.spec.attacks[&"rotor_swipe"]
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-(_duel.lunge_standoff_m + 2.0), 0.0)
	f.body.facing = Vector2.LEFT  # he faces Rivet: a blow only starts inside his face cone
	f.begin(swipe, at)
	f.locked = true
	@warning_ignore("return_value_discarded")
	_steps(f, 1, swipe.windup - 1, at)
	assert_almost_eq(from.distance_to(f.body.pos), 2.0, 0.05, "he slid to his standoff")
	assert_almost_eq(f.origin, f.body.pos, Vector2(0.05, 0.05), "the cone is where he stands")
	assert_almost_eq(f.aim, Vector2.LEFT, Vector2(0.01, 0.01), "the aim never turned")
	var most: float = _duel.lunge[&"rotor_swipe"]
	assert_lte(most / (swipe.windup * SimClock.TICK_DT), swipe_fastest(), "a told slide")


## The fastest a lunge may carry him: Rivet's sprint (a sprint straight back still outruns it).
func swipe_fastest() -> float:
	return PlayerMotion.shipped().sprint_mps


func test_no_lunge_on_a_rivet_in_reach() -> void:
	var f: BossFight = _servo(4)
	var swipe: BossAttack = f.spec.attacks[&"rotor_swipe"]
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-(_duel.lunge_standoff_m - 0.5), 0.0)
	f.begin(swipe, at)
	f.locked = true
	@warning_ignore("return_value_discarded")
	_steps(f, 1, swipe.windup - 1, at)
	assert_almost_eq(f.body.pos, from, Vector2(0.001, 0.001), "he stands and swings")


## n37: close in he no longer stands: he steps at a walk (ServoFootwork), in blade reach, facing.
func test_close_in_he_steps_at_a_walk_and_turns() -> void:
	var f: BossFight = _servo(4)
	var from: Vector2 = f.body.pos
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000  # no attack: only the movement
	var at: Vector2 = from + Vector2(0.0, _duel.stand_m - 0.5)
	@warning_ignore("return_value_discarded")
	_steps(f, 0, 60, at)
	var moved: float = f.body.pos.distance_to(from)
	assert_between(moved, 0.3, _duel.footwork.mps, "a second of footwork, never past a walk")
	assert_lt(f.body.pos.distance_to(at), _duel.stand_m, "still in blade reach")
	var to: Vector2 = (at - f.body.pos).normalized()
	assert_gt(f.body.facing.dot(to), 0.9, "he faces Rivet")
	@warning_ignore("return_value_discarded")
	_steps(f, 60, 60, from + Vector2(0.0, _duel.stand_m + 3.0))
	assert_gt(f.body.pos.distance_to(from), 1.0, "further out he comes in")


func test_the_spin_waits_out_a_roll_in_place() -> void:
	var f: BossFight = _servo(4)
	var spin: BossAttack = f.spec.attacks[&"rotor_spin"]
	var at: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	f.begin(spin, at)
	@warning_ignore("return_value_discarded")
	_steps(f, 1, spin.windup, at)
	assert_eq(f.state, BossFight.State.ACTIVE)
	var rolling: float = 0.0
	for i: int in 10:
		rolling += f.step(100 + i, at, 0.6, false)  # the roll's i-frames
	assert_eq(rolling, 0.0, "no hit to roll through")
	assert_eq(f.step(110, at, 0.6, true), spin.damage, "still in the ring when it ends: it lands")
	var roll_ticks: int = PlayerMotion.shipped().roll_ticks
	assert_gt(spin.active, roll_ticks - 5, "the window outlasts most of a roll")


## n37: degrees between his facing and Rivet after `ticks` of a dash begun side-on to him.
func _side_on_dash(air_dps: float, ticks: int) -> float:
	var f: BossFight = _servo(4)
	(f.moves as ServoMoves).duel.air_turn_dps = air_dps
	for id: StringName in f.spec.attacks:
		f.ready_at[id] = 100000  # no attack: only the movement
	var at: Vector2 = f.body.pos + Vector2(-25.0, 0.0)
	f.body.facing = Vector2.UP
	@warning_ignore("return_value_discarded")
	_steps(f, 0, ticks, at)
	assert_true(f.brain.mover.lunging(), "he is in his gap-closing dash")
	return rad_to_deg(absf(f.body.facing.angle_to((at - f.body.pos).normalized())))


func test_in_the_air_he_banks_round_to_face_his_dash() -> void:
	var turn: float = BossAttack.opt(BossSpec.shipped(&"servo").brain, "turn_dps", 0.0)
	assert_eq(_duel.air_turn_dps, 420.0)
	assert_almost_eq(_side_on_dash(0.0, 12), 90.0 - turn * 12.0 / 60.0, 0.5, "the standing turn")
	var left: float = 90.0 - (turn + _duel.air_turn_dps) * 6.0 / 60.0
	assert_almost_eq(_side_on_dash(_duel.air_turn_dps, 6), left, 0.5, "550 degrees a second")
	assert_almost_eq(_side_on_dash(_duel.air_turn_dps, 12), 0.0, 0.5, "square to it in 0.2 s")
