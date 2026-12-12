class_name KrumpSlam
extends RefCounted
## The held slam (krump.json `stride.slam`, --boss-brain, n38 c9): the suit's answer to the gun
## at its feet, a Rivet who has not swung a blade for `quiet_s` and rolls through its stomp on
## the clock instead of on the slam. When `at_s` of a stomp's tell is left and that Rivet is
## already ROLLING in front of the suit inside the ring (+ `near_m`), the
## raised foot stays up for `hold_s` more: his i-frames run out before it comes down. It is told
## by the body (the sole stays up, the KrumpSuitSheet stomp pose), the ring is still where it
## locked (d8), and a Rivet who waits for the foot to fall and rolls on the slam passes it as
## before; walking out of the ring still works. Sim state: hashed through KrumpMoves.write_state.

var holds: int = 0
var worked: int = 0
## Ticks the foot still stays up.
var left: int = 0
var _cfg: Dictionary = {}
var _hp_at: float = -1.0
var _decided: bool = false
var _swing_at: int = -1000000


func setup(cfg: Dictionary) -> void:
	_cfg = cfg


func on() -> bool:
	return not _cfg.is_empty()


## Every tick before the fight's own step (the tell's clock already moved this tick).
func step(f: BossFight, read: BossRead) -> void:
	if not on():
		return
	if read.swinging:
		_swing_at = f.now()
	if f.state != BossFight.State.WINDUP or f.attack == null:
		if _hp_at >= 0.0 and f.state == BossFight.State.RECOVER:
			worked += int(read.hp_frac < _hp_at - 0.001)
			_hp_at = -1.0
		left = 0
		_decided = false
		return
	if left > 0:
		left -= 1
		f.t -= 1
		return
	var at: int = f.attack.windup - BossAttack.ticks(BossAttack.opt(_cfg, "at_s", 0.07))
	if _decided or f.t != at:
		return
	_decided = true
	if not String(f.attack.id) in _ids() or not rolling_in(f, read):
		return
	left = maxi(BossAttack.ticks(BossAttack.opt(_cfg, "hold_s", 0.3)), 1) - 1
	f.t -= 1
	holds += 1
	_hp_at = read.hp_frac


## Rivet is mid-roll, in front of the suit, inside its ring (+ near_m), and no blade of his for
## quiet_s (a gunner at its feet).
func rolling_in(f: BossFight, read: BossRead) -> bool:
	if not read.rolling or read.dist < 0.01:
		return false
	if f.now() - _swing_at < BossAttack.ticks(BossAttack.opt(_cfg, "quiet_s", 0.0)):
		return false
	var reach: float = f.attack.radius_m + BossAttack.opt(_cfg, "near_m", 0.0)
	return read.dist <= reach and f.body.facing.dot(read.rel / read.dist) > 0.0


func telemetry() -> Dictionary:
	return {"slam_holds": holds, "slam_worked": worked}


func write_state(out: StreamPeerBuffer) -> void:
	if not on():
		return
	out.put_32(left)
	out.put_32(holds)
	out.put_8(int(_decided))


func _ids() -> Array:
	var v: Variant = _cfg.get("ids", [])
	return v if v is Array else []
