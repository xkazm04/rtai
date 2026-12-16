class_name YardRunner
extends RefCounted
## Human and pilot both supply a YardControl once per fixed 60 Hz tick.
## The only position ever swept against the pier is the sole contact.

const LIMIT := 6600
const STEP := 1. / 60.
const SPEED := 336.
const GRAVITY := 2140.
const JUMP := 862.
const WAIT := 9
const COYOTE := 7
const BOOTS := 17.
const SEAS := 754.

var map := YardRunway.new()
var line := YardLine.new()
var coins := YardCells.new(map)
var p := Vector2(158., 459.)
var v := Vector2.ZERO
var floor_id: int = 0
var checkpoint: int = 0
var latest: int = 0
var tick: int
var outcome: StringName = &""
var hearts := 3
var respawn: int
var immunity: int
var hurt: int
var buffer: int
var grace: int
var pogo: int
var land: int
var thrust: int
var sprint: float
var face := 1.
var held: bool
var cut: bool
var boosted: bool
var spent: int
var presses: int
var jumps: int
var springs: int
var recoveries: int
var deaths: int
var misses: int
var last_pad := Vector2.ZERO
var last_drop := Vector2.ZERO


func advance(c: YardControl) -> void:
	if not outcome.is_empty():
		return
	tick += 1
	if tick >= LIMIT:
		outcome = &"loss"
		return
	_clock()
	if respawn > 0 or not outcome.is_empty():
		return
	if c.jump and not held:
		buffer = WAIT
	held = c.jump
	if absf(c.dir) > .05:
		face = signf(c.dir)
	var old := p
	if c.hook and line.available(self):
		line.attach(self)
	if line.enabled:
		line.advance(self, c)
	else:
		_stride(c)
		YardFooting.land(self, old)
	if p.y > SEAS:
		wipe(false)
	else:
		YardFooting.hit(self)
		coins.collect(self)
	if floor_id == map.piers.size() - 1 and p.x >= map.stop:
		outcome = &"win"


func _clock() -> void:
	immunity = maxi(immunity - 1, 0)
	hurt = maxi(hurt - 1, 0)
	grace = maxi(0, grace - 1)
	buffer = maxi(0, buffer - 1)
	thrust = maxi(0, thrust - 1)
	pogo = maxi(0, pogo - 1)
	land = maxi(0, land - 1)
	coins.flash = maxi(0, coins.flash - 1)
	if respawn > 0:
		respawn -= 1
		if respawn == 0:
			restore()


func _stride(c: YardControl) -> void:
	if floor_id >= 0:
		var deck := map.at(floor_id)
		p += deck.place(tick) - deck.place(tick - 1)
		grace = COYOTE + 1
	if buffer > 0:
		if grace > 0:
			_leap(false)
		elif not boosted and coins.charge >= 3 and v.y > -594. and p.y < 665.:
			if not YardFooting.approaching(self, c.dir):
				_leap(true)
	if cut and not c.jump:
		cut = false
		v.y = maxf(v.y, -402.)
	v = next_speed(v, c.dir, 0)
	p += v * STEP
	p.x = maxf(15., p.x)
	if floor_id >= 0:
		sprint += absf(v.x) * STEP


func next_speed(current: Vector2, direction: float, after: int) -> Vector2:
	var accel := 40. if floor_id >= 0 else 21.
	if signf(direction) == signf(current.x) and absf(current.x) > SPEED:
		accel = 5.5
	if is_zero_approx(direction) and floor_id >= 0:
		accel = 54.
	current.x = move_toward(current.x, SPEED * direction, accel)
	if pogo - after > 8 and direction > .5:
		current.x = maxf(current.x, 385.)
	current.y = minf(current.y + GRAVITY * STEP, 1006.)
	return current


func _leap(extra: bool) -> void:
	v.y = -JUMP
	cut = not extra
	grace = 0
	buffer = 0
	floor_id = -1
	jumps += 1
	if extra:
		boosted = true
		spent += 1
		thrust = 24
		coins.charge -= 3
		v.y = -736.


func wipe(press: bool) -> void:
	if respawn or not outcome.is_empty():
		return
	deaths += 1
	if press:
		presses += 1
	else:
		misses += 1
	hearts -= 1
	respawn = 39
	hurt = 23
	last_drop = p
	line.enabled = false
	floor_id = -1
	if hearts <= 0:
		outcome = &"loss"


func restore() -> void:
	immunity = 72
	floor_id = checkpoint
	var deck := map.at(checkpoint)
	p = deck.place(tick) + Vector2.RIGHT * minf(92., deck.width * .3)
	v = Vector2.ZERO
	face = 1.
	cut = false
	held = true
	boosted = false
	buffer = 0
	line.block = -1
	grace = COYOTE
