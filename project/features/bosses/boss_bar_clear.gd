class_name BossBarClear
extends RefCounted
## n45 bar-clear (`--bar-clear-n45`): the boss bar never hides the boss. While the boss, one of his
## helpers or Rivet is drawn where the paper hangs, BossBar pulls it up out of the picture and keeps
## his health and stance as a thin strip on the top edge (`k` 1); when the place has been free for
## FREE_TICKS it comes down again (`k` 0). It asks for more air to come down than to go up, so a
## boss at the paper's edge does not make it flutter. View only: reads the fight, steps on its tick.

const FLAG: String = "--bar-clear-n45"
## A body this near the paper (screen px) sends it up, and one this near keeps it up.
const NEAR_PX: float = 16.0
const FREE_PX: float = 70.0
const FREE_TICKS: int = 90
## The paper's way up and its slower way down (ticks).
const UP_TICKS: float = 8.0
const DOWN_TICKS: float = 20.0
## A helper's and Rivet's height (m), and half the width of any body as a share of its height.
const MAN_M: float = 2.2
const WIDE_K: float = 0.5
## A raised arm or crane reaches this far over the table's height (m). King's card is taller than
## his line says (7 m, KingBeats.STEP_HOP_M) and rides on a roof of 1.45 m.
const RAISED_M: float = 2.0
const KING_M: float = 7.5
## No boss is narrower than this to each side (the throne car, Servo's rack).
const BOSS_WIDE_M: float = 4.0

static var forced: int = -1

var hook: BossHook = null
## 0 = the whole paper, 1 = the strip.
var k: float = 0.0
var _up: bool = false
var _free: int = 0
var _tick: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


static func of(p_hook: BossHook) -> BossBarClear:
	if not on():
		return null
	var c: BossBarClear = BossBarClear.new()
	c.hook = p_hook
	return c


## Once a frame: `paper` is where the whole bar hangs, `world` turns sim metres into screen px.
func watch(paper: Rect2, world: Transform2D) -> void:
	var now: int = hook.fight.now()
	var ticks: int = now - _tick if _tick >= 0 and now >= _tick else 1
	_tick = now
	step(gap(paper, bodies(world)), ticks)


## `gap_px` from the paper to the nearest body, after `ticks` more of the fight.
func step(gap_px: float, ticks: int) -> void:
	if gap_px < NEAR_PX:
		_up = true
	_free = 0 if gap_px < (FREE_PX if _up else NEAR_PX) else _free + ticks
	if _free >= FREE_TICKS:
		_up = false
	var way: float = float(ticks) / (UP_TICKS if _up else DOWN_TICKS)
	k = move_toward(k, 1.0 if _up else 0.0, way)


## `k` eased at both ends: what the bar is drawn by.
func eased() -> float:
	return smoothstep(0.0, 1.0, k)


## Where everybody who matters is drawn, screen px.
func bodies(world: Transform2D) -> Array[Rect2]:
	var f: BossFight = hook.fight
	var tall: float = BossBody.shipped().drawn_h_m(
		f.spec.id, BossBody.phase_of(f), BossCam.BOSS_TOP_M
	)
	tall = maxf(tall, KING_M if f.spec.id == &"king" else 0.0) + RAISED_M
	var wide: float = maxf(tall * WIDE_K, BOSS_WIDE_M)
	var out: Array[Rect2] = [body_rect(world, f.body.pos, tall, wide)]
	out.append(body_rect(world, hook.rivet_pos(), MAN_M, MAN_M * WIDE_K))
	for g: BossFight in hook.adds.fights if hook.adds != null else []:
		if g.state != BossFight.State.DEFEATED:
			out.append(body_rect(world, g.body.pos, MAN_M, MAN_M * WIDE_K))
	return out


## A body `tall_m` high on its feet at `feet_m`, `wide_m` to each side.
static func body_rect(world: Transform2D, feet_m: Vector2, tall_m: float, wide_m: float) -> Rect2:
	var up: Vector2 = ViewMode.shared().lift_px(tall_m) / SimConst.PX_PER_M
	if up.is_zero_approx():
		up = Vector2(0.0, -tall_m)
	var side: Vector2 = Vector2(wide_m, 0.0)
	var foot: Rect2 = Rect2(world * (feet_m - side), Vector2.ZERO).expand(world * (feet_m + side))
	return foot.expand(world * (feet_m + up - side)).expand(world * (feet_m + up + side))


## The air between `paper` and the nearest of `all` (0 = one is under it).
static func gap(paper: Rect2, all: Array[Rect2]) -> float:
	var best: float = INF
	for r: Rect2 in all:
		var dx: float = maxf(r.position.x - paper.end.x, paper.position.x - r.end.x)
		var dy: float = maxf(r.position.y - paper.end.y, paper.position.y - r.end.y)
		best = minf(best, maxf(maxf(dx, dy), 0.0))
	return best
