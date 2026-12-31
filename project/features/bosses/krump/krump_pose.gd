class_name KrumpPose
extends RefCounted
## What Krump's body does with a blow, read from the fight each frame (render only, n37): his two
## sheets only walk, so the blow is thrown with the whole body. A tell pulls him BACK off his aim
## and coils him; the active window throws him forward past his feet; the recovery brings him
## home. The stomp rises through its tell and comes down flat; a stance break slumps him; a hit
## he takes knocks him back for a few frames. All of it is an offset, a lean and a squash on top
## of KrumpGait's transform: the sim's body never moves.

## Metres he pulls back through a tell and throws forward in the blow, per attack shape.
const COIL_M: float = 0.45
const THROW_M: float = 0.9
## Ticks the throw takes to reach full reach, and the flinch of a hit he takes lasts.
const THROW_TICKS: int = 3
const FLINCH_TICKS: int = 7
const FLINCH_M: float = 0.3
## The stomp: how high he rises (m) and how flat he lands.
const STOMP_UP_M: float = 1.0
const STOMP_SQUASH: float = 0.14
## A broken stance: slumped this flat, tipped this far (rad).
const SLUMP: float = 0.16
const SLUMP_TIP: float = 0.2

## Metres along the floor (world), metres up, the lean (-1 back .. 1 into the blow) along `dir`,
## and how flat (0..1 of the squash scale).
var shift: Vector2 = Vector2.ZERO
var up: float = 0.0
var lean: float = 0.0
var dir: Vector2 = Vector2.RIGHT
var squash: float = 0.0
var tip: float = 0.0


## The pose of `f` this tick; `scale` = the body's size against the suit (the general: smaller).
static func of(f: BossFight, scale: float) -> KrumpPose:
	var p: KrumpPose = KrumpPose.new()
	p.dir = f.aim
	if f.state == BossFight.State.DOWN:
		p.squash = SLUMP
		p.tip = SLUMP_TIP
	elif f.attack != null and f.state == BossFight.State.WINDUP:
		p._tell(f, scale)
	elif f.attack != null and f.state == BossFight.State.ACTIVE:
		p._blow(f, scale)
	elif f.attack != null and f.state == BossFight.State.RECOVER:
		p._home(f, scale)
	var since: int = f.now() - f.body.hurt_tick
	if since >= 0 and since < FLINCH_TICKS and f.state != BossFight.State.DEFEATED:
		var k: float = 1.0 - float(since) / float(FLINCH_TICKS)
		p.shift -= f.body.facing * FLINCH_M * scale * k
		p.squash += 0.04 * k
	return p


static func stomps(a: BossAttack) -> bool:
	return a.shape == BossAttack.Shape.CIRCLE and a.range_m <= 0.0 and a.max_m < 10.0


## A charge row carries the body itself (KrumpGait's AIR): no throw on top of it.
static func charges(a: BossAttack) -> bool:
	return a.shape == BossAttack.Shape.CHARGE


## The tell: eased 0..1 through the windup; he coils back off the aim (the stomp rises).
func _tell(f: BossFight, scale: float) -> void:
	var k: float = clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	if KrumpCall.calling(f):  # n45: he draws himself up on the spot, he does not coil
		squash = -KrumpCall.STRETCH * k
		return
	if stomps(f.attack):
		up = STOMP_UP_M * scale * k
		return
	shift = -f.aim * COIL_M * scale * k
	lean = -k
	squash = 0.05 * k


func _blow(f: BossFight, scale: float) -> void:
	if stomps(f.attack):
		squash = STOMP_SQUASH
		return
	if charges(f.attack):
		return
	var k: float = clampf(float(f.t) / float(THROW_TICKS), 0.0, 1.0)
	shift = f.aim * lerpf(-COIL_M, THROW_M, k) * scale
	lean = lerpf(-1.0, 1.0, k)


## The recovery: from the blow's end pose back to standing.
func _home(f: BossFight, scale: float) -> void:
	var k: float = 1.0 - clampf(float(f.t) / float(maxi(f.attack.recovery, 1)), 0.0, 1.0)
	if stomps(f.attack):
		squash = STOMP_SQUASH * k
		return
	if charges(f.attack):
		return
	shift = f.aim * THROW_M * scale * k
	lean = k
