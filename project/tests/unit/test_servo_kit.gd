extends GutTest
## n37: Servo's wider kit (--boss-brain; ServoKit, servo.json duel.kit): the pad slam is told on a
## ring ahead of him, the vault lands him past Rivet turned round, the break-off flies him back
## into a chain, the rack spit sends two dive drones, the thrust is a narrow lane.

const RIVET_R: float = 0.6


func _servo(seed_v: int, phase: int = 0) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(seed_v)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), spec.arena.boss_at)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	m.duel.answer.track = ServoTrack.new()  # n38: the tracked tells are test_servo_track's
	f.brain = BossBrain.new(f, reg.stream(spec.rng))
	f.start(phase)
	f.body.facing = Vector2.LEFT
	return f


## Begins `id` on a Rivet at `at` and runs its tell; returns the hp Rivet at `stand` then takes.
func _throw(f: BossFight, id: StringName, at: Vector2, stand: Vector2) -> float:
	var a: BossAttack = f.spec.attacks[id]
	f.begin(a, at)
	var taken: float = 0.0
	for i: int in a.windup + a.active + 1:
		taken += f.step(1 + i, at if i < a.windup - 1 else stand, RIVET_R)
	return taken


func test_the_kit_loads() -> void:
	var kit: ServoKit = ServoDuel.shipped().kit
	assert_eq(kit.kind(&"pad_slam"), ServoKit.REACH)
	assert_eq(kit.kind(&"rotor_vault"), ServoKit.VAULT)
	assert_eq(kit.kind(&"rotor_backstep"), ServoKit.BACK)
	assert_eq(kit.kind(&"rotor_swipe"), &"")
	assert_eq(kit.spit_drones, 2)
	assert_eq(ServoKit.from_row({}).kinds.size(), 0, "no kit block: the fight as before")


func test_every_phase_has_the_new_questions() -> void:
	var spec: BossSpec = _servo(3).spec
	for p: BossSpec.Phase in spec.phases:
		for id: StringName in [&"rotor_lance", &"pad_slam", &"rotor_vault"]:
			assert_true(p.attacks.has(id), "%s in %s" % [id, p.id])
	assert_false(
		spec.phases[0].attacks.has(&"rotor_backstep"), "the break-off comes with rush hour"
	)
	assert_true(spec.phases[1].attacks.has(&"rack_spit"))


func test_the_slam_lands_on_a_ring_ahead_and_he_stays() -> void:
	var f: BossFight = _servo(4)
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-3.6, 0.0)
	assert_eq(
		_throw(f, &"pad_slam", at, at), f.spec.attacks[&"pad_slam"].damage, "22 where he stood"
	)
	assert_almost_eq(f.origin, at, Vector2(0.01, 0.01), "the ring is set on Rivet")
	assert_almost_eq(f.body.pos, from, Vector2(0.001, 0.001), "Servo does not move")


func test_the_slam_ring_is_never_under_him_nor_past_his_reach() -> void:
	var f: BossFight = _servo(4)
	var from: Vector2 = f.body.pos
	var hug: Vector2 = from + Vector2(-1.9, 0.0)
	assert_gt(_throw(f, &"pad_slam", hug, hug), 0.0, "a Rivet at his chest is in it")
	assert_almost_eq(f.origin, from + Vector2(-2.8, 0.0), Vector2(0.01, 0.01), "2.8 m at least")
	f = _servo(4)
	var behind: Vector2 = f.body.pos + Vector2(2.2, 0.0)
	f.begin(f.spec.attacks[&"pad_slam"], f.body.pos + Vector2(-3.0, 0.0))
	var taken: float = 0.0
	for i: int in 80:
		taken += f.step(1 + i, behind, RIVET_R)
	assert_eq(taken, 0.0, "round his back is the way out")
	f = _servo(4)
	var far: Vector2 = f.body.pos + Vector2(-8.4, 0.0)  # 5 + 2.7 + 0.6 = 8.3 is its edge
	assert_eq(_throw(f, &"pad_slam", far, far), 0.0)
	assert_almost_eq(f.origin.x, f.body.pos.x - 5.0, 0.01, "5 m at most")


func test_a_step_out_of_the_slam_ring_dodges() -> void:
	var f: BossFight = _servo(4)
	var at: Vector2 = f.body.pos + Vector2(-3.6, 0.0)
	var out: Vector2 = at + Vector2(0.0, 2.7 + RIVET_R + 0.1)
	assert_eq(_throw(f, &"pad_slam", at, out), 0.0, "the ring was fixed as the tell began")


func test_the_vault_lands_past_rivet_turned_round() -> void:
	var f: BossFight = _servo(4)
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-3.0, 0.0)
	assert_eq(_throw(f, &"rotor_vault", at, at), 0.0, "a Rivet who stands is outside the ring")
	assert_almost_eq(f.body.pos, at + Vector2(-3.4, 0.0), Vector2(0.05, 0.05), "3.4 m past him")
	assert_almost_eq(f.body.facing, Vector2.RIGHT, Vector2(0.01, 0.01), "he faces back at Rivet")


func test_the_vault_crouches_then_flies() -> void:
	var f: BossFight = _servo(4)
	var a: BossAttack = f.spec.attacks[&"rotor_vault"]
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-3.0, 0.0)
	f.begin(a, at)
	var crouch: int = roundi(a.windup * ServoKit.VAULT_FROM)
	for i: int in crouch - 1:
		@warning_ignore("return_value_discarded")
		f.step(1 + i, at, RIVET_R)
	assert_almost_eq(f.body.pos, from, Vector2(0.001, 0.001), "0.5 s on the spot: the read")
	assert_almost_eq(f.origin, at + Vector2(-3.4, 0.0), Vector2(0.01, 0.01), "the ring is told")
	var mps: float = 6.4 / (float(a.windup - crouch) * SimClock.TICK_DT)
	assert_between(mps, ServoHover.FLY_MPS, 22.0, "then 6.4 m in the air, no faster than his dash")


func test_a_roll_back_from_the_vault_is_into_its_ring() -> void:
	var f: BossFight = _servo(4)
	var at: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	var back: Vector2 = at + Vector2(-1.5, 0.0)
	assert_eq(_throw(f, &"rotor_vault", at, back), f.spec.attacks[&"rotor_vault"].damage)


func test_the_vault_answers_a_rivet_behind_him() -> void:
	var f: BossFight = _servo(4)
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(2.4, 0.0)  # at his back: the row snaps its aim
	assert_eq(_throw(f, &"rotor_vault", at, at), 0.0)
	assert_almost_eq(f.body.pos, at + Vector2(3.4, 0.0), Vector2(0.05, 0.05))
	assert_almost_eq(f.body.facing, Vector2.LEFT, Vector2(0.01, 0.01))


func test_the_break_off_flies_him_back_and_chains_a_blow() -> void:
	var f: BossFight = _servo(4, 1)
	f.body.facing = Vector2.LEFT
	var from: Vector2 = f.body.pos
	var at: Vector2 = from + Vector2(-2.5, 0.0)
	assert_eq(_throw(f, &"rotor_backstep", at, at), 0.0)
	assert_almost_eq(f.body.pos, from + Vector2(6.0, 0.0), Vector2(0.05, 0.05), "6 m straight back")
	var a: BossAttack = f.spec.attacks[&"rotor_backstep"]
	assert_true(a.follows.has(&"rotor_dash_lead") and a.follows.has(&"rack_spit"))
	assert_gte(from.distance_to(f.body.pos) + 2.5, f.spec.attacks[&"rotor_dash_lead"].min_m)


func test_the_rack_spit_sends_two_dive_drones() -> void:
	var f: BossFight = _servo(4, 1)
	var m: ServoMoves = f.moves as ServoMoves
	var at: Vector2 = f.body.pos + Vector2(-3.0, 0.0)
	assert_eq(_throw(f, &"rack_spit", at, at), 0.0)
	assert_eq(m.dives, 2)
	assert_eq(m.swarm.drones.size(), 2)
	assert_true(m.swarm.drones[0].dive and m.swarm.drones[1].dive)
	assert_lte(f.spec.attacks[&"rack_spit"].length(), 48, "he is fighting again in 0.8 s")


func test_the_thrust_is_a_narrow_lane_a_sidestep_clears() -> void:
	var f: BossFight = _servo(4)
	var a: BossAttack = f.spec.attacks[&"rotor_lance"]
	var at: Vector2 = f.body.pos + Vector2(-6.5, 0.0)
	assert_eq(_throw(f, &"rotor_lance", at, at), a.damage, "backing off to 6.5 m is still in it")
	f = _servo(4)
	at = f.body.pos + Vector2(-4.0, 0.0)
	var aside: Vector2 = at + Vector2(0.0, a.width_m * 0.5 + RIVET_R + 0.1)
	assert_eq(_throw(f, &"rotor_lance", at, aside), 0.0, "1.45 m to the side is out of it")
	assert_true(a.blockable and a.parryable)
