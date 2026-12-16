extends RefCounted
## Pure velocity projection is shared by movement and the landing probe.
## At takeoff the shoe retains only *helpful* platform velocity through grace.

const HANG := 119.
const FAST := 1110.
const FALL := 1006.
const BRAKE := 61.
const TURN := 54.
const AIR := 21.
const OVER := 5.5

var carry := Vector2.ZERO
var diving: bool
var drops: int
var slams: int
var power: int
var skid: int
var load_force: float


func update(f: YardRunner, c: YardControl) -> void:
	if f.floor_id >= 0:
		var deck := f.map.at(f.floor_id)
		var shift := deck.place(f.tick) - deck.place(f.tick - 1)
		f.p += shift
		carry = shift / f.STEP
		f.grace = f.COYOTE + 1
		if absf(f.v.x) > 230. and f.v.x * c.dir <= 0.:
			skid = 7
	elif f.grace == 0:
		carry = Vector2.ZERO
	var drop := f.floor_id < 0 and f.grace == 0 and c.down and not c.jump and f.v.y > -100.
	if drop and not diving and f.v.y < 670.:
		drops += 1
		diving = true
		f.v.y = maxf(f.v.y, 470.)


func launch(v: Vector2, extra: bool) -> Vector2:
	diving = false
	skid = 0
	if not extra:
		v.y += clampf(carry.y, -68., 0.)
		if carry.x * v.x > 0.:
			v.x += clampf(carry.x, -50., 50.)
	carry = Vector2.ZERO
	return v


func land(vy: float, pad: bool) -> void:
	load_force = clampf(vy / 920., .35, 1.)
	if pad and diving:
		power = 25
		slams += 1
	diving = false


func project(f: YardRunner, v: Vector2, axis: float, after: int) -> Vector2:
	var accel := AIR
	if f.floor_id >= 0:
		accel = 40. if axis * v.x >= 0. else TURN
		if is_zero_approx(axis):
			accel = BRAKE
	elif absf(v.y) < HANG:
		accel = 29.
	if axis * v.x > 0. and absf(v.x) > f.SPEED:
		accel = lerpf(AIR, OVER, absf(axis))
	v.x = move_toward(v.x, f.SPEED * axis, accel)
	if f.pogo - after > 0 and axis > .5:
		v.x = maxf(v.x, 412. if power > after else 385.)
	var scale := 1.
	if f.held and f.cut and absf(v.y) < HANG:
		scale = .62
	elif v.y > 156.:
		scale = 1.16
	if diving:
		scale = 1.8
	v.y = minf(v.y + f.GRAVITY * scale * f.STEP, FAST if diving else FALL)
	return v
