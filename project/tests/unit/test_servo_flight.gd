extends GutTest
## --servo-look-n45 (ServoFlight): a crate in Servo's way does not hold him up in the air. The
## arena puts him back before it every tick; he goes on from where he was, to the same spot.

const RIVET_R: float = 0.4
const RIVET: Vector2 = Vector2(4.0, 0.0)
## The arena's push: no further than this while he is over the crate.
const CRATE_X: float = 1.0


func after_each() -> void:
	ServoSwing.forced = -1


func _servo() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.start(0)
	f.body.facing = Vector2.RIGHT
	return f


## `id`'s whole tell with a crate at CRATE_X: x = his longest step, y = where he lands.
func _flown(id: StringName) -> Vector2:
	var f: BossFight = _servo()
	f.begin(f.spec.attacks[id], RIVET)
	var most: float = 0.0
	var tick: int = 0
	while f.state == BossFight.State.WINDUP:
		tick += 1
		var was: Vector2 = f.body.pos
		if f.body.pos.x > CRATE_X and f.body.pos.x < CRATE_X + 2.0:
			f.body.pos.x = CRATE_X  # the arena, before his own step
		@warning_ignore("return_value_discarded")
		f.step(tick, RIVET, RIVET_R)
		most = maxf(most, f.body.pos.distance_to(was))
	return Vector2(most, f.body.pos.x)


func test_a_crate_does_not_hold_up_a_flight() -> void:
	for id: StringName in [&"rotor_vault", &"rotor_hop"] as Array[StringName]:
		ServoSwing.forced = 0
		var off: Vector2 = _flown(id)
		ServoSwing.forced = 1
		var on: Vector2 = _flown(id)
		assert_gt(off.x, 1.0, "%s, off: he waits behind it, then jumps" % id)
		assert_lt(on.x, 0.6, "%s: he flies on" % id)
		assert_almost_eq(on.y, off.y, 0.01, "%s: he lands on the same spot" % id)


func test_off_nothing_is_added() -> void:
	ServoSwing.forced = 0
	assert_null(ServoFlight.make())
