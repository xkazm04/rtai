class_name KingTrack
extends RefCounted
## n38 gap 2 (--boss-brain, on foot; king.json `aim.track`): he answers where Rivet goes in a tell.
## Verified in the base: bosses.json `aim_lock_at_windup` (owner d8) sets every row's lock to its
## whole windup, and BossBrain.idle locks led rows on the tell's first tick, so all his blows on
## foot (the jabs, the crush, the slams, the charge, the coin toss) were committed 0.5-0.95 s before
## they landed; a Rivet who stepped aside was lost and he stood out the tell and its recovery. Now
## (the owner's n38 gap 2: d8 holds AT the lock) a led tell's aim tracks Rivet plus his lead at the
## body's turn rate until `lock_s` (per row: `rows`) before the blow, and is fixed from there. Each
## tracking tick unlocks the fight before its step (BossFight tracks through
## BossMoves.track_target, then locks again). A Rivet who leaves the blow's reach before the lock
## makes him drop it (back to his feet: chase, dash, another pick). The gauge counts his dead
## stands (with or without the tracking, for the A/B): idle and still with Rivet in reach, or with
## Rivet getting away.

## Still: slower than this (m/s) on a tick.
const STILL_MPS: float = 0.5
## In reach (m) for the stand gauge: his jab's pick range.
const REACH_M: float = 4.4
## Getting away (m): past his dash's trigger.
const AWAY_M: float = 9.0
## A tracked tell counts as turned past this (rad) between its start and its lock.
const TURNED_RAD: float = 0.35

var on: bool = false
## n38 c8: the throne-car's led tells track too (the ram's nose and the cannon follow Rivet).
var car: bool = false
## The lock (ticks before the blow), and per-row locks (id -> ticks).
var lock_t: int = 18
var rows: Dictionary[StringName, int] = {}
## A blow is dropped when Rivet is farther than its reach x reach_k before the lock.
var reach_k: float = 1.2
var tracked: int = 0
## Tracked tells whose aim turned more than TURNED_RAD before the lock.
var turned: int = 0
var dropped: int = 0
var stand_reach: int = 0
var stand_away: int = 0
var _from: Vector2 = Vector2.ZERO
var _was_at: Vector2 = Vector2.INF


func _init(cfg: Dictionary = {}) -> void:
	on = not cfg.is_empty()
	reach_k = BossAttack.opt(cfg, "reach_k", reach_k)
	car = cfg.get("car", false) == true
	lock_t = BossAttack.ticks(BossAttack.opt(cfg, "lock_s", 0.3))
	var per: Dictionary = BossAttack.opt_object(cfg, "rows")
	for id: Variant in per:
		rows[StringName(str(id))] = BossAttack.ticks(BossAttack.opt(per, str(id), 0.3))


## The tick of `a`'s tell at which its aim locks (the body's "set": KingCoil shows it).
func lock_at(a: BossAttack) -> int:
	var t: int = rows.get(a.id, lock_t)
	return maxi(a.windup - mini(t, a.windup), 0)


## The King's tell is still tracking this tick (render: before the step's re-lock).
static func tracking(f: BossFight) -> bool:
	var km: KingMoves = f.moves as KingMoves
	var a: BossAttack = f.attack
	if km == null or not km.track.on or a == null or f.brain == null or a.lead <= 0:
		return false
	return f.state == BossFight.State.WINDUP and f.t < km.track.lock_at(a)


## The tick his tell's body sets (the lock; KingCoil): the King's own lock, tracked or not.
static func set_at(f: BossFight) -> int:
	var km: KingMoves = f.moves as KingMoves
	var a: BossAttack = f.attack
	return km.track.lock_at(a) if km != null and a != null else 0


## How far the blow `a` reaches from where he stands (m).
static func reach_of(a: BossAttack) -> float:
	if a.shape == BossAttack.Shape.CIRCLE:
		return a.leap_m + a.radius_m
	return a.range_m


## Every tick on foot, before the fight's own step: while a led tell is before its lock, unlock it
## (the fight tracks it this step), or drop it if Rivet has left its reach; count dead stands.
func tick(f: BossFight) -> void:
	_gauge(f)
	var a: BossAttack = f.attack
	if not on or f.brain == null or a == null or f.state != BossFight.State.WINDUP or a.lead <= 0:
		return
	var at: int = lock_at(a)
	if f.t == 1:
		_from = f.aim
		tracked += 1 if at > 1 else 0
	if f.t >= at:
		if f.t == at and absf(_from.angle_to(f.aim)) > TURNED_RAD:
			turned += 1
		return
	if f.brain.seen.dist > reach_of(a) * reach_k:
		_drop(f)
		return
	f.locked = false  # BossFight tracks it this step (track_target), then locks it again


## Where a tracking tell looks this tick: Rivet plus the row's lead; round a circling Rivet the
## part of his velocity that goes round the King is led over the rest of the tell (KingLead).
func target(f: BossFight, rivet: Vector2, lead: KingLead) -> Vector2:
	var a: BossAttack = f.attack
	if not on or f.brain == null or a == null or a.lead <= 0:
		return rivet
	var s: BossRead = f.brain.seen
	var k: float = lead.orbit_k if lead.circling(f) else 0.0
	var rest: int = maxi(a.windup - f.t, 0)
	var round_t: int = maxi(a.lead, roundi(float(rest) * k))
	var rel: Vector2 = rivet - f.body.pos
	var n: Vector2 = rel.normalized() if rel.length() > 0.01 else Vector2.ZERO
	var radial: Vector2 = n * s.vel.dot(n)
	var dt: float = SimClock.TICK_DT
	return rivet + radial * float(a.lead) * dt + (s.vel - radial) * float(round_t) * dt


## Rivet left the blow's reach before it locked: he drops it and is on his feet again.
func _drop(f: BossFight) -> void:
	dropped += 1
	f.state = BossFight.State.IDLE
	f.t = 0
	f.brain.chain_from = &""


func _gauge(f: BossFight) -> void:
	var at: Vector2 = f.body.pos
	var mps: float = at.distance_to(_was_at) / SimClock.TICK_DT if _was_at != Vector2.INF else 0.0
	_was_at = at
	var km: KingMoves = f.moves as KingMoves
	var riding: bool = km == null or km.car_at == Vector2.INF  # the gauge is the duel on foot's
	if riding or f.brain == null or f.state != BossFight.State.IDLE or mps >= STILL_MPS:
		return
	var dist: float = f.brain.seen.dist
	stand_reach += 1 if dist <= REACH_M else 0
	stand_away += 1 if dist >= AWAY_M else 0


func telemetry() -> Dictionary:
	return {
		"tracked": tracked,
		"turned": turned,
		"dropped": dropped,
		"stand_reach": stand_reach,
		"stand_away": stand_away
	}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(tracked + turned * 7 + dropped * 131)
	out.put_float(_from.angle())
