class_name TorquePose
extends RefCounted
## A second pose on top of TorqueGait. The feet still plant at the same ground point.
## Tilt the shoulder line by shearing above the sole so neither foot goes through the
## floor. A turn changes the drawn octant, never the aim. All clocks are fight ticks.

const LOCK_SHARE: float = 0.5
const SET_TICKS: int = 7
const LOW: int = 1

var row: int = -1
var turn: float = 0.0
var height: float = 1.0
var width: float = 1.0
var lean: float = 0.0


func read(f: BossFight) -> void:
	row = -1
	turn = 0.0
	lean = 0.0
	width = 1.0
	height = 1.0
	if f.brain == null or f.attack == null:
		return
	if f.state == BossFight.State.WINDUP:
		_wind(f)


func bend() -> Transform2D:
	return Transform2D(Vector2(width, 0), Vector2(-lean, height), Vector2.ZERO)


## The attack sheet's row for the fight's state: draw-back, lock, strike, recovery, or -1.
static func base_row(f: BossFight) -> int:
	if f.attack == null:
		return -1
	match f.state:
		BossFight.State.WINDUP:
			var lock: int = ceili(float(f.attack.windup) * LOCK_SHARE)
			return CastCardPose.attack_frame(maxi(f.tell_left(), 1), lock, -1)
		BossFight.State.ACTIVE:
			return CastCardPose.attack_frame(0, 0, 0)
		BossFight.State.RECOVER:
			return CastCardPose.attack_frame(0, 0, f.t + 1)
	return -1


func _wind(f: BossFight) -> void:
	var a: BossAttack = f.attack
	var set_k: float = smoothstep(0.0, float(SET_TICKS), float(f.t))
	var tension: float = float(f.t) / float(a.windup)
	var load_k: float = 0.25 + 0.55 * set_k + 0.2 * tension
	var side: float = -1.0 if RigHeadCard.frame_of(f.aim.angle()).y == 1 else 1.0
	match a.id:
		&"jab":  # small and high, elbow in
			_load_weight(TorqueCard.TUCK, side, load_k, 0.12, 1.07)
		&"cross":  # long horizontal rear arm, weight back
			_load_weight(TorqueCard.REAR, side, load_k, -0.22, 0.9)
		&"hook":  # shoulder opens, high hand hangs out to the side
			_load_weight(TorqueCard.REAR, side, load_k, 0.2, 1.14)
			turn = side * PI * 0.25 * set_k
		&"rivet_punch":  # sit back over both heels and ratchet down
			_load_weight(TorqueCard.TUCK, side, load_k, -0.25, 0.70)
		&"lunge":  # sprinter in the blocks
			_load_weight(TorqueCard.REACH, side, load_k, 0.34, 0.76)
		&"rivet_burst":  # upright, barrel already levelled
			_load_weight(TorqueCard.REACH, side, load_k, -0.09, 1.12)
		TorqueMoves.SPIN:  # show the pack, winding against the live whirl
			_load_weight(TorqueCard.REAR, side, load_k, 0.07, 0.76)
			turn = -PI * (0.53 * set_k + 0.41 * tension)
		TorqueMoves.WALL_KICK:  # reach up, legs long
			_load_weight(LOW, side, load_k, -0.24, 1.19)
		&"feint":  # start the jab, drop the hand and pull away
			_load_weight(LOW if f.t >= 5 else TorqueCard.TUCK, side, set_k, -0.38, 0.98)


func _load_weight(cell: int, side: float, k: float, tilt: float, tall: float) -> void:
	row = cell
	lean = side * tilt * k
	height = lerpf(1.0, tall, k)
	width = 1.0 + (1.0 - height) * 0.52
