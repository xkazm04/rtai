class_name KrumpBeat
extends RefCounted
## The held beat of the general's fencing (krump.json fence.beat, --boss-brain, n37). A cut of
## `ids` is sometimes held at the top of its tell: when `at_s` of the tell is left he stops, the
## blade cocked (the view glints it), for `hold_s` [min, max], then cuts. The target stays where
## it locked (the d8 rule) and the blow is told as before: a raised guard still blocks it, and a
## player who waits for the cut can parry it; a parry timed off the tell's length alone misses.
## He learns: a held cut that cost Rivet hp makes the next more likely (`learn`), one that did
## not makes it rarer, inside `p` [min, max]. Sim state: hashed through KrumpFence.write_state.

var held: int = 0
var worked: int = 0
## Ticks the hold still runs (the view's glint).
var left: int = 0
## The chance the next cut of `ids` is held.
var p: float = 0.0
var _cfg: Dictionary = {}
var _rng: RandomNumberGenerator = null
var _decided: bool = false
var _holding: bool = false
var _hp_at: float = 0.0


func setup(cfg: Dictionary, rng: RandomNumberGenerator) -> void:
	_cfg = cfg
	_rng = rng
	var range_p: Vector2 = _pair("p", 0.0)
	p = clampf(BossAttack.opt(cfg, "p_start", 0.0), range_p.x, range_p.y)


func on() -> bool:
	return _rng != null and not _cfg.is_empty()


## Every tick after the fight moved its clock (KrumpMoves.tick): a held tell stands still.
## `rivet_hp`: Rivet's hp share now (what a held cut is judged by).
func step(f: BossFight, rivet_hp: float) -> void:
	if not on():
		return
	var mind: BossMind = BossMind.of(f)
	if mind != null:  # n43: how often he holds follows the shared read of the player's count
		var often: Vector2 = _pair("p", 0.0)
		p = lerpf(often.x, often.y, mind.sees.on_count())
		if mind.bet.kind == BossBet.HOLD:  # this blow's beat is held by the bet: he shows it
			left = mind.bet.left
			_decided = true
			return
	if f.state != BossFight.State.WINDUP or f.attack == null:
		if _holding and f.state == BossFight.State.RECOVER:
			_judge(rivet_hp)
		_decided = f.state == BossFight.State.ACTIVE and _decided
		left = 0
		return
	if left > 0:
		left -= 1
		f.t -= 1
		return
	var at: int = f.attack.windup - BossAttack.ticks(BossAttack.opt(_cfg, "at_s", 0.07))
	if _decided or f.t != at:
		return
	_decided = true
	_holding = false
	if not _ids().has(String(f.attack.id)) or _rng.randf() >= p:
		return
	var hold: Vector2 = _pair("hold_s", 0.25)
	left = maxi(BossAttack.ticks(_rng.randf_range(hold.x, hold.y)), 1) - 1
	f.t -= 1
	held += 1
	_holding = true
	_hp_at = rivet_hp


func telemetry() -> Dictionary:
	return {"held": held, "worked": worked, "p": snappedf(p, 0.01)}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(left)
	out.put_float(p)
	out.put_u8(int(_decided) | int(_holding) << 1)


## The held cut is over: it cost Rivet hp (it comes back more) or it did not (rarer).
func _judge(rivet_hp: float) -> void:
	_holding = false
	var range_p: Vector2 = _pair("p", 0.0)
	var k: float = BossAttack.opt(_cfg, "learn", 0.0)
	var hit: bool = rivet_hp < _hp_at - 0.001
	worked += int(hit)
	p = clampf(p + (k if hit else -k), range_p.x, range_p.y)  # step() overrides it under n43


func _ids() -> Array:
	var v: Variant = _cfg.get("ids", [])
	return v if v is Array else []


func _pair(key: String, fallback: float) -> Vector2:
	var v: Variant = _cfg.get(key)
	if v is Array:
		var a: Array = v
		if a.size() == 2 and a[0] is float and a[1] is float:
			var lo: float = a[0]
			var hi: float = a[1]
			return Vector2(lo, hi)
	return Vector2(fallback, fallback)
