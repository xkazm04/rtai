class_name MailChase
extends Camera3D
## Bank the airframe against a shallower horizon roll. Keep the nose below
## the sight, with extra lead on the side toward which the player is steering.

var _pan: Vector2
var _push: float
var _pitch: float


func _ready() -> void:
	current = true
	far = 1160.
	near = .111


func frame(f: MailFlight, hero: MailCraft, calm: bool) -> void:
	var t := f.tick / 60.
	var bank := f.bank
	_pan = _pan.lerp(bank, .164)
	_push = lerpf(_push, inverse_lerp(f.CRUISE, f.BURN, f.speed), .117)
	var hit := pow(f.hurt / 24., 2.) if PlayerSettings.shared().hit_reaction else 0.
	var roll := .146 * _pan.x + .041 * sin(f.hurt * .63) * hit
	var pitch := _incline(f)
	var tilt := Vector3(pitch, -_pan.x * .204, roll)
	var lateral := 2.43 * _pan.x + 1.12 * (1. - absf(_pan.x))
	var height := 2.184 - .382 * absf(_pan.x) + _pan.y * .217
	fov = 57. + _push * 3.1
	if calm:
		tilt = Vector3(pitch * .83, -_pan.x * .094, 0)
		lateral = 1.07 + _pan.x * .93
		height = 2.101
		fov = 58.
		hit = 0.
	rotation = tilt
	var spin := 0. if calm else f.roll.strength()
	position = f.p + basis * Vector3(lateral, height - spin * .813, 7.744 + 2.42 * spin)
	var bob := Vector3.UP * .026 * sin(t * 4.11)
	hero.position = f.p if calm else f.p + bob
	hero.rotation = Vector3(.136 + .322 * bank.y, -.405 * bank.x, -.457 * bank.x)
	if spin > 0.:
		hero.rotation.z += f.roll.angle()
	var look := MailChart.offset(f.index, f.p).limit_length(15.) / 15.
	hero.pose(f, look, hit, spin, calm)


func _angle(f: MailFlight, i: int) -> float:
	var low := MailChart.target(i) - f.p
	var above := MailChart.target(i, true) - f.p
	var slope := minf(low.y, above.y)
	if i in MailChart.VIOLET:
		var dive := MailChart.under(i) - f.p
		var focus := 1. - smoothstep(-2., 23., f.p.y - MailChart.deck(i))
		slope = lerpf(slope, dive.y, focus)
	var gap := maxf(-low.z, 18.)
	var approach := atan2(slope, gap)
	var aim := atan2(MailChart.offset(i, f.p).y, gap)
	var depth := smoothstep(20., 51., -low.z)
	return lerpf(aim, approach, depth)


func _incline(f: MailFlight) -> float:
	var delta := MailChart.target(f.index) - f.p
	var natural := _pan.y * .184 - .042
	var goal := minf(natural, _angle(f, f.index) - .129)
	if f.index < MailChart.STOPS.size() - 1:
		var next := _angle(f, f.index + 1) - .116
		goal = lerpf(goal, minf(goal, next), 1. - smoothstep(4., 33., -delta.z))
		# Anticipate a steep climb before the bridge clears the cockpit.
		if MailChart.below(f.index, f.p):
			var exit := smoothstep(.16, .26, next) * (1. - smoothstep(1., 17., -delta.z))
			goal = lerpf(goal, maxf(goal, .028), exit)
	if f.parcel.aboard:
		goal = maxf(goal, minf(natural + .1, _angle(f, f.index) - .129))
	goal = clampf(goal, -.765, .208)
	var eased := lerpf(_pitch, goal, .186)
	_pitch = goal if f.tick < 2 else move_toward(_pitch, eased, .011)
	return _pitch
