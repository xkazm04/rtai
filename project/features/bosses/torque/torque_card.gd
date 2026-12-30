class_name TorqueCard
extends FoeThugCardView
## Torque's standing body under a pitched view: a facing card on the robot thug's cells (his own
## sheets when TorqueWardrobe finds them, else the thug's), posed from the fight. Lives in a holder
## at the cast's 32 px/m. Grounding (n37): the sheet walks in its own full-size space and the
## drawing is scaled back about the world origin, so stride and planted sole fit his size; beyond a
## prowl TorqueGait lifts, leans and squashes him about his ground point. Beaten, he topples.

## The attack sheet's rows used as poses of his own: the tuck (recovery crouch) and the reach.
const TUCK: int = 3
const REACH: int = 2
const REAR: int = 0
## The walk sheet's two widest strides (rows): a bound holds one, the next bound the other.
const STRIDES: Array[int] = [0, 4]
## A blow shoves him for this long after it lands (ticks): Rivet's knockback eases out over
## PlayerMelee.SHOVE_TICKS (8); past it the feet moving him are his own (n37: at 14 his own
## circling under a string of hits was drawn as a skidding flinch).
const SHOVE_TICKS: int = 8
## Turns over the live window in the original spin, initial rate in the duel.
const WHIRL_TURNS: float = 1.5
## Airborne, his contact shadow shrinks to this share at the top of a full hop.
const SHADOW_MIN: float = 0.55
## A round turned on his forearms holds the guard pose this long (ticks).
const WARD_TICKS: int = 10
## Broken (DOWN) he sags to this share of his height.
const SLUMP: float = 0.86
## His idle breath: the share of his height it moves, and its period (s).
const BREATH_K: float = 0.018
const BREATH_S: float = 1.1
## Rebuffed he sways: the lean's size (radians) and its rate (radians a tick).
const REEL_LEAN: float = 0.09
const REEL_RATE: float = 0.22
## His shoulder line in the sheet's own px above the sole (both sheets share the cell height).
const SHOULDER_PX: float = 128.0

var size_k: float = 1.0
var gait: TorqueGait = TorqueGait.new()
var tell: TorquePose = TorquePose.new()
var weight: TorqueWeight = TorqueWeight.new()
var _stand_in: Fighter = Fighter.new()
var _tick: int = -1
var _at: Vector2 = Vector2.INF
var _topple: TorqueTopple = TorqueTopple.new()


## One frame: the card for `f`'s body, scaled about the world origin, then lifted by the gait.
func update_boss(f: BossFight, moves: TorqueMoves) -> void:
	var own: bool = pose.sheets != null and pose.sheets.walk.begins_with(TorqueWardrobe.ART_DIR)
	var down: int = _topple.since(f, own, gait)
	tell.read(f)
	var h: Fighter = _proxy(f, down >= 0)
	_step_gait(f, moves)
	var air: bool = TorqueGait.airborne(gait.kind)
	var moved: bool = pose.previous.is_finite() and pose.previous != h.pos and not air
	pose.actor_id = h.id
	pose.travel(h.pos)
	_select_pose(f, moves, down)
	draw_pose(pose, h, moved, f.now())
	var low: bool = own and TorqueLowFists.on()
	if low and pose.attack < 0 and (air or (not moved and _planted_row < 0)):
		_stand_low()
	else:
		_hold_stop(moved, h)
	if own:  # n39 r2: a pose the attack sheet never had (TorqueActs), in its own grid
		var act: TorqueActs.Act = TorqueActs.act_of(f, moves)
		act = TorqueLowFists.act(f, moves, act) if low else act
		TorqueActs.dress(self, pose.sheets.attack, act)
	if low:
		TorqueTells.dress(self, pose.sheets.attack, f)
	if not low and air and pose.attack < 0 and texture.resource_path == pose.sheets.walk:
		frame_coords.y = STRIDES[gait.bounds % STRIDES.size()]
	_place_card(f, moves, down)
	weight.follow(self, f)  # n43: his limbs travel from the last drawing to this one


func _select_pose(f: BossFight, moves: TorqueMoves, down: int) -> void:
	pose.opens_on_hit = false
	var coiled: bool = moves.phrase != null and moves.phrase.hold > 0
	var busy: bool = coiled or f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]
	pose.hit_hold = 0.0 if f.brain != null and (busy or tell.showing_opening) else HIT_HOLD_S
	pose.attack = pose_row(f, gait.kind, coiled or f.now() - moves.ward.turn_tick < WARD_TICKS)
	if tell.row >= 0:
		pose.attack = tell.row
	var hurt: int = TorqueActs.hurt_row(f, pose.attack)  # n39 r2: parried, struck, covered up
	pose.hit_hold = pose.hit_hold if hurt == pose.attack else 0.0  # never the pale hit sheet
	pose.attack = hurt
	if moves.reeling() and f.state == BossFight.State.IDLE:
		pose.attack = -1  # rebuffed: the guard is down (the walk sheet's standing drawing)
	pose.attack = rest_row(f, moves.heat.state == TorqueHeat.State.VENT, pose.attack)
	if moves.squaring_up(f) or down >= 0:
		pose.attack = REAR
	if TorqueLowFists.on() and down < 0:
		pose.attack = TorqueLowFists.rest(f, moves, tell, pose.attack)


## n45: off a walk the walk sheet's drawing stands on the cell's own ground line and goes with him.
func _stand_low() -> void:
	if texture.resource_path != pose.sheets.walk:
		return
	frame_coords.y = TorqueLowFists.boots(gait.kind, gait.bounds)
	_planted_row = -1  # a halt after a skip stays on this drawing's own ground, not the walk's


func _place_card(f: BossFight, moves: TorqueMoves, down: int) -> void:
	transform = Transform2D(transform.x * size_k, transform.y * size_k, transform.origin * size_k)
	var ground: Vector2 = f.body.pos * SimConst.PX_PER_M
	var up: Vector2 = ViewMode.shared().lift_px(gait.lift_m)
	var sag: float = SLUMP if f.state == BossFight.State.DOWN else breath(f.now(), gait.kind)
	sag = TorqueTopple.flat(down) if down >= 0 else sag
	if moves.reeling():
		gait.lean = REEL_LEAN * sin(float(f.now()) * REEL_RATE)
	var bend: Vector2 = Vector2(2.0 - gait.squash, gait.squash * sag)
	var thrown: Vector2 = BossThrow.shove_m(f, null) * SimConst.PX_PER_M  # n39 r2
	transform = (
		Transform2D(gait.lean + _topple.angle_now(down), bend, 0.0, ground + up + thrown)
		* tell.bend()
		* BossThrow.bend(f, null, 2.0)
		* Transform2D(0.0, -ground)
		* transform
	)
	_shadow.follow(self, ground + BossThrow.feet_m(f, null) * SimConst.PX_PER_M)
	var top: float = TorqueGait.LIFT_M[TorqueGait.Kind.HOP]
	_shadow.scale *= lerpf(1.0, SHADOW_MIN, clampf(gait.lift_m / top, 0.0, 1.0))


## Where his shoulders are drawn, in the card's parent px (the pack rides there).
func shoulders() -> Vector2:
	return transform * Vector2(0.0, -SHOULDER_PX)


## Standing or prowling he breathes: his height swells and settles by BREATH_K every BREATH_S.
static func breath(tick: int, kind: TorqueGait.Kind) -> float:
	if kind != TorqueGait.Kind.PROWL and kind != TorqueGait.Kind.SHUFFLE:
		return 1.0
	return 1.0 + BREATH_K * sin(TAU * float(tick) * SimClock.TICK_DT / BREATH_S)


## The gait move the fight is in now (TorqueGait.Kind).
static func move_of(f: BossFight, moves: TorqueMoves) -> TorqueGait.Kind:
	if moves.hopping():
		return TorqueGait.Kind.HOP
	if moves.feet.stepping() or (f.brain != null and f.brain.mover.lunging()):
		return TorqueGait.Kind.BOUND
	if f.state == BossFight.State.WINDUP and f.attack.leap_m > 0.0:
		return TorqueGait.Kind.LEAP if moves.kick_leaping(f) else TorqueGait.Kind.DART
	if f.state == BossFight.State.ACTIVE and f.attack.shape == BossAttack.Shape.CHARGE:
		return TorqueGait.Kind.LUNGE
	if f.now() - f.body.hurt_tick < SHOVE_TICKS:
		return TorqueGait.Kind.SHOVE
	return TorqueGait.Kind.PROWL


## The attack sheet's row for the fight's state and the gait: the tell's rows, the strike, the
## recovery; off an attack the hop back, the shuffle and a round turned on his forearms
## (`warding`) are the tuck (his guard) and a charge a reach; or -1 (the walk sheet).
static func pose_row(f: BossFight, kind: TorqueGait.Kind, warding: bool = false) -> int:
	var row: int = TorquePose.base_row(f)
	if row >= 0:
		return row
	if kind in [TorqueGait.Kind.HOP, TorqueGait.Kind.SHUFFLE] or warding:
		return TUCK
	return REACH if kind == TorqueGait.Kind.LUNGE else -1


## Out of the fight for a moment: broken (DOWN) or venting he doubles over (the tuck); between
## phases he rears up (the draw-back row); else `row`.
static func rest_row(f: BossFight, venting: bool, row: int) -> int:
	if f.state == BossFight.State.DOWN or (venting and f.state == BossFight.State.IDLE):
		return TUCK
	return REAR if f.state == BossFight.State.TRANSITION else row


## The duel brakes from the original speed to finish one turn at the opening.
## Otherwise the last active frame faces away and the low arm snaps across Rivet.
static func drawn_facing(f: BossFight) -> Vector2:
	if f.state != BossFight.State.ACTIVE or f.attack.id != TorqueMoves.SPIN:
		return f.body.facing
	var done: float = float(f.t) / float(maxi(f.attack.active, 1))
	var turns: float = WHIRL_TURNS * done
	if f.brain != null:
		turns -= (WHIRL_TURNS - 1.0) * done * done
	return f.body.facing.rotated(TAU * turns)


func _step_gait(f: BossFight, moves: TorqueMoves) -> void:
	if f.now() == _tick:
		return
	_tick = f.now()
	var kind: TorqueGait.Kind = move_of(f, moves)
	var prowling: bool = kind == TorqueGait.Kind.PROWL and _at.is_finite()
	if prowling and TorqueGait.shuffles(f.body.pos - _at, f.body.facing):
		kind = TorqueGait.Kind.SHUFFLE
	elif prowling and TorqueGait.runs(f.body.pos - _at, f.body.facing):
		kind = TorqueGait.Kind.RUN
	_at = f.body.pos
	var span: float = 0.0
	if kind == TorqueGait.Kind.HOP:
		span = moves.tuning.hop_m
	elif kind in [TorqueGait.Kind.DART, TorqueGait.Kind.LEAP]:
		span = f.origin.distance_to(f.body.pos)
	gait.step(f.body.pos, kind, span)


## The body the sheet draws: Torque's own, standing at his position over size_k (the sheet's
## full-size space). A tell or a live blow keeps its pose through a hit (the hit sheet would hide
## the tell he must show), so the hurt is only passed on outside them.
func _proxy(f: BossFight, toppling: bool = false) -> Fighter:
	var b: Fighter = f.body
	var busy: bool = toppling or f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]
	_stand_in.id = b.id
	_stand_in.kind = b.kind
	_stand_in.pos = b.pos / size_k
	_stand_in.facing = drawn_facing(f)
	if tell.turn != 0.0:
		_stand_in.facing = _stand_in.facing.rotated(tell.turn)
	_stand_in.hp = maxf(b.hp, 1.0) if toppling else b.hp  # toppling: his own drawing, not the fall
	_stand_in.max_hp = b.max_hp
	_stand_in.hurt_tick = _stand_in.hurt_tick if busy else b.hurt_tick
	_stand_in.hurt_dir = b.hurt_dir
	return _stand_in
