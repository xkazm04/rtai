class_name TorqueWard
extends RefCounted
## Torque's forearms against a gun (--boss-brain only; torque.json `ward`). A duellist who is not
## committed to a blow keeps his rivet-gun forearms up: a round that meets him from the front
## while he stands ready (between blows, not dazed, not rebuffed, not venting) is turned on the
## steel and takes only ward_k of its damage. It is his own move and it shows (the guard pose, a
## spark): shoot him in a tell, in a recovery, in the vent, from behind, or put the gun away. A
## blade is never warded (Rivet's swing lowers nothing: the ward reads his hands).

var tuning: TorqueTuning
var up: bool = false
var turned: int = 0
## The tick of the last round turned on the forearms (views).
var turn_tick: int = -1000000
var _hurt_seen: int = -1000000


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


## Once per tick, before the fight's own step. `open`: he is rebuffed or hopping; `venting`: he
## stands in his own steam and every hit takes heat.vent_k of its damage (the cash-in).
func step(f: BossFight, read: BossRead, open: bool, venting: bool = false) -> void:
	if up and f.body.hurt_tick > _hurt_seen:
		turned += 1
		turn_tick = f.body.hurt_tick
	_hurt_seen = f.body.hurt_tick
	up = not (open or venting) and stands_ready(f) and faces(f.body.facing, read, tuning.ward_deg)
	up = up and not (read.swinging or read.winding)
	f.body.damage_k = tuning.ward_k if up else (tuning.vent_k if venting else 1.0)


## Between blows and on his feet.
static func stands_ready(f: BossFight) -> bool:
	return f.state == BossFight.State.IDLE and f.dazed == 0


## Rivet is inside the front cone (half-angle `deg`) of `facing`.
static func faces(facing: Vector2, read: BossRead, deg: float) -> bool:
	if read.dist <= 0.01:
		return true
	return facing.dot(read.rel / read.dist) >= cos(deg_to_rad(deg))


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(int(up))
	out.put_32(turned)
