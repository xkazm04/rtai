extends RefCounted
## Actor-space keys for the three-cut chain. +Z points toward Servo. Pitch can
## pass through vertical on the chop without the wrap of a shortest-arc lerp.
## Radius, shoulder and weight all turn together around the contact clock.

var now: Cut
var palm: Vector3
var aim: Basis

# Wrist, blade (elevation, azimuth, edge roll), torso displacement, chest turn,
# and the fraction of weight on the leading boot.
var _guard := Cut.new(
	Vector3(-.57, -.19, .47),
	Vector3(.82, -.88, .21),
	Vector3(-.018, -.036, 0.),
	Vector3(.064, .037, 0.),
	.16
)
var _draw := Cut.new(
	Vector3(-.78, .30, -.084),
	Vector3(.92, -1.94, 1.08),
	Vector3(-.096, -.138, -.115),
	Vector3(-.14, -.96, .14),
	.33
)
var _slash := Cut.new(
	Vector3(-.14, .314, .976),
	Vector3(.676, .043, 1.085),
	Vector3(.024, -.097, .341),
	Vector3(.195, .48, -.093),
	1.
)
var _across := Cut.new(
	Vector3(.282, -.122, .785),
	Vector3(-.257, .621, .012),
	Vector3(.114, -.208, .205),
	Vector3(.36, 1.119, -.216),
	.96
)
var _low := Cut.new(
	Vector3(.212, -.177, .655),
	Vector3(-.236, .429, -1.641),
	Vector3(.069, -.184, .071),
	Vector3(.211, .854, -.046),
	.63
)
var _coil := Cut.new(
	Vector3(.36, -.16, .706),
	Vector3(-.211, .893, -2.053),
	Vector3(.126, -.224, -.061),
	Vector3(.32, 1.135, -.173),
	.48
)
var _rise := Cut.new(
	Vector3(-.054, .219, .911),
	Vector3(.754, .08, -2.169),
	Vector3(.056, -.14, .293),
	Vector3(.177, .552, -.08),
	.86
)
var _out := Cut.new(
	Vector3(-.726, .544, .311),
	Vector3(.79, -1.98, -1.396),
	Vector3(-.106, .054, .096),
	Vector3(-.167, -.529, .176),
	.67
)
var _high := Cut.new(
	Vector3(-.557, .62, .379),
	Vector3(1.256, -1.082, -.582),
	Vector3(-.058, .003, .037),
	Vector3(-.175, -.396, .072),
	.43
)
var _hammer := Cut.new(
	Vector3(-.126, .925, .124),
	Vector3(2.202, -.24, -.26),
	Vector3(-.048, .107, -.157),
	Vector3(-.318, -.425, .04),
	.26
)
var _smash := Cut.new(
	Vector3(-.117, .395, .855),
	Vector3(.526, .024, .021),
	Vector3(-.019, -.129, .418),
	Vector3(.316, .183, -.083),
	1.
)
var _kneel := Cut.new(
	Vector3(-.171, -.241, .842),
	Vector3(-.291, .08, .062),
	Vector3(.014, -.265, .433),
	Vector3(.695, .382, -.169),
	1.
)
var _catch := Cut.new(
	Vector3(-.438, .294, .472),
	Vector3(1.133, -.882, .148),
	Vector3(-.043, -.092, -.041),
	Vector3(-.193, -.36, .137),
	.57
)
var _open := _guard
var _brace: float
var _gear: ServoArm3D


func sample(d: DuelState3D, pose: DuelPose3D, age: int) -> void:
	var g := d.gear
	if g != _gear:
		_gear = g
		now = _guard
		_brace = 0.
	if age < 0:
		now = now.blend(_guard, .198)
	elif age == 0:
		_open = now
	if age >= 0:
		var at := age - g.stroke.contact
		var bounced: bool = g.bounced == d.tick - at and at > 0
		if bounced:
			now = _recover(d.combo, at)
		else:
			now = _cut(d.combo, at, g.stroke)
	pose.lead = -1.
	pose.step_in = now.weight
	var angle := now.blade
	if age >= 0:
		var hit := float(age - g.stroke.contact)
		var drive := smoothstep(-3.7, 0., hit) * (1. - smoothstep(.0, 4.3, hit))
		# Anticipate one advancing step per wind-up tick. At full reach the
		# front knee and shoulder carry the steel rather than scaling the blade.
		var gap := d.distance() + minf(0., hit) * .25
		var lunge := drive * smoothstep(3.03, 3.96, gap)
		now.shift += Vector3(0., .079, .421) * lunge
		angle.x += .193 * (1. - smoothstep(2.15, 2.48, d.distance())) * drive
		angle.x -= .647 * smoothstep(.42, 1.68, d.height()) * drive
	aim = Basis.from_euler(Vector3(-angle.x, angle.y, angle.z))
	var guard := Vector3(.54, .116, .514)
	var balance := Vector3(.836, -.209, -.273)
	palm = guard.lerp(balance, smoothstep(.35, 1., now.weight))
	var heavy: bool = d.combo == 3 and age >= 0 and age < g.stroke.contact + 8
	_brace = move_toward(_brace, 1. if heavy else 0., .218)
	palm = palm.lerp(now.wrist - aim.z * .307 + Vector3.RIGHT * .082, _brace)


func _cut(combo: int, at: int, stroke: ServoSpec3D.Stroke) -> Cut:
	var start: Cut = _draw if combo == 1 else (_coil if combo == 2 else _hammer)
	var contact: Cut = _slash if combo == 1 else (_rise if combo == 2 else _smash)
	var end: Cut = _across if combo == 1 else (_out if combo == 2 else _kneel)
	var next: Cut = _low if combo == 1 else (_high if combo == 2 else _guard)
	var release: float = -3.179 if combo == 1 else (-3.8 if combo == 2 else -4.35)
	var through: float = 4. if combo != 2 else 4.84
	if at < release:
		var wind := smoothstep(-stroke.contact - 1., release, at)
		return _open.blend(start, wind)
	if at <= 0:
		var drive := 1. - float(at) / release
		return start.blend(contact, drive * (.25 + .75 * drive))
	if at <= through:
		var follow := 1. - pow(1. - float(at) / through, 2.18)
		return contact.blend(end, follow)
	var ease := smoothstep(through + 1., stroke.duration - stroke.contact, at)
	return end.blend(next, ease)


func _recover(combo: int, at: int) -> Cut:
	var contact: Cut = _slash if combo == 1 else _rise
	if at < 4:
		return contact.blend(_catch, 1. - pow(1. - at * .25, 1.86))
	return _catch.blend(_guard, smoothstep(4, 11, at))


class Cut:
	var wrist: Vector3
	var blade: Vector3
	var shift: Vector3
	var turn: Vector3
	var weight: float

	func _init(hand: Vector3, angle: Vector3, lean: Vector3, chest: Vector3, drive: float) -> void:
		wrist = hand
		blade = angle
		shift = lean
		turn = chest
		weight = drive

	func blend(other: Cut, t: float) -> Cut:
		return Cut.new(
			wrist.lerp(other.wrist, t),
			blade.lerp(other.blade, t),
			shift.lerp(other.shift, t),
			turn.lerp(other.turn, t),
			lerpf(weight, other.weight, t)
		)
