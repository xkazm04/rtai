extends RefCounted
## The upper body leads a turn. A two-bone stride keeps the planting
## foot against the pavement as the hip shifts over it.
const STUNT := preload("res://dev/field/exit/stunt.gd")
const WALK := .431
var parts: Array[Transform3D] = []
var _stunt := STUNT.new()
var _turn: float
var _pace: float
var _phase: float
var _run: float
var _last: int = -9
var _roller: bool
var _tilt: float
var _brace: float


func _init() -> void:
	for i: int in 10:
		parts.append(Transform3D.IDENTITY)


func trace(race: ExitChase04, index: int, calm: bool) -> void:
	var crowd := race.crowd
	var age: int = crowd.impact[index]
	var speed: float = crowd.flee[index]
	var variant: float = sin(index * 3.78 + crowd.kind[index] * 7.83)
	var fresh: bool = race.tick - _last != 1
	if fresh:
		_roller = crowd.kind[index] == 1
		_stunt.style = crowd.kind[index]
		_turn = 0.
		_pace = 0.
		_run = 0.
		_tilt = 0.
		_brace = 0.
		_phase = index * 1.93
		_animate(speed, variant, calm)
	_last = race.tick
	if age == 0:
		var stopped: bool = speed != .0 and absf(crowd.x[index]) >= 7.4
		var distance: float = crowd.s[index] - race.s
		var shield: float = .61 + .39 * (1. - smoothstep(.0, 13., distance))
		_brace = lerpf(_brace, shield if stopped else .0, .218)
		var dash: float = .0 if stopped else speed
		_animate(dash, variant, calm)
		return
	if age == 1 or fresh:
		_stunt.release(parts, speed, crowd.launch[index], bool(crowd.runs[index]), variant)
	_stunt.step(parts, age, crowd.height[index])


func _animate(velocity: float, variation: float, calm: bool) -> void:
	_run = lerpf(_run, 1. if velocity else 0., .263)
	_pace = lerpf(_pace, clampf(absf(velocity), .0, 5.74), .311)
	_turn = lerp_angle(_turn, signf(velocity) * 1.386, .286)
	var beat: float = .133 + (_pace * .029 if not _roller else .0104 * _pace)
	_phase = fmod(_phase + beat, TAU * 8.)
	var wave: float = sin(_phase)
	_tilt = lerpf(_tilt, cos(_phase) * _run, .251)
	var recoil: float = .02 * cos(2. * _phase) if not calm else .0
	var h: float = .927 + recoil - .113 * _run + .073 * int(_roller)
	var rise: float = h + .009 * sin(_phase * .41) - .148 * _brace
	var hips := Transform3D(Basis(Vector3.UP, _turn), Vector3.UP * rise)
	var lean := Vector3(.062 + _run * .287, wave * (.118 + .191 * _run), .144 * _tilt)
	lean.x += _brace * (.311 + .074 * variation)
	lean.z -= .182 * _brace * variation
	var torso := hips * Transform3D(Basis.from_euler(lean), Vector3.ZERO)
	parts[0] = torso
	var head := Vector3(-.171 - _run * .238, -.43 * _turn - .197 * wave, .053 * variation)
	head.x += .232 * _brace
	head.y += _brace * variation * .382
	var neck := Transform3D(Basis.from_euler(head).scaled(Vector3.ONE * 1.117), Vector3.UP * .504)
	parts[1] = torso * neck
	for side: int in [-1, 1]:
		var slot: int = 2 if side == -1 else 6
		_leg(hips, side, slot)
		_arm(torso, side, slot + 2, variation)


func _leg(hips: Transform3D, side: int, slot: int) -> void:
	var phase: float = _phase + (PI if side > 0 else 0.)
	var out: float = .131
	var stride: float = sin(phase) * .393 * _run
	var toe: float = maxf(.0, cos(phase)) * .236 * _run
	if _roller:
		stride *= .72
		toe *= .45
		out += maxf(.0, sin(phase)) * .391 * _run
	var reach: float = .597 if _roller else .526
	var y: float = hips.origin.y - toe
	var l: float = clampf(Vector2(stride, y).length(), .172, reach + WALK - .003)
	var knee: float = acos(
		clampf((l * l - WALK * WALK - reach * reach) / (2. * WALK * reach), -1., 1.)
	)
	var kick: float = -atan2(stride, y) - atan2(reach * sin(knee), WALK + reach * cos(knee))
	var leg := hips.translated_local(Vector3(.114 * side, 0., 0.))
	leg = leg.rotated_local(Vector3.BACK, side * out)
	leg = leg.rotated_local(Vector3.RIGHT, kick)
	parts[slot] = leg
	var shin := leg.translated_local(Vector3.DOWN * WALK)
	parts[slot + 1] = shin.rotated_local(Vector3.RIGHT, knee)


func _arm(torso: Transform3D, side: int, slot: int, variation: float) -> void:
	var swing: float = sin(_phase) * side
	var welcome: float = 1.76 + .739 * sin(_phase * .671 + side * 1.397) + variation * side * .439
	var lift: float = lerpf(welcome, .27 + absf(_tilt) * .21, _run)
	if _roller:
		lift += _run * .472
	var sweep: float = lerpf(.29 * cos(_phase * .71), swing * .842 + .172, _run)
	lift = lerpf(lift, .361 + variation * side * .212, _brace)
	sweep = lerpf(sweep, -1.462 + .171 * swing, _brace)
	var arm := torso.translated_local(Vector3(.247 * side, .396, .0))
	arm = arm.rotated_local(Vector3.BACK, side * lift)
	arm = arm.rotated_local(Vector3.RIGHT, sweep)
	parts[slot] = arm
	var bend: float = lerpf(.936, 1.282 + .22 * swing, _run)
	bend = lerpf(bend, 1.843 + .09 * variation, _brace)
	var wrist := arm.translated_local(Vector3.DOWN * .323)
	wrist = wrist.rotated_local(Vector3.RIGHT, -bend)
	parts[slot + 1] = wrist.rotated_local(Vector3.BACK, -side * .726 * _brace)
