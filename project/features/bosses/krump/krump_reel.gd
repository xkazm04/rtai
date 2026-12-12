class_name KrumpReel
extends RefCounted
## The suit's equivalent of the parried lunge (krump.json `stride.reel`, --boss-brain, n38 gap 4):
## perfect defence against one of its committed blows knocks the whole suit off balance. A parry
## of a blow in `parried` (the cross, the backhand: the arm is batted wide) or a roll whose
## i-frames meet a blow in `rolled` and outlast its window (the stomp: the slam lands on nothing
## and the ten tonnes keep going) makes him REEL: down for `down_s`, every hit worth `down_k` (the
## stance break's state, BossFight.knock_down), at most once per `cd_s`. A mashed guard or a roll
## at random does not do it: only the parry window, or i-frames on the blow's own tick from a roll
## begun `calm_s` or more after the one before it, in FRONT of him (through the slam he aimed at
## you; a hugger rolling about at his back is the backhand's, not a read).
## Sim state: hashed through KrumpMoves.write_state (only while on).

var reels: int = 0
var by_parry: int = 0
var by_roll: int = 0
var _cfg: Dictionary = {}
var _ready: int = 0
var _parry_seen: int = -1
var _roll_at: int = -1000000
var _roll_before: int = -1000000


func setup(cfg: Dictionary) -> void:
	_cfg = cfg


func on() -> bool:
	return not _cfg.is_empty()


## Once per tick after the fight stepped (KrumpHook). `parry_tick`: the tick Rivet last parried
## him (BossStance; -1 without the stance). True = he reels from this tick.
func step(f: BossFight, parry_tick: int) -> bool:
	if not on() or f.brain == null:
		return false
	if f.brain.seen.rolled:
		_roll_before = _roll_at
		_roll_at = f.now()
	if f.attack == null:
		return false
	var parried: bool = parry_tick == f.now() and parry_tick != _parry_seen
	_parry_seen = parry_tick
	var id: String = String(f.attack.id)
	var by: StringName = &""
	if parried and id in _ids("parried"):
		by = &"parry"
	elif slipped(f) and id in _ids("rolled") and calm_roll() and _front(f):
		by = &"roll"
	if by == &"" or f.now() < _ready:
		return false
	var k: float = BossAttack.opt(_cfg, "down_k", 1.0)
	if not f.knock_down(BossAttack.ticks(BossAttack.opt(_cfg, "down_s", 1.0)), k):
		return false
	_ready = f.now() + BossAttack.ticks(BossAttack.opt(_cfg, "cd_s", 0.0))
	reels += 1
	by_parry += 1 if by == &"parry" else 0
	by_roll += 1 if by == &"roll" else 0
	return true


## The blow's window closed this tick having met Rivet's i-frames and never landed.
static func slipped(f: BossFight) -> bool:
	return f.state == BossFight.State.RECOVER and f.t == 0 and f.was_met and not f.landed


## The roll that slipped the blow began calm_s or more after the roll before it.
func calm_roll() -> bool:
	return _roll_at - _roll_before >= BossAttack.ticks(BossAttack.opt(_cfg, "calm_s", 0.0))


func _front(f: BossFight) -> bool:
	var rel: Vector2 = f.brain.seen.rel
	return rel.length() > 0.01 and f.body.facing.dot(rel.normalized()) > 0.0


func _ids(key: String) -> Array:
	var v: Variant = _cfg.get(key, [])
	return v if v is Array else []


func telemetry() -> Dictionary:
	return {"reels": reels, "by_parry": by_parry, "by_roll": by_roll}


func write_state(out: StreamPeerBuffer) -> void:
	if not on():
		return
	out.put_32(reels)
	out.put_32(_ready)
