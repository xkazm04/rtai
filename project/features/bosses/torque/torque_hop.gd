class_name TorqueHop
extends RefCounted
## Torque's hop out of a blade (torque.json `hop`): Rivet swinging inside hop.inside_m of his
## skin for hop.after_s (the chain's first hit can land), the hop off its cooldown and he not
## rebuffed: he hops hop.m away at hop.mps, so the chain's next hit is a whiff his lunge
## punishes. Mostly straight back; under --boss-brain's phrases sometimes a slip to Rivet's flank.

var tuning: TorqueTuning
var count: int = 0
var left: int = 0
var ready: int = 0
var swung: int = 0
## The hop's turn off the straight line back (radians).
var turn: float = 0.0


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


func hopping() -> bool:
	return left > 0


## One tick of a hop in flight: away from Rivet, turned by `turn`, facing him.
func fly(f: BossFight, read: BossRead) -> void:
	left -= 1
	var back: Vector2 = -read.rel / read.dist if read.dist > 0.01 else -f.body.facing
	f.body.pos += back.rotated(turn) * tuning.hop_mps * SimClock.TICK_DT
	f.body.facing = -back


## Rivet has been swinging in his face long enough and the hop is ready (`held`: he may not hop:
## rebuffed). Counts the swing either way.
func wants(f: BossFight, read: BossRead, held: bool) -> bool:
	var close: bool = read.dist - f.body.radius_m <= tuning.hop_inside_m
	swung = swung + 1 if read.swinging and close else 0
	return swung > tuning.hop_after and f.now() >= ready and not held


## The hop begins on tick `now`: `hot` shortens its cooldown, `p_turn` is its slip (0 = back).
func begin(now: int, hot: bool, p_turn: float) -> void:
	left = BossAttack.ticks(tuning.hop_m / tuning.hop_mps)
	turn = p_turn
	var cd: float = float(tuning.hop_cd) * (tuning.hop_hot_cd_k if hot else 1.0)
	ready = now + left + roundi(cd)
	count += 1


## The three fields the replay hash has always carried (the turn is hashed with the phrase).
func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(left)
	out.put_32(ready)
	out.put_32(swung)
