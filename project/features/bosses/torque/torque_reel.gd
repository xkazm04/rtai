class_name TorqueReel
extends RefCounted
## n39 unify, round 4: Torque's reel (`--duel-stack`; boss_duel.json torque `perfect_hold_s` is its
## length). Before it his answer to a perfect parry was a breath he stood through, so the parry
## bought hp, never time. Now a perfect parry knocks him into a committed stumble he cannot breathe
## through: the first STUMBLE_TICKS he is driven STUMBLE_M back along the line the parry threw
## him, facing where he faced (he does not turn after Rivet), guard down, and the rest he hangs
## bent where he stopped. It holds his recovery open (BossFight RECOVER, the punish window open,
## BossDuelState STAGGERED / opened), so no ward, no breath and no tell can start in it. And his
## breath step is spent: from the reel until his next tell begins he cannot hop out of Rivet's
## chain (`winded`; TorqueMoves asks before a hop), so the window the parry bought is worked.
## For views (the bossart lane draws "Torque's reel" from this): TorqueReel.of(f), then
## active(), k() (1 on the parry easing to 0), stumbling(), `away` (the throw's direction) and
## `winded`.

## The stumble: how long he is driven back, and how far.
const STUMBLE_TICKS: int = 14
const STUMBLE_M: float = 0.5

## Ticks of the whole reel, ticks of it left (0 = not reeling), reels so far (telemetry).
var ticks: int = 0
var left: int = 0
var count: int = 0
## The unit direction the parry threw him (away from Rivet), and the facing he is frozen in.
var away: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
## From the reel until his next tell begins: no hop out of Rivet's chain.
var winded: bool = false


## His reel, or null for any other boss (views).
static func of(f: BossFight) -> TorqueReel:
	var m: TorqueMoves = f.moves as TorqueMoves
	return m.reel if m != null else null


## BossDefenceOwn's hand-over of a perfect parry's hold (`n` ticks): true when this is Torque
## and the reel began (the caller then sets his recovery back `n` ticks, as Kronk's).
static func begins(f: BossFight, n: int) -> bool:
	var reel: TorqueReel = of(f)
	if reel == null or n <= 0:
		return false
	var rivet: Vector2 = f.body.pos + (f.brain.seen.rel if f.brain != null else f.body.facing)
	reel.begin(f.body.pos - rivet, f.body.facing, n)
	return true


func begin(throw: Vector2, p_facing: Vector2, n: int) -> void:
	away = throw.normalized() if throw.length() > 0.01 else -p_facing
	facing = p_facing
	ticks = n
	left = n
	count += 1
	winded = true


## Every tick (TorqueDuel.watch): the stumble's step, the frozen facing; the reel ends with the
## recovery it holds open, and he has his feet back when his next tell begins.
func step(f: BossFight) -> void:
	if f.state == BossFight.State.WINDUP:
		winded = false
	if left <= 0:
		return
	if f.state != BossFight.State.RECOVER:
		left = 0
		return
	var i: int = ticks - left
	if i < STUMBLE_TICKS:
		f.body.pos += away * stumble_m(i)
	f.body.facing = facing
	left -= 1


## The stumble's metres on its tick `i`: fast out of the parry, dying away (they sum to STUMBLE_M).
static func stumble_m(i: int) -> float:
	var n: float = float(STUMBLE_TICKS)
	return STUMBLE_M * 2.0 * (n - float(i)) / (n * (n + 1.0))


func active() -> bool:
	return left > 0


## In the driven part of the reel.
func stumbling() -> bool:
	return left > 0 and ticks - left < STUMBLE_TICKS


## 1 on the parry easing to 0 at the reel's end; 0 = not reeling.
func k() -> float:
	return float(left) / float(ticks) if left > 0 and ticks > 0 else 0.0


## Nothing is written before his first reel, so the base's replay state is as it was.
func write_state(out: StreamPeerBuffer) -> void:
	if count == 0:
		return
	out.put_32(left)
	out.put_float(away.x)
	out.put_float(away.y)
	out.put_8(int(winded))
