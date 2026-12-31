class_name ServoSlam
extends RefCounted
## n45 servo-slam (render only, `--servo-slam-n45`): Servo's pad slam and his spin are drawn as far
## as they hit. The slam bit a 2.7 m ring and showed two pads in the middle of it, his body
## upright behind them; the spin bit 4.8 m round him with its pads 0.3 m short of that, at his
## sides while Rivet stood in front, and only then began to turn. Now the slam's pads come down
## further apart, he throws his weight after them and the floor breaks under it (ServoBreak); the
## spin starts to turn SWEEP_IN ticks before it bites, so a pad is where Rivet is on the tick it
## can, its pads reach out to what it hits, scrape the floor and throw it up behind them.
## Nothing is drawn on the floor before a blow lands. Reach, damage and timing are not read here.

const FLAG: String = "--servo-slam-n45"
## The slam: the pads' distance either side of the ring's middle, how far he leans after them,
## and how much lower he goes (of the stand).
const APART_M: float = 1.5
const LUNGE_M: float = 0.8
const SHIPPED_LUNGE_M: float = 0.3
const PRESS_K: float = 0.24
## The spin: the pads' reach out past their rest, the ticks of its tell it is already turning
## in, and the turns it makes from there on.
const SPIN_OUT_M: float = 1.65
const SWEEP_IN: int = 10
const TURNS: float = 2.0
const EASE: float = 1.25
## A pad that hits the floor is drawn on it: this share of its hang is left.
const LOW_K: float = 0.15

## Tests force it (-1 = read the launch flags).
static var forced: int = -1

var broken: ServoBreak = ServoBreak.new()
var furrows: ServoFurrow = ServoFurrow.new()
var _on: bool = on()
## The turn (radians) that brings a pad to Rivet, set as the sweep begins.
var _to: float = 0.0
var _was: BossFight.State = BossFight.State.IDLE


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## `f` is in `id` now, in the part of it that is drawn as the blow.
static func _in(f: BossFight, id: StringName) -> bool:
	return f.attack != null and f.attack.id == id and f.state in ServoStrike.BUSY and on()


## How far the blow carries his body along his facing (m).
static func lunge_m(f: BossFight) -> float:
	return LUNGE_M if _in(f, ServoStrike.SLAM) else SHIPPED_LUNGE_M


## How much lower he goes as the slam lands (of the stand).
static func press_k(f: BossFight) -> float:
	return PRESS_K * ServoStrike.hit_k(f) if _in(f, ServoStrike.SLAM) else 0.0


## How high the pads hang now, as a share of their rest.
static func hang_k(f: BossFight) -> float:
	if not _in(f, ServoStrike.SLAM) and not _in(f, ServoStrike.SPIN):
		return 1.0
	return lerpf(1.0, LOW_K, ServoStrike.hit_k(f))


static func spin_out_m() -> float:
	return SPIN_OUT_M if on() else ServoStrike.SPIN_OUT_M


## One sim tick, before the body is drawn.
func step(f: BossFight) -> void:
	if not _on:
		return
	if _in(f, ServoStrike.SPIN) and f.state == BossFight.State.WINDUP:
		if f.t <= f.attack.windup - SWEEP_IN:
			_to = turn_to(f)
	elif _in(f, ServoStrike.SLAM) and f.state == BossFight.State.ACTIVE and _was != f.state:
		var apart: Vector2 = f.body.facing.orthogonal() * APART_M
		broken.slam(f.origin, f.attack.radius_m, apart, f.now())
	_was = f.state
	broken.age(f.now())
	furrows.age(f.now())


## The least turn (radians, the way he spins) that puts one of his pads on Rivet's bearing.
static func turn_to(f: BossFight) -> float:
	if f.brain == null:
		return 0.0
	var out: Vector2 = Vector2(
		ServoRig.PAD_AHEAD_M - ServoStrike.BACK_M + SHIPPED_LUNGE_M, ServoRig.PAD_OUT_M + SPIN_OUT_M
	)
	var at: float = f.body.facing.angle_to(f.brain.seen.rel)
	return minf(fposmod(at + out.angle(), TAU), fposmod(at - out.angle(), TAU))


## The spin's turn now (radians): in through the end of the tell, on Rivet at the active window's
## tick 1 (the first that bites), round twice, home.
func turn(f: BossFight) -> float:
	if not _on or not _in(f, ServoStrike.SPIN):
		return 0.0
	var gone: int = f.t - 1  # ticks since a pad was on Rivet
	if f.state == BossFight.State.WINDUP:
		gone -= f.attack.windup
	elif f.state == BossFight.State.RECOVER:
		gone += f.attack.active
	if gone < 0:
		var u: float = clampf(1.0 + float(gone) / float(SWEEP_IN + 1), 0.0, 1.0)
		return _to * u * u
	var done: float = float(gone) / float(f.attack.active + ServoStrike.SPIN_TAIL - 1)
	return lerpf(TAU * TURNS, _to, pow(1.0 - clampf(done, 0.0, 1.0), EASE))


## What his blows left on the floor, under the fighters; `per_m` a metre of height on the canvas.
func draw_floor(c: CanvasItem, px: float, per_m: Vector2, tick: int) -> void:
	broken.draw(c, px, per_m, tick)
	furrows.draw(c, px, per_m, tick)


## Where a pad is drawn over the floor this tick: the spin's scrape it, from its first bite on.
func scrape(f: BossFight, at: Vector2, s: float) -> void:
	if not _on or not _in(f, ServoStrike.SPIN) or f.state == BossFight.State.WINDUP:
		return
	if f.state == BossFight.State.ACTIVE or f.t < ServoStrike.SPIN_TAIL:
		furrows.scrape(f.body.pos, at, s, f.attack.radius_m, f.now())
