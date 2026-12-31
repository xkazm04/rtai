extends GutTest
## n45 servo-slam (--servo-slam-n45): Servo's pad slam and spin are drawn as far as they hit.
## Off, every pose is the shipped one; on, nothing lies on the floor before a blow lands.

const RIVET_R: float = 0.45
const PAD_R: float = 0.7

var _rig: LookRig


func before_each() -> void:
	BossPoseFlag.forced = 1
	ServoSwing.forced = 1
	ServoSlam.forced = 1


func after_each() -> void:
	BossPoseFlag.forced = -1
	ServoSwing.forced = -1
	ServoSlam.forced = -1


func _servo(rivet: Vector2) -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"servo")
	var reg: RngRegistry = RngRegistry.new(4)
	var f: BossFight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, reg)
	var m: ServoMoves = f.moves as ServoMoves
	m.duel = ServoDuel.shipped()
	m.duel.apply(f)
	f.brain = BossBrain.new(f, reg.stream(&"t"))
	f.brain.seen.rel = rivet
	f.brain.seen.dist = rivet.length()
	f.start(0)
	f.body.facing = Vector2.RIGHT
	_rig = LookRig.new()
	_rig.px = Ink.PX_PER_M
	_rig.fight = f
	_rig.rack = m.swarm.rack
	add_child_autofree(_rig)
	return f


## Tick `t` of blow `id`: its tell, then its active window, then the recovery.
func _at(f: BossFight, id: StringName, t: int, origin: Vector2) -> void:
	var a: BossAttack = f.spec.attacks[id]
	f.attack = a
	f.aim = Vector2.RIGHT
	f.origin = origin
	f.locked = true
	f.state = BossFight.State.WINDUP
	f.t = t
	if t >= a.windup + a.active:
		f.state = BossFight.State.RECOVER
		f.t = t - a.windup - a.active
	elif t >= a.windup:
		f.state = BossFight.State.ACTIVE
		f.t = t - a.windup
	f._tick = 100 + t


## The clear floor (m) between Rivet and what is drawn on the tick after the tell.
func _gap(id: StringName, rivet: Vector2, origin: Vector2) -> float:
	var f: BossFight = _servo(rivet)
	var bite: int = f.spec.attacks[id].windup + 1
	for t: int in range(bite - 14, bite + 1):
		_at(f, id, t, origin)
		_rig.slam.step(f)
	var slam: ServoSlam = _rig.slam
	var fwd: Vector2 = f.body.facing.rotated(slam.turn(f))
	var o: Vector2 = fwd * _rig._lean()
	var near: float = INF
	for s: float in [-1.0, 1.0]:
		var pad: Vector2 = o + ServoStrike.pad(f, s * ServoRig.PAD_OUT_M, fwd, fwd.orthogonal())
		slam.scrape(f, pad, s)
		near = minf(near, pad.distance_to(rivet) - PAD_R)
	near = minf(near, o.distance_to(rivet) - 1.0)
	return minf(near, FloorWatch.floor_gap(slam, rivet, f.now())) - RIVET_R


func test_wherever_the_slam_hits_something_is_drawn() -> void:
	var reach: float = BossSpec.shipped(&"servo").attacks[ServoStrike.SLAM].radius_m
	for origin: Vector2 in [Vector2(4.0, 0.5), Vector2(2.9, -1.3), Vector2(3.7, 2.2)]:
		for i: int in 24:
			for k: float in [0.3, 0.7, 1.0] as Array[float]:
				var to: Vector2 = Vector2.from_angle(TAU * i / 24.0) * (reach + RIVET_R) * k
				var most: float = 0.4 if k == 1.0 else 0.05  # at the last hand of its reach
				assert_lte(_gap(ServoStrike.SLAM, origin + to, origin), most, "at %s" % to)


func test_a_pad_of_the_spin_is_where_rivet_is_as_it_bites() -> void:
	for i: int in 24:
		for far: float in [3.4, 4.2, 5.2] as Array[float]:
			var at: Vector2 = Vector2.from_angle(TAU * i / 24.0) * far
			assert_lt(_gap(ServoStrike.SPIN, at, Vector2.ZERO), 0.12, "at %s" % at)


func test_the_cracks_stay_inside_the_hit_and_have_no_even_edge() -> void:
	for at: Vector2 in [Vector2.ZERO, Vector2(12.3, -4.1), Vector2(-7.0, 9.9)] as Array[Vector2]:
		var marks: ServoBreak = ServoBreak.new()
		marks.slam(at, 2.7, Vector2.UP, 0)
		var tips: PackedFloat32Array = []
		for line: PackedVector2Array in marks.holes[0].cracks:
			tips.append_array([line[line.size() - 1].length()])
		tips.sort()
		assert_lte(tips[-1], 2.701)
		for spot: Vector2 in marks.holes[0].spots:
			assert_lt(spot.length(), 2.7)
		assert_gt(tips[-1] - tips[0], 0.15, "not a ring")


func test_nothing_is_on_the_floor_before_a_blow_lands() -> void:
	for id: StringName in [ServoStrike.SLAM, ServoStrike.SPIN] as Array[StringName]:
		var f: BossFight = _servo(Vector2(3.0, 0.0))
		for t: int in f.spec.attacks[id].windup:
			_at(f, id, t, Vector2(3.0, 0.0))
			_rig.slam.step(f)
			_rig.slam.scrape(f, Vector2(3.0, 0.0), 1.0)
		assert_eq(_rig.slam.broken.holes.size() + _rig.slam.furrows.marks.size(), 0)


func test_the_spin_never_jumps_and_ends_where_it_began() -> void:
	var f: BossFight = _servo(Vector2(-3.0, 1.0))
	var a: BossAttack = f.spec.attacks[ServoStrike.SPIN]
	var last: float = 0.0
	for t: int in range(a.windup - 14, a.windup + a.active + ServoStrike.SPIN_TAIL + 1):
		_at(f, ServoStrike.SPIN, t, Vector2.ZERO)
		_rig.slam.step(f)
		var now: float = _rig.slam.turn(f)
		assert_between(now - last, -0.001, 0.8, "tick %d" % t)
		last = now
	assert_almost_eq(wrapf(last, -PI, PI), 0.0, 0.01)


func test_off_every_pose_is_the_shipped_one() -> void:
	ServoSlam.forced = 0
	var f: BossFight = _servo(Vector2(3.0, 0.0))
	_at(f, ServoStrike.SLAM, f.spec.attacks[ServoStrike.SLAM].windup + 1, Vector2(4.0, 0.0))
	_rig.slam.step(f)
	assert_eq(_rig.slam.broken.holes.size(), 0)
	assert_eq(ServoSlam.lunge_m(f), 0.3)
	assert_eq(ServoSlam.hang_k(f), 1.0)
	assert_eq(ServoSlam.press_k(f), 0.0)
	assert_eq(ServoSlam.spin_out_m(), ServoStrike.SPIN_OUT_M)
	_at(f, ServoStrike.SPIN, f.attack.windup + 12, Vector2.ZERO)
	assert_eq(_rig.slam.turn(f), 0.0)
	assert_gt(absf(ServoStrike.turn(f, Vector2.RIGHT).angle()), 0.5, "the shipped turn runs")
