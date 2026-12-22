class_name KillCrushFx
extends Node2D
## Tonnage's press-slam kill (lane ghost-powers, style `crush`), render only: the victim is
## flattened where he stood. Seen straight down a body pressed into the street spreads: over
## SQUASH_TICKS after the hit-stop the whole-body copy widens to SPREAD (an overshoot at the
## impact, then it settles) and darkens toward PRESSED (the ink of a body pressed flat), and it
## stays (CorpseDecay's sink still multiplies in: KillView sets the scale first, pose() after).
## n44 (--impact-n44): in the lifted views that widened an upright man, who stayed standing in his
## own blood. There the body goes down on his own drawn fall sheet (KillFallCells) under the press,
## in FALL_TICKS, and lies pressed: a little wider than he lay, never a bigger man.
## Reduced motion: the body is flat at once (no overshoot). No RNG.

const SQUASH_TICKS: int = 6
const SPREAD: Vector2 = Vector2(1.28, 1.5)
const OVERSHOOT: float = 0.18
const PRESSED: Color = Color(0.72, 0.68, 0.68)
## The lying drawing: across his length he spreads, his height off the street goes.
const FALL_TICKS: int = 5
const LYING: Vector2 = Vector2(1.08, 0.9)

static var _on: int = -1


class Crush:
	var serial: int = 0
	var body: Node2D = null
	var cells: Sprite2D = null
	var size: Vector2 = Vector2.ONE
	var born: int = 0


var kills: SignatureKills = null
var ppm: float = 32.0
var reduced_motion: bool = false
var _crushes: Array[Crush] = []


static func falls() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on("--impact-n44") else 0
	return _on == 1


## Sets the toggle (tests; -1 = read the flag again).
static func set_falls(value: int) -> void:
	_on = value


## KillStyles.parts' share: a card victim's body copy carries his own fall sheet, thrown away
## from the press head (`dir`). A parts rig (the straight-down view) has none and spreads.
static func lay(rig: CutRig, body: Node2D, dir: Vector2) -> void:
	if falls():
		@warning_ignore("return_value_discarded")
		KillFallCells.attach(rig, body, dir)


func add(serial: int, body: Node2D) -> void:
	if body == null or kills == null:
		return
	var c: Crush = Crush.new()
	c.serial = serial
	c.body = body
	c.cells = KillFallCells.of(body)
	c.born = kills.tick + (0 if c.cells != null else kills.hold)
	if c.cells != null:
		KillFallCells.step(c.cells, 0.0)
		c.size = c.cells.scale
	_crushes.append(c)


func pose() -> void:
	for c: Crush in _crushes:
		if not is_instance_valid(c.body):
			continue
		var age: int = kills.tick - c.born
		if c.cells != null:
			_press(c, age)
			continue
		var k: float = squash_k(age, reduced_motion)
		c.body.scale *= Vector2.ONE.lerp(SPREAD, k)
		c.body.modulate = Color.WHITE.lerp(PRESSED, clampf(k, 0.0, 1.0))


## The press is on him from the kill's own tick (the hit-stop holds it there): he is down before
## it lifts.
func _press(c: Crush, age: int) -> void:
	if not c.cells.visible:
		for ch: Node in c.body.get_children():
			if ch is CanvasItem:
				(ch as CanvasItem).visible = ch == c.cells
	var k: float = 1.0 if reduced_motion else clampf(float(age) / FALL_TICKS, 0.0, 1.0)
	KillFallCells.step(c.cells, k * StreetWalkerFall.FALL_AT[-1])
	if k >= 1.0:
		c.cells.scale = c.size * LYING
	c.body.modulate = Color.WHITE.lerp(PRESSED, k)


func forget(serial: int) -> void:
	_crushes = _crushes.filter(func(c: Crush) -> bool: return c.serial != serial)


## The spread at `age` ticks after the hit-stop: 0 before, 1 + OVERSHOOT at the impact's peak,
## settling to 1 by SQUASH_TICKS (1 at once under reduced motion).
static func squash_k(age: int, reduced: bool) -> float:
	if age < 0:
		return 0.0
	if reduced or age >= SQUASH_TICKS:
		return 1.0
	var t: float = float(age) / float(SQUASH_TICKS)
	return 1.0 + OVERSHOOT * sin(t * PI)
