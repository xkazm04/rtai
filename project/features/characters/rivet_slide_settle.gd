class_name RivetSlideSettle
extends RefCounted
## n44 slide: what keeps a held drawing alive. RivetDodge.placed calls apply() on the card it has
## just put down: every pose arrives with its weight (a squash that springs out in a few ticks),
## and through the long slide he rattles over the road, is drawn out along his way while he is fast,
## and rocks about the point he slides on, from his back toward his boot as he loses speed.
## Whole-card, a fixed function of the tick, bounded.

const MOVE: StringName = &"slide"
## How flat a pose lands (share of its height), and how fast that springs out (ticks).
const SQUASH: PackedFloat32Array = [-0.05, 0.10, 0.05, 0.05]
const SPRING: float = 2.2
## The slide pose rocks from FROM to TO radians going straight across the screen, and by YAW of that
## the other way going straight up or down it.
const TIP_FROM: float = -0.10
const TIP_TO: float = 0.05
const YAW: float = 0.7
const STRETCH: float = 0.06
const RATTLE_PX: float = 1.0
## He unfolds through the rise, and his stride takes over on its lowest cell (hose arm back, claw
## forward, as in the last drawing), so his head does not jump.
const GROW: float = 0.12
const OUT_PHASE: float = 0.38
const OUT: StringName = &"rivet_slide_out"
const OUT_TICKS: int = 12


static func apply(rig: CutRig, dodge: RivetDodge, card: Sprite2D) -> void:
	if dodge.move.id != MOVE:
		return
	var tick: int = dodge.tick(rig)
	settle(card, dodge.move, tick, dodge.along)
	if dodge.move.col(tick) == dodge.move.cols - 1:
		rig.set_meta(RivetWalk.META_PH, OUT_PHASE)
		rig.set_meta(OUT, rig.t_alive)


## True just after a slide: he comes out of it running, though the recovery holds him to a walk's
## speed for a few ticks (RivetWalk would stand him up in between).
static func runs_out(rig: CutRig) -> bool:
	var left: float = rig.get_meta(OUT, -INF)
	var age: float = rig.t_alive - left
	return age >= 0.0 and age <= OUT_TICKS * SimClock.TICK_DT


## The card at `tick` of a slide along the unit way `along`.
static func settle(card: Sprite2D, move: RivetDodgeMove, tick: int, along: Vector2) -> void:
	var pose: int = move.col(tick)
	var since: int = tick - move.starts(pose)
	var through: float = clampf(float(since) / move.hold(pose), 0.0, 1.0)
	var flat: float = SQUASH[mini(pose, SQUASH.size() - 1)] * exp(-since / SPRING)
	if pose == move.cols - 1:
		flat -= GROW * through
	card.global_scale *= Vector2(1.0 + flat * 0.6, 1.0 - flat)
	if pose != 1:
		return
	card.global_scale *= Vector2.ONE + along.abs() * STRETCH * (1.0 - through)
	card.global_rotation = lerpf(TIP_FROM, TIP_TO, through) * (along.x - along.y * YAW)
	if not MotionPolicy.reduced():
		var way: float = 1.0 if since % 2 == 0 else -1.0
		card.global_position.y += way * RATTLE_PX * (1.0 - through)
