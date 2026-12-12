class_name KrumpTempo
extends RefCounted
## Krump's rhythm under --boss-brain (krump.json `tempo`, one row per phase; n37): pressure and
## breath, not an even stream of picks. He PRESSES for a burst of blows (rolled per press), then
## takes a BREATH: no blow starts, he gives ground to `back_m` and circles with his guard up; it
## is Rivet's turn. Two hits taken or shots fired at him end it (he answers at once), as does a
## Rivet beyond `far_m`: a breath is a duellist's turn, a kiter is pressed. A heavy blow that
## lands, and a Rivet he has just destroyed, get a longer breath (the vain general gloats): one
## missed read is never followed by the next blow in the same second, and a Rivet back from the
## hub is not rushed. Sim state: hashed through KrumpMoves.write_state.

## One blow that takes this much of Rivet's full health is "heavy": he gloats.
const HEAVY_FRAC: float = 0.17

var breaths: int = 0
var gloats: int = 0
var cut_short: int = 0
var kept_away: int = 0
var breath_ticks: int = 0
## Ticks of breath left (0 = pressing), and whether this one is a gloat (views).
var left: int = 0
var gloating: bool = false
var _cfg: Dictionary = {}
var _rng: RandomNumberGenerator = null
var _blows: int = 0
var _burst: int = 0
var _owed: int = 0
var _hurts: int = 0
var _hurt_seen: int = 0
var _hp: float = 1.0
var _side: float = 1.0


## `cfg`: one phase's row (burst [min, max], breath_s [min, max], gloat_s, back_m, hurt_end).
func setup(cfg: Dictionary, rng: RandomNumberGenerator) -> void:
	_cfg = cfg
	_rng = rng
	left = 0
	_owed = 0
	_blows = 0
	_burst = _roll("burst", 3.0)


func on() -> bool:
	return _rng != null and not _cfg.is_empty()


## A blow of his began (BossFight.attack_windup). A heavy one is the phrase's last beat: the
## burst ends on it (jab, cross, STOMP, breath), so nothing of his overlaps its landing.
func blow(heavy: bool = false) -> void:
	_blows = maxi(_blows + 1, _burst if heavy else 0)


## Every tick (any state): what his blows did to Rivet since the last one. `hp` = Rivet's health
## fraction now. A heavy hit or a death owes a gloat once he is free.
func watch(hp: float) -> void:
	if not on():
		return
	var lost: float = _hp - hp
	if hp <= 0.0 and _hp > 0.0 or lost >= HEAVY_FRAC:
		_owed = BossAttack.ticks(BossAttack.opt(_cfg, "gloat_s", 2.0))
	_hp = hp


## His IDLE step. True = he is breathing this tick (the caller starts no blow and moves him with
## step_back); false = he presses (the shared mover and picker run).
func breathing(f: BossFight, rivet_alive: bool, dist: float = 0.0, shot: bool = false) -> bool:
	if not on():
		return false
	if left <= 0 and (_owed > 0 or _blows >= _burst):
		_begin(f)
	if left > 0 and not gloating and dist > BossAttack.opt(_cfg, "far_m", INF):
		left = 0  # a Rivet who keeps away gets no breath: he is pressed
		kept_away += 1
	if left <= 0:
		return false
	if not rivet_alive:
		return true  # he waits over the body; the breath runs from the respawn
	left -= 1
	breath_ticks += 1
	_hurts += 1 if f.body.hurt_tick != _hurt_seen or shot else 0  # a shot at him counts
	_hurt_seen = f.body.hurt_tick
	if _hurts >= roundi(BossAttack.opt(_cfg, "hurt_end", 2.0)):
		left = 0
		cut_short += 1
	return left > 0


## The breath's footwork: back off to back_m facing Rivet, and drift round him.
func step_back(f: BossFight, brain: BossBrain) -> void:
	f.body.pos += back_vel(f, brain) * SimClock.TICK_DT


## The breath's velocity (m/s), turning him to face Rivet: zero while he gloats (he stands and
## crows), else back off to back_m and drift round him (KrumpSuit eases the suit into it, n38).
func back_vel(f: BossFight, brain: BossBrain) -> Vector2:
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	brain.mover.face(f, brain, to)
	if gloating:
		return Vector2.ZERO
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	var move: Vector2 = to.orthogonal() * _side * 0.35
	if read.dist < BossAttack.opt(_cfg, "back_m", 5.0):
		move -= to * 0.6
	return move * mps


func telemetry() -> Dictionary:
	return {
		"breaths": breaths, "gloats": gloats, "cut_short": cut_short, "breath_ticks": breath_ticks
	}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(left)
	out.put_32(_blows)
	out.put_32(_burst)
	out.put_32(_owed)
	out.put_32(_hurts)


func _begin(f: BossFight) -> void:
	gloating = _owed > 0
	left = _owed if gloating else BossAttack.ticks(_roll_s("breath_s", 1.5))
	breaths += 1
	gloats += 1 if gloating else 0
	_owed = 0
	_blows = 0
	_hurts = 0
	_hurt_seen = f.body.hurt_tick
	_burst = _roll("burst", 3.0)
	_side = -_side


## A whole number from the row's [min, max] pair.
func _roll(key: String, fallback: float) -> int:
	var pair: Vector2 = _pair(key, fallback)
	return _rng.randi_range(roundi(pair.x), roundi(pair.y))


## Seconds from the row's [min, max] pair.
func _roll_s(key: String, fallback: float) -> float:
	var pair: Vector2 = _pair(key, fallback)
	return _rng.randf_range(pair.x, pair.y)


func _pair(key: String, fallback: float) -> Vector2:
	var v: Variant = _cfg.get(key)
	if v is Array:
		var a: Array = v
		if a.size() == 2 and a[0] is float and a[1] is float:
			var lo: float = a[0]
			var hi: float = a[1]
			return Vector2(lo, hi)
	return Vector2(fallback, fallback)
