extends GutTest
## --servo-look-n45 (ServoSwing): Servo's blows travel. The pad of a swipe or a backhand comes round
## to Rivet over the last ticks of the tell, is where the blow bites on the tick it can bite, and
## stays in the blow's cone; the vault turns him in the air. Off, every pose is the shipped one.

const RIVET_R: float = 0.4


func before_each() -> void:
	BossPoseFlag.forced = 1
	ServoSwing.forced = 1


func after_each() -> void:
	BossPoseFlag.forced = -1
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


## The tell of `id` at its tick `t`, or its active window at tick `t` past the end of the tell.
func _at(f: BossFight, id: StringName, t: int) -> void:
	f.attack = f.spec.attacks[id]
	f.aim = Vector2.RIGHT
	f.locked = true
	f.state = BossFight.State.WINDUP if t < f.attack.windup else BossFight.State.ACTIVE
	f.t = t if t < f.attack.windup else t - f.attack.windup


## The largest step the pad `s` makes in one tick from the held tell to the bite.
func _largest(id: StringName, s: float) -> float:
	var f: BossFight = _servo()
	var swing: ServoSwing = ServoSwing.new()
	var last: Vector2 = Vector2.INF
	var most: float = 0.0
	var tell: int = f.spec.attacks[id].windup
	for t: int in range(tell - 12, tell + 3):
		_at(f, id, t)
		swing.step(f)
		var fwd: Vector2 = swing.facing(f)
		var at: Vector2 = ServoStrike.pad(f, s * ServoRig.PAD_OUT_M, fwd, fwd.orthogonal())
		if swing.side_of(f) == s:
			at = swing.pad(f, s, Vector2.ZERO, fwd)
		most = maxf(most, at.distance_to(last)) if last != Vector2.INF else 0.0
		last = at
	return most


func test_no_pad_is_thrown_from_one_picture_to_the_next() -> void:
	for id: StringName in ServoStrike.LEAD:
		assert_lt(_largest(id, ServoStrike.LEAD[id]), 1.4, "%s travels" % id)
	assert_lt(_largest(ServoStrike.LANCE, 1.0), 1.4, "the thrust travels")
	ServoSwing.forced = 0
	assert_gt(_largest(ServoStrike.LANCE, 1.0), 5.0, "off: thrown in one tick, as shipped")


func test_the_backhand_is_drawn_where_it_bites() -> void:
	for deg: float in [-60.0, -20.0, 0.0, 45.0, 60.0]:
		var f: BossFight = _servo()
		f.brain = BossBrain.new(f, RngRegistry.new(4).stream(&"x"))
		var rivet: Vector2 = Vector2.from_angle(deg_to_rad(deg)) * 4.0
		f.brain.seen.rel = rivet
		var swing: ServoSwing = ServoSwing.new()
		for t: int in f.spec.attacks[&"rotor_backhand"].windup + 2:
			_at(f, &"rotor_backhand", t)
			swing.step(f)
		assert_true(BossZone.hits(f.attack, Vector2.ZERO, f.aim, rivet, RIVET_R))
		var pad: Vector2 = swing.pad(f, -1.0, Vector2.ZERO, swing.facing(f))
		assert_lt(pad.distance_to(rivet), 1.0, "%d degrees" % roundi(deg))


func test_the_pad_never_leaves_the_blows_cone() -> void:
	var f: BossFight = _servo()
	f.brain = BossBrain.new(f, RngRegistry.new(4).stream(&"x"))
	f.brain.seen.rel = Vector2(-3.0, 0.5)  # behind him
	var swing: ServoSwing = ServoSwing.new()
	for t: int in f.spec.attacks[&"rotor_swipe"].windup + 6:
		_at(f, &"rotor_swipe", t)
		swing.step(f)
	assert_almost_eq(absf(swing.bearing), deg_to_rad(f.attack.arc_deg * 0.5), 0.001)


func test_the_vault_turns_him_in_the_air() -> void:
	var f: BossFight = _servo()
	_at(f, ServoStrike.VAULT, 10)
	assert_eq(ServoSwing.flip(f), 0.0, "the crouch looks at Rivet")
	_at(f, ServoStrike.VAULT, f.attack.windup)
	assert_almost_eq(ServoSwing.flip(f), PI, 0.001, "down, turned round")
	f.t = 1
	assert_eq(ServoSwing.flip(f), 0.0, "from here the fight's own facing is turned")


func test_off_nothing_is_read() -> void:
	ServoSwing.forced = 0
	var f: BossFight = _servo()
	var swing: ServoSwing = ServoSwing.new()
	_at(f, &"rotor_swipe", f.spec.attacks[&"rotor_swipe"].windup - 1)
	swing.step(f)
	assert_eq(ServoSwing.share(f), 0.0)
	assert_eq(swing.side_of(f), 0.0)
	assert_eq(swing.facing(f), ServoStrike.turn(f, f.body.facing))
