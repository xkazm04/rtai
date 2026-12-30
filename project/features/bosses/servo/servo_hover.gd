class_name ServoHover
extends RefCounted
## When Servo flies and when he stands (n37 grounding; render only, reads the body each tick).
## He is a walker with two rotor pads: up to FLY_MPS his legs carry him (ServoLegs), past it the
## rotors do. `level` eases 0 (on his feet) .. 1 (airborne): the upper body rises, its cast shadow
## leaves the body, the legs tuck, the pads blow rings of dust over the floor under them, and he
## leans into the way he goes. A dash or a hop winds up crouched on its feet; a landing squashes
## and kicks dust. No fast move is drawn on standing legs any more: the "flying on the floor".

## The body speed past which the rotors carry him (his walk is 5.2 m/s, a swipe's lunge under 9).
const FLY_MPS: float = 7.0
## A told slide or hop with more than this left to cover is flown from its lock on.
const CARRY_M: float = 1.5
const RISE_TICKS: float = 3.0
const SINK_TICKS: float = 7.0
## How much higher the upper body rides at full lift (of ServoArt.STAND_M), and its scale when
## the view has no lift (straight down).
const LIFT_K: float = 0.6
const TOP_SCALE_K: float = 0.08
const BOB_K: float = 0.05
## The crouch through a dash's or a hop's tell, and the squash of a landing (of the stand).
const CROUCH_K: float = 0.22
const SQUASH_K: float = 0.25
const SQUASH_TICKS: int = 12
## On his legs each footfall dips the body (of the stand, over THUD_TICKS) and a lifted foot
## rocks the rack onto the other one (radians at the step's top).
const THUD_K: float = 0.09
const THUD_TICKS: int = 7
const ROCK_RAD: float = 0.055
## The lean into travel: metres per m/s, its cap, and the spring that carries it past a stop.
const LEAN_S: float = 0.035
const LEAN_MAX_M: float = 0.5
const SPRING: float = 0.22
const DAMP: float = 0.72
## n37: a hit shoves the drawn body away from Rivet on that spring (metres a tick of spring speed:
## KICK_M at the least, KICK_PER_HP more for each hp of the bite, KICK_MAX at most).
const KICK_M: float = 0.12
const KICK_PER_HP: float = 0.01
const KICK_MAX: float = 0.35
## n38: a parry reels him (ServoStutter.reels): the spring takes this much speed away from Rivet.
const REEL_M: float = 0.5
## Rows whose tell is a spin-up on the spot.
const LAUNCHES: Array[StringName] = [
	&"rotor_dash",
	&"rotor_dash_hot",
	&"rotor_dash_lead",
	&"rotor_dash_vent",
	&"rotor_hop",
	&"bay_hop",
	&"rotor_vault"
]

var level: float = 0.0
## The body's drawn offset (m): it leans into its travel and rocks back at a stop.
var lean: Vector2 = Vector2.ZERO
## The body's speed this tick (m/s) and its heading (unit; the last one while still).
var mps: float = 0.0
var heading: Vector2 = Vector2.RIGHT
## The tick he last came down (the squash's clock), and the ticks flown (the meter).
var landed_at: int = -100000
var flown: int = 0
var _last: Vector2 = Vector2.ZERO
var _lean_v: Vector2 = Vector2.ZERO
var _set: bool = false
var _hp: float = -1.0
var _reels: int = 0


func step(f: BossFight, tick: int) -> void:
	var moved: Vector2 = f.body.pos - _last if _set else Vector2.ZERO
	_last = f.body.pos
	_set = true
	mps = moved.length() / SimClock.TICK_DT
	if mps > 0.5:
		heading = moved.normalized()
	var want: bool = wants(f, mps)
	var was: float = level
	level = move_toward(level, 1.0 if want else 0.0, 1.0 / (RISE_TICKS if want else SINK_TICKS))
	if was >= ServoLegs.AIR and level < ServoLegs.AIR:
		landed_at = tick
	flown += 1 if level >= ServoLegs.AIR else 0
	var to: Vector2 = (moved / SimClock.TICK_DT * LEAN_S).limit_length(LEAN_MAX_M)
	_lean_v = (_lean_v + (to - lean) * SPRING) * DAMP
	lean += _lean_v
	_reel(f)


## A parried blow throws the drawn body back from Rivet, a bigger rock than any hit.
func _reel(f: BossFight) -> void:
	var m: ServoMoves = f.moves as ServoMoves
	if m == null or m.duel == null or m.duel.stutter.reels == _reels:
		return
	_reels = m.duel.stutter.reels
	_lean_v += _away(f) * REEL_M


## The rotors carry him this tick: he is too fast for legs, or a told hop or long lunge began.
static func wants(f: BossFight, body_mps: float) -> bool:
	if f.state in [BossFight.State.DOWN, BossFight.State.DEFEATED]:
		return false
	if body_mps >= FLY_MPS or ServoSwing.flip(f) > 0.0:  # n45: all of the vault is flown
		return true
	# A locked tell that still has ground to cover (a hop to its ring, a swipe's long lunge).
	var locked: bool = (
		f.attack != null and f.state == BossFight.State.WINDUP and ServoTrack.locked(f)
	)
	var moves: bool = (
		locked and (f.attack.leap_m > 0.0 or f.attack.shape != BossAttack.Shape.CIRCLE)
	)
	return moves and f.origin.distance_to(f.body.pos) > CARRY_M


## 0..1 through the spin-up of a launching row's tell (the crouch, the wash building).
static func spin_up(f: BossFight) -> float:
	if f.attack == null or f.state != BossFight.State.WINDUP or not LAUNCHES.has(f.attack.id):
		return 0.0
	return clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)


## The upper body's height against its stand (1 = standing): up in the air, bobbing there,
## crouched through a launch's tell, squashed for a moment by a landing.
func height_k(f: BossFight, tick: int) -> float:
	var k: float = 1.0 + level * (LIFT_K + BOB_K * sin(float(tick) * 0.3))
	k -= CROUCH_K * spin_up(f) * (1.0 - level)
	var since: int = tick - landed_at
	if since >= 0 and since < SQUASH_TICKS:
		k -= SQUASH_K * (1.0 - float(since) / float(SQUASH_TICKS)) * (1.0 - level)
	return k


## How hard pad `s` blows on the floor, 0..1: flying, spinning up, or firing a burst pivot.
func wash(f: BossFight, s: float = 0.0) -> float:
	return maxf(maxf(level, spin_up(f)), ServoPivot.wash(f, s))


## The rings of dust a pad blows over the floor under it (`at`, metres, on the ground): they run
## outward and fade, pushed back along his travel when he moves.
func draw_wash(c: CanvasItem, at: Vector2, px: float, f: BossFight, s: float) -> void:
	var w: float = wash(f, s)
	var tick: int = f.now()
	if w <= 0.05:
		return
	var dust: Color = PaletteTokens.shared().color(&"paper")
	var back: Vector2 = -heading * minf(mps * 0.02, 0.3)
	for j: int in 3:
		var u: float = fmod(float(tick) * 0.07 + float(j) / 3.0, 1.0)
		var r: float = (0.55 + 1.1 * u) * px
		var col: Color = Color(dust, 0.5 * w * (1.0 - u))
		c.draw_arc((at + back * u) * px, r, 0.0, TAU, 28, col, maxf(2.0, 0.09 * px * (1.0 - u)))
	c.draw_circle(at * px, 0.5 * px, Color(Color.BLACK, 0.12 * w))


## A hit landed (ServoRig sees the body's hurt_tick change): the body rocks away from Rivet and the
## lean spring brings it back, harder for a bigger bite. Render only.
func kick(f: BossFight) -> void:
	var lost: float = maxf((_hp if _hp >= 0.0 else f.body.max_hp) - f.body.hp, 0.0)
	_hp = f.body.hp
	_lean_v += _away(f) * minf(KICK_M + KICK_PER_HP * lost, KICK_MAX)


static func _away(f: BossFight) -> Vector2:
	if f.brain != null and f.brain.seen.dist > 0.01:
		return -f.brain.seen.rel / f.brain.seen.dist
	return -f.body.facing
