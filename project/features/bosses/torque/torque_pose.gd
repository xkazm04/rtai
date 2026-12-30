class_name TorquePose
extends RefCounted
## A second pose on top of TorqueGait. The feet still plant at the same ground point.
## Tilt the shoulder line by shearing above the sole so neither foot goes through the
## floor. A turn changes the drawn octant, never the aim. All clocks are fight ticks.

const LOCK_SHARE: float = 0.5
const SET_TICKS: int = 7
const LOW: int = 1
## The spin wind's squash: the n38 rear cell is pressed to 0.76; under --boss-poses the wind has
## a cell of its own (TorqueActs.SPIN_WIND, a crane stance) that the squash flattened: 0.93.
const SPIN_TALL: Array[float] = [0.76, 0.93]

var row: int = -1
var turn: float = 0.0
var height: float = 1.0
var width: float = 1.0
var lean: float = 0.0
var showing_opening: bool = false


func read(f: BossFight) -> void:
	_read(f)
	if f.brain != null and TorqueLowFists.on():
		TorqueLowFists.repose(self, f)
		if f.state == BossFight.State.IDLE:
			_rock(f)  # a hit between blows throws his weight: the flinch drawing lifts a fist


func _read(f: BossFight) -> void:
	row = -1
	showing_opening = false
	turn = 0.0
	lean = 0.0
	width = 1.0
	height = 1.0
	if f.brain == null:
		return
	if f.state == BossFight.State.IDLE:
		var m: TorqueMoves = f.moves as TorqueMoves
		if m != null and m.reeling():
			height -= 0.14 * smoothstep(0.0, 12.0, float(m.phrase.left))
			_rock(f)
		else:
			_wait(f, m)
		return
	if f.attack == null:
		return
	var side: float = -1.0 if RigHeadCard.frame_of(f.aim.angle()).y == 1 else 1.0
	match f.state:
		BossFight.State.WINDUP:
			_wind(f, side)
			if f.locked:
				_commit(f, side)
		BossFight.State.ACTIVE:
			_strike(f, side)
		BossFight.State.RECOVER:
			_recover(f, side)
			if f.attack.damage > 0.0:
				_rock(f)


## The held-out arm in the hurt drawing looks like another strike. Keep the
## opening visible and throw his weight along the hit instead.
func _rock(f: BossFight) -> void:
	showing_opening = true
	var age: int = f.now() - f.body.hurt_tick
	var kick: float = 1.0 - smoothstep(0.0, 6.0, float(age))
	lean += 0.14 * f.body.hurt_dir.x * kick
	height *= 1.0 - 0.08 * kick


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


## Between blows he leans back, bringing his guard up to his chin.
## Ease down before he may pick another blow. No fake plant, even under a hit.
func _wait(f: BossFight, moves: TorqueMoves) -> void:
	if moves == null or moves.phrase == null or moves.phrase.hold <= 0:
		return
	if moves.squaring_up(f) or moves.heat.state == TorqueHeat.State.VENT:
		return
	var side: float = -1.0 if RigHeadCard.frame_of(f.body.facing.angle()).y == 1 else 1.0
	var rise: float = smoothstep(0.0, 4.0, float(f.t))
	var brace: float = rise * smoothstep(0.0, 6.0, float(moves.phrase.hold))
	_load_weight(TorqueCard.TUCK, side, brace, -0.17, 1.19)


func _wind(f: BossFight, side: float) -> void:
	var a: BossAttack = f.attack
	var low: bool = TorqueLowFists.on() and TorqueTells.LOAD.has(a.id)
	var set_k: float = smoothstep(0.0, float(SET_TICKS), float(f.t))
	var tension: float = float(f.t) / float(a.windup)
	var load_k: float = 0.25 + 0.55 * set_k + 0.2 * tension
	if low:  # n45: an arm drawn back for each of them
		var to: Vector2 = TorqueTells.load_of(f, Vector2(0.0, 1.0))
		_load_weight(TorqueCard.REAR, side, load_k, to.x, to.y)
		return
	match a.id:
		&"jab", TorqueShove.ID:  # small and high, elbow in (n40: the shove too)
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
			_load_weight(TorqueCard.REAR, side, load_k, 0.07, SPIN_TALL[int(BossPoseFlag.on())])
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


## At lock his weight catches for a beat. The hand starts travelling only in the last
## few ticks. A pulled jab never gets either the plant or the extension.
func _commit(f: BossFight, side: float) -> void:
	var left: int = f.tell_left()
	var age: int = f.attack.lock - left
	if f.attack.id == &"feint":
		_load_weight(LOW, side, float(left) / float(f.attack.lock), -0.38, 0.98)
		return
	var catch_k: float = 1.0 - smoothstep(0.0, 5.0, float(age))
	var release: float = 1.0 - smoothstep(0.0, 7.0, float(left))
	height -= 0.09 * catch_k
	width += 0.045 * catch_k
	lean -= side * 0.06 * catch_k
	if f.attack.id == TorqueMoves.SPIN:
		turn *= smoothstep(0.0, 12.0, float(left))
	else:
		turn *= 1.0 - release
	lean = lerpf(lean, side * _drive(f.attack.id), release)
	height = lerpf(height, _reach(f.attack.id), release)
	width = lerpf(width, 1.0, release)
	if left <= 4 and f.attack.id in [&"cross", &"hook", &"rivet_punch"]:
		row = LOW


## Extend through the first active frame, settle into the stance while the blow lives.
func _strike(f: BossFight, side: float) -> void:
	if f.attack.id == &"feint":
		row = TorqueCard.TUCK
		return
	var peak: float = 1.0 - smoothstep(0.0, float(f.attack.active), float(f.t))
	row = TorqueCard.REACH
	lean = side * _drive(f.attack.id) * (0.45 + 0.55 * peak)
	height = lerpf(1.0, _reach(f.attack.id), peak)
	if f.attack.id == TorqueMoves.BURST:
		lean -= side * 0.12 * sin(PI * float(f.t) / 3.0)


## Leave the arm low and the chest open. A whiff folds deeper than a hit.
func _recover(f: BossFight, side: float) -> void:
	var t: float = float(f.t) / float(maxi(f.attack.recovery, 1))
	var reset: float = smoothstep(0.52, 1.0, t)
	var dip: float = smoothstep(0.0, 0.25, t) * (1.0 - reset)
	var heavy: bool = f.attack.tier == &"heavy"
	row = LOW if reset < 0.5 and f.attack.damage > 0.0 else TorqueCard.TUCK
	height -= (0.21 if heavy else 0.12) * dip
	lean = side * (0.12 if f.landed else 0.23) * (1.0 - reset)


static func _drive(id: StringName) -> float:
	match id:
		&"rivet_punch", TorqueShove.ID:
			return 0.34
		TorqueMoves.SPIN, TorqueMoves.WALL_KICK, TorqueMoves.BURST:
			return 0.0
		&"lunge":
			return 0.14
	return 0.23


static func _reach(id: StringName) -> float:
	match id:
		TorqueMoves.WALL_KICK:
			return 0.72
		&"lunge", TorqueMoves.SPIN:
			return 0.86
		&"rivet_punch":
			return 1.09
	return 1.0
