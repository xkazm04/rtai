class_name HudSeeCalm
extends RefCounted
## n45 card-steady: when the city's health card turns see-through. HudSee answers every tick with
## the feet points; a foe stepping in and out of its pad made the card flicker. Here only drawn
## bodies count (Rivet, a living foe of his fight, the boss bar's boxes: BossBarClear.body_rect):
## the card gives way at once to Rivet or a blow coming, to a foe merely standing there after
## ENTER_TICKS, and comes back only when the place has been free for HOLD_TICKS. View only.

## A body this near the card (screen px) counts as under it; once see-through, this near keeps it.
const NEAR_PX: float = 4.0
const FREE_PX: float = 48.0
## A man walking past is under it for less than this.
const ENTER_TICKS: int = 15
const HOLD_TICKS: int = 90
## The way out of the way, and the slower way back (ticks).
const OUT_TICKS: float = 12.0
const BACK_TICKS: float = 24.0

var alpha: float = 1.0
var see: bool = false
var _under: int = 0
var _free: int = 0


## `gap_px` from the card to the nearest body, `urgent` when that is Rivet's or a striking foe's;
## `ticks` of the fight since the last step (0: a drawn frame between two ticks).
func step(gap_px: float, urgent: bool, ticks: int) -> void:
	_under = _under + ticks if gap_px < NEAR_PX else 0
	if gap_px < NEAR_PX and (urgent or _under >= ENTER_TICKS):
		see = true
	_free = 0 if gap_px < (FREE_PX if see else NEAR_PX) else _free + ticks
	if _free >= HOLD_TICKS:
		see = false
	var way: float = float(ticks) / (OUT_TICKS if see else BACK_TICKS)
	alpha = move_toward(alpha, HudSee.SEE_A if see else 1.0, (1.0 - HudSee.SEE_A) * way)


## A card that comes, comes solid.
func reset() -> void:
	alpha = 1.0
	see = false
	_under = 0
	_free = 0


## The city's answer for `card`: the gap to the nearest body that matters, and whether it is
## urgent, as HudVitals.under_of takes it. `figures` is the node the fighters are drawn on, at
## `px_per_m` of its own units to the metre.
static func watcher(arena: CombatArena, figures: CanvasItem, px_per_m: float) -> Callable:
	return func(card: Rect2) -> Vector2:
		var canvas: Transform2D = figures.get_global_transform_with_canvas()
		var world: Transform2D = canvas.scaled_local(Vector2.ONE * px_per_m)
		return of_bodies(card, world, arena.rivet, arena.hostiles)


## x: the gap (screen px, INF with nobody), y: 1 when an urgent body is under the card.
static func of_bodies(
	card: Rect2, world: Transform2D, rivet: Fighter, foes: Array[Fighter]
) -> Vector2:
	var best: float = _gap_to(card, world, rivet)
	var urgent: bool = best < NEAR_PX
	for f: Fighter in foes:
		if not f.alive():
			continue
		var gap: float = _gap_to(card, world, f)
		best = minf(best, gap)
		urgent = urgent or (gap < NEAR_PX and striking(f))
	return Vector2(best, 1.0 if urgent else 0.0)


## A blow or a round on its way from `f`.
static func striking(f: Fighter) -> bool:
	return f.swing_left > 0 or f.tell_left > 0 or f.burst_left > 0


static func _gap_to(card: Rect2, world: Transform2D, f: Fighter) -> float:
	var tall: float = BossBarClear.MAN_M
	var body: Rect2 = BossBarClear.body_rect(world, f.pos, tall, tall * BossBarClear.WIDE_K)
	return BossBarClear.gap(card, [body] as Array[Rect2])
