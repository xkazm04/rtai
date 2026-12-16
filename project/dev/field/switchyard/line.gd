class_name YardLine
extends RefCounted
## Drive the magnetic trolley as a pendulum with a short powered reel-in.
## Release converts angular speed back into a tangential flight velocity.

const HIP := Vector2(0, -62.)
const LIMIT := 399.
const REACH := 363.
const OPEN := .57
const SNAP := .22

var enabled: bool
var at: int
var block := -1
var pin: Vector2
var radius: float
var angle: float
var velocity: float
var tension: float
var swings: int
var throws: int
var snaps: int
var release := -120
var frames: int


func available(f: YardRunner) -> bool:
	if enabled or block == f.latest:
		return false
	var deck := f.map.at(f.latest)
	if not deck.has_hook():
		return false
	var r := deck.pin(f.tick) - (f.p + HIP)
	return r.x >= 27. and r.x <= REACH and r.y < -26. and r.length() <= LIMIT + 51.


func attach(f: YardRunner) -> void:
	enabled = true
	at = f.latest
	block = at
	pin = f.map.at(at).pin(f.tick)
	var d := f.p + HIP - pin
	angle = atan2(d.x, d.y)
	radius = d.length()
	tension = clampf(f.map.at(at).to_y - pin.y - 97., 176., 285.)
	if not at:
		tension = 214.
	var tangent := Vector2(cos(angle), -sin(angle))
	var carriage := (pin - f.map.at(at).pin(f.tick - 1)) / f.STEP
	velocity = clampf((f.v - carriage).dot(tangent), 152., 505.)
	f.floor_id = -1
	f.cut = false
	f.grace = 0
	f.buffer = 0
	swings += 1
	frames = 0


func advance(f: YardRunner, c: YardControl) -> void:
	var old := pin
	pin = f.map.at(at).pin(f.tick)
	frames += 1
	var reel := 1. - exp(-.108)
	radius = lerpf(radius, tension, reel)
	var drive := c.dir * 523. * cos(angle)
	velocity = clampf(velocity + (drive - 1452. * sin(angle)) * f.STEP, 125., 546.)
	angle += velocity / radius * f.STEP
	f.p = pin + Vector2(sin(angle), cos(angle)) * radius - HIP
	f.v = Vector2(cos(angle), -sin(angle)) * velocity + (pin - old) / f.STEP
	if not c.hook or angle >= OPEN or f.buffer > 0:
		_release(f)


func _release(f: YardRunner) -> void:
	enabled = false
	var kicking := f.buffer > 0
	f.buffer = 0
	f.v.y -= 376. if kicking else 72.
	if angle >= OPEN and at != 0:
		f.v.y = minf(f.v.y, -519.)
	f.v.x = clampf(f.v.x, 215., 493.)
	f.thrust = 14
	if kicking:
		throws += 1
		if angle >= SNAP:
			release = f.tick
			snaps += 1
			f.v.x = maxf(530., f.v.x)
			f.v.y = minf(-572., f.v.y)
			f.thrust = 24
