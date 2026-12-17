class_name DuelBrain3D
extends RefCounted
## Observe only completed motion and visible poses. One decision per recovery, no button reads.
const SAMPLE: int = 9
var reason: StringName = &"opener"
var pace: Vector2
var orbit: float = 0.
var pressure: float = 0.
var counters: float = 0.
var flight: float = 0.
var _age: int = 0
var _point: Vector2
var _previous: StringName
var _swing: int = 0
var _guard: int = 0
var _air: int = 0
var _unseen: Dictionary[StringName, int] = {}
var _turn: float = 1.


func observe(d: DuelFighter3D) -> void:
	if _age == 0:
		_point = d.player
	_age += 1
	pressure = maxf(0., pressure - .005)
	counters = maxf(0., counters - .003)
	flight = maxf(0., flight - .003)
	if d.swing > _swing and d.distance() < 4.5:
		pressure = minf(1., pressure + .44)
	if d.parry > _guard:
		counters = minf(1., counters + .66)
	if d.air > _air:
		flight = minf(1., flight + .7)
	_swing = d.swing
	_guard = d.parry
	_air = d.air
	if _age % SAMPLE:
		return
	var actual: Vector2 = (d.player - _point) / (SimClock.TICK_DT * SAMPLE)
	_point = d.player
	pace = pace.lerp(actual.limit_length(d.score.speed), .52)
	var cross: float = pace.dot(d.boss.direction_to(d.player).orthogonal())
	orbit = lerpf(orbit, cross / d.score.speed, .47)


func choose(d: DuelFighter3D) -> DuelScore3D.Move:
	var pool: Array[StringName] = d.score.phase_one if d.phase == 1 else d.score.phase_two
	var best: float = -INF
	var choice: StringName = pool[0]
	for id: StringName in pool:
		if pool.size() > 1 and id == d.move.id:
			continue
		var candidate: DuelScore3D.Move = d.score.moves[id]
		var fit: float = _value(d, candidate)
		if fit > best:
			best = fit
			choice = id
	for id: StringName in pool:
		_unseen[id] = 0 if id == choice else _unseen.get(id, 0) + 1
	_previous = d.move.id
	_turn *= -1.
	reason = _why(d, d.score.moves[choice])
	return d.score.moves[choice]


func _value(d: DuelFighter3D, option: DuelScore3D.Move) -> float:
	var id: StringName = option.id
	var gap: float = d.distance()
	var reach: float = clampf((gap - 3.) / 6., 0., 1.)
	var close: float = 1. - smoothstep(3., 5., gap)
	var weight: float = lerpf(option.inside, option.outside, reach)
	if id == _previous:
		weight -= .49
	var gap_count: int = _unseen.get(id, 0)
	weight += minf(1.7, gap_count * .32)
	match option.answer:
		&"flurry":
			weight += close * (1.64 * pressure + .63 * counters - .77 * flight)
		&"orbit":
			weight += 1.8 * absf(orbit) + .62 * counters
		&"escape":
			weight += maxf(0., pace.dot(d.boss.direction_to(d.player))) * .19
		&"air":
			weight += 1.8 * flight
		&"guard":
			weight += .88 * counters
	if id == &"sweep" or id == &"clamp":
		weight -= 6. * smoothstep(4.5, 6., gap)
	return weight


func _why(d: DuelFighter3D, option: DuelScore3D.Move) -> StringName:
	match option.answer:
		&"flurry":
			if pressure > .3:
				return &"flurry"
		&"orbit":
			if absf(orbit) > .3:
				return &"orbit"
		&"escape":
			if pace.dot(d.boss.direction_to(d.player)) > 2.:
				return &"escape"
		&"air":
			if flight > .2:
				return &"air"
	if counters > .25 and option.answer in [&"flurry", &"orbit", &"guard"]:
		return &"guard"
	return &"near" if d.distance() < 5. else &"far"


func hand() -> float:
	return signf(orbit) if absf(orbit) > .21 else _turn


func aim(d: DuelFighter3D) -> Vector2:
	# Bounded lead. The aiming direction freezes on the lock cue.
	var lead: Vector2 = pace * d.move.lead * SimClock.TICK_DT
	var ordinary := (d.player + lead.limit_length(minf(d.distance() * .52, 2.35))).limit_length(
		d.score.radius
	)
	# Give the first response its usual lead. Later discs can cut across
	# sustained circling. The attack still stops tracking before release.
	if d.move.id != &"mailshot" or not d.gear or d.gear.reply.casts < 2:
		return ordinary
	if absf(orbit) <= .56 or d.distance() < 4.5:
		return ordinary
	var radius := d.distance()
	var horizon := float(DuelThreat3D.lock_time(d.move.id)) + radius / ServoReply3D.STEP
	var angle := orbit * d.score.speed * SimClock.TICK_DT * horizon / radius
	var arc := (d.player - d.boss).rotated(-clampf(angle, -.76, .76))
	var weight := smoothstep(.56, .82, absf(orbit))
	return ordinary.lerp(d.boss + arc, weight).limit_length(d.score.radius)


func recover(d: DuelFighter3D) -> Vector2:
	var advance: Vector2 = d.boss.direction_to(d.player)
	var gap: float = d.distance() - d.score.spacing
	# A courier denied its close attack stops circling and closes in.
	if _unseen.get(&"sweep", 0) >= 2:
		gap = d.distance() - 3.25
	var along: Vector2 = advance * clampf(gap * .48, -1., 1.)
	var lateral: Vector2 = advance.orthogonal() * hand()
	var drift: float = .24 + .47 * absf(orbit)
	if d.score.spacing > 4.:
		drift += pressure * .42
	elif d.distance() < 3.2:
		drift *= .35
	var travel: Vector2 = (along + lateral * drift).limit_length() * d.score.footwork
	var point: Vector2 = d.boss + travel * SimClock.TICK_DT
	return point.limit_length(d.score.radius - 2.2)
