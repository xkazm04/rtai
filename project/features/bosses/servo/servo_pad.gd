class_name ServoPad
extends RefCounted
## Servo's hover pads (docs/bosses/servo.md section 1): the octagonal pad art, and its rotor's
## spin. The sheet's top view sets the pads square to the body, octagons with a landing mark; it8
## to it18 turned the whole pad with the rotor, so at 32 px/m it read as a round wheel. Now the pad
## holds square and the spin shows as rotor blades blurring inside it, only when the rotor revs
## (a tell's windup, a dash, the transition, the defeat's wind-down), so the spin-up still reads.
## Render only: the fight's state is never touched.

## true = the it8-it18 pad turning with its rotor (TURN_K of the spin); false = square to the body.
const TURN: bool = false
const TURN_K: float = 0.1
## The blades: radius (metres), the turn per unit of spin, and the spin per tick above which they
## show (the rig idles at 0.15 and revs at 0.9).
const BLADE_R_M: float = 0.4
const BLADE_K: float = 0.5
const BLADE_SHOW: float = 0.3
## The smear behind each blade: copies and their step back along the turn (radians).
const SMEAR: int = 3
const SMEAR_STEP: float = 0.16
## n38: the no-parry glow's ring radius round the pad (metres).
const HOT_R_M: float = 0.78

var px: float = 32.0
var tex: Texture2D = null
var tint: Color = Color.WHITE
## The rotor's accumulated spin and its rate this tick (ServoRig._spin and its step).
var spin: float = 0.0
var rate: float = 0.0
## n37: 0 .. 1, how choked this pad's rotor is (ServoStutter: a parry stalled it).
var choke: float = 0.0
## n38: 0 .. 1 through the tell of a blow no parry takes (--boss-brain): the rim glows the duel
## kit's no-parry violet (DuelParry.UNPARRYABLE), the body's own read of the floor's saw edge.
var hot: float = 0.0
## n38: 0 .. 1 from the lock of a blow a parry takes that this pad leads (both pads for the dash):
## a cream glint on the rim, the "parry now" read the floor zone's lock used to give.
var glint: float = 0.0
var _pal: PaletteTokens = PaletteTokens.shared()


## This tick's reads of the fight for pad `s` (ServoRig): its choke, and the no-parry glow.
func read(f: BossFight, s: float) -> void:
	choke = ServoStutter.of(f, s)
	hot = 0.0
	var m: ServoMoves = f.moves as ServoMoves
	glint = 0.0
	if m != null and m.duel != null and f.state == BossFight.State.WINDUP:
		var a: BossAttack = f.attack
		var k: float = clampf(float(f.t) / float(maxi(a.windup, 1)), 0.0, 1.0)
		if a.melee and not a.parryable:
			hot = k
		var lead: int = m.duel.stutter.pads.get(a.id, 0)
		if a.parryable and ServoTrack.locked(f) and (lead == 0 or float(lead) == s):
			glint = k


## Draws the pad at `at` (metres), square to `face` (radians), on side `s` (-1 / +1), scaled by k.
func draw(c: Node2D, at: Vector2, face: float, s: float, k: float) -> void:
	var rot: float = face + (spin * s * TURN_K if TURN else 0.0)
	c.draw_set_transform(at * px, rot, Vector2(k, k) * px / ServoRig.ART_PPM)
	c.draw_texture(tex, -tex.get_size() * 0.5, tint.darkened(0.5 * choke))
	c.draw_set_transform(Vector2.ZERO)
	if hot > 0.0:
		_ring(c, at, k, DuelParry.UNPARRYABLE, hot)
	elif glint > 0.0:
		_ring(c, at, k, _pal.color(&"paper"), glint)
	if choke > 0.0:
		_choked(c, at, s, k)
	elif not TURN and rate > BLADE_SHOW:
		_blades(c, at, s, k)


## Two crossed blades and their smear, paper over the pad's dark landing disc.
func _blades(c: Node2D, at: Vector2, s: float, k: float) -> void:
	var r: float = BLADE_R_M * k * px
	var u: float = clampf((rate - BLADE_SHOW) / 0.4, 0.0, 1.0)
	var base: Color = _pal.color(&"paper") * tint
	for j: int in SMEAR:
		var a: float = spin * s * BLADE_K - s * SMEAR_STEP * j
		var col: Color = Color(base, (0.9 - 0.25 * j) * (0.4 + 0.6 * u))
		for q: int in 2:
			var d: Vector2 = Vector2.from_angle(a + q * PI / 2.0) * r
			c.draw_line(at * px - d, at * px + d, col, maxf(1.5, 0.06 * px * k))


## A ring round the pad, brighter and wider as the tell runs out: violet = no parry takes it
## (`hot`), cream = the parry's moment (`glint`, from the lock).
func _ring(c: Node2D, at: Vector2, k: float, tone: Color, u: float) -> void:
	var col: Color = Color(tone, 0.35 + 0.6 * u)
	var r: float = HOT_R_M * k * px
	c.draw_arc(at * px, r, 0.0, TAU, 24, col, maxf(2.0, (0.05 + 0.07 * u) * px * k))


## The punish window's vent steam round a pad (metres), turning with the tick.
func steam(c: Node2D, at: Vector2, tick: int) -> void:
	var a: float = 0.35 + 0.15 * sin(tick * 0.4)
	for j: int in 3:
		var off: Vector2 = Vector2.from_angle(tick * 0.05 + j * TAU / 3.0) * 0.5
		c.draw_circle((at + off) * px, (0.3 + 0.08 * j) * px, Color(_pal.color(&"paper"), a))


## A choked rotor (ServoStutter): the blades stand nearly still and kick round in jerks, and the
## motor coughs ink-dark smoke that drifts off the pad, thinning as it clears.
func _choked(c: Node2D, at: Vector2, s: float, k: float) -> void:
	var r: float = BLADE_R_M * k * px
	var a: float = spin * s * 0.08 + 0.5 * maxf(sin(spin * 1.7), 0.0)
	var col: Color = Color(_pal.color(&"paper") * tint, 0.9)
	for q: int in 2:
		var d: Vector2 = Vector2.from_angle(a + q * PI / 2.0) * r
		c.draw_line(at * px - d, at * px + d, col, maxf(1.5, 0.06 * px * k))
	var ink: Color = _pal.color(&"ink")
	for j: int in 3:
		var age: float = fposmod(spin * 0.05 + j / 3.0, 1.0)
		var off: Vector2 = Vector2(0.25 * sin(j * 2.1 + spin * 0.1), -1.2 * age) * k
		var puff: Color = Color(ink, 0.8 * choke * (1.0 - 0.7 * age))
		c.draw_circle((at + off) * px, (0.25 + 0.4 * age) * k * px, puff)
