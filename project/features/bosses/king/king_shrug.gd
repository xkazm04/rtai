class_name KingShrug
extends RefCounted
## n38 gap 4, the King's side (--boss-brain, on foot; king.json `defence.shrug`): a stream of hits
## does not hold him. Rivet's blows never cancel his (the engine's rule), but between his blows a
## Rivet in his face or at his back could chain hits into him until his stance broke. Now, when
## `hits` close hits land within `within_s` while he is free (between blows, or in a recovery past
## its punish window and not staggered), he breaks out with `row` (a quick, told shove round his
## body: the guard takes it, a parry turns it, a step out slips it). Once per `cd_s`. Hits in his
## stagger or while he is down never count: those windows were earned.

var row: StringName = &""
## Hits that count are landed with Rivet this close (m): a stream from the blade, not a gun.
var near_m: float = 3.5
var hits: int = 0
var within: int = 0
var cd: int = 0
var breakouts: int = 0
var _times: Array[int] = []
var _seen: int = -1
var _primed: bool = false
var _ready_at: int = 0


func _init(cfg: Dictionary = {}) -> void:
	row = StringName(str(cfg.get("row", "")))
	hits = int(BossAttack.opt(cfg, "hits", 0.0))
	within = BossAttack.ticks(BossAttack.opt(cfg, "within_s", 0.0))
	cd = BossAttack.ticks(BossAttack.opt(cfg, "cd_s", 0.0))
	near_m = BossAttack.opt(cfg, "near_m", near_m)


## Every tick on foot, before the fight's own step. True when he broke out this tick.
func tick(f: BossFight, earned: bool) -> bool:
	var now: int = f.now()
	var struck: bool = _primed and f.body.hurt_tick > _seen
	_seen = f.body.hurt_tick
	_primed = true
	if row == &"" or f.brain == null or not f.spec.attacks.has(row):
		return false
	var near: bool = f.brain.seen.dist <= near_m
	if struck and near and not earned and f.state != BossFight.State.DOWN:
		_times.append(now)
	while not _times.is_empty() and now - _times[0] > within:
		_times.pop_front()
	if _times.size() < hits or now < _ready_at or not may_break(f, earned):
		return false
	_times.clear()
	_ready_at = now + cd
	breakouts += 1
	f.begin(f.spec.attacks[row], f.body.pos + f.brain.seen.rel)
	return true


## He may break out now: between blows, or in a recovery past its punish window (not staggered).
static func may_break(f: BossFight, earned: bool) -> bool:
	if earned:
		return false
	if f.state == BossFight.State.IDLE:
		return true
	return f.state == BossFight.State.RECOVER and f.t > f.attack.punish


func telemetry() -> Dictionary:
	return {"breakouts": breakouts}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_times.size())
	out.put_32(_ready_at)
	out.put_32(_seen)
