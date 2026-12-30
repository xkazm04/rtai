class_name KingRiderTells
extends Node2D
## n39 bossart round 2 (render only, --boss-poses): the four gang riders tell the car's blow with
## their bodies. They stood still at the car's corners through every tell (KingRigs placed them
## and nothing else), and the swat, THEIR blow, was told by nobody. Per family (KingCarLean):
## - the swat: the two on the running boards wind an arm back through the tell and swing it on
##   the active frames (RigClips.strike on the row's own timing), leaning out at Rivet;
## - the leap: they crouch deep on the boards (two of them are about to jump);
## - the ram: all four duck and brace back, the pushers digging in behind the tail;
## - the shunt: hands up, riding the hops (they hold on to nothing: the car bucks);
## - the spin: the two on the boards hang OUT off the sides, arms up, the pushers step back off
##   the tail (it is about to whip round);
## - the cannon's wide volley: all four duck under the barrel (a single shot they stand through).
## And the swat has a WEAPON (filmed: four small rigs with a hand up do not carry a read at
## 32 px/m, and the swat against the idle car measured 0.18): each rider on the boards whirls
## his gold chain over his head through the tell, a loop that grows to three metres across, and
## lashes it out round the car on the blow. Drawn here, over the rigs, like KingAccents' chains.
## Round 3: the riders on the boards are shaken off as the car wears (KingBeats.rider_on), and
## the swat still comes; with both gone King whirls his own chain from the throne (king_swings).
## One instance per KingRigs (its child): it remembers each rider's last state to start a swing
## once.

## How low a duck is (the rig's scale), the leap's crouch, and how far a rider leans or steps (m).
const DUCK_K: float = 0.8
const CROUCH_K: float = 0.72
const LEAN_OUT_M: float = 0.9
const STEP_BACK_M: float = 1.0
const BRACE_BACK_M: float = 0.3
## The swat's chain: the whirl's radius at the tell's start and end (m), its height over the
## floor, its turn per tick, the lash's length and sweep (rad either side of straight out), how
## many ticks of the recovery it still hangs out, its width (px) and its weight's radius.
## The whirl is a blur too: a pale gold band round the inside of the loop (the centre stays
## clear, as the weight traces the rim) and two fading trails behind the weight, so the spinning
## chain has a mass at game zoom from the tell's first ticks.
const SWAT: StringName = &"board_swat"
const WHIRL_M: Vector2 = Vector2(0.9, 1.6)
const CHAIN_UP_M: float = 2.2
const BLUR_A: float = 0.38
const BLUR_BAND: float = 0.45
const TRAIL_RAD: float = 0.55
const WHIRL_RATE: float = 0.55
const LASH_M: float = 2.8
const LASH_SWEEP: float = 1.1
const LASH_HANG: int = 6
const CHAIN_PX: float = 7.0
const WEIGHT_PX: float = 10.0
## King's own whirl (both board riders gone): how far out on Rivet's side of his body (m), how
## much bigger than a rider's, and how much higher (a share of CHAIN_UP_M: he sits on the roof).
const KING_OUT_M: float = 1.5
const KING_K: float = 1.25
const KING_UP_K: float = 1.9

var _was: Dictionary[int, int] = {}
var _fight: BossFight = null
## This frame's swing is King's own (no rider left on the boards).
var _king: bool = false
## This frame's riders who swing the swat (their px, KingRigs' space).
var _swinging: Array[Vector2] = []


## A new frame; KingRigs asks for it too, for rider 0 may have left the car (n45).
func begin(f: BossFight) -> void:
	_swinging.clear()
	_king = false
	_fight = f
	z_index = KingAccents.OVER_RIG_Z
	queue_redraw()


## Rider `i` (KingRigs.RIDERS) on `rig`, placed at `at` (px) this frame; `out` = the unit vector
## from the car's middle out through his side. Nothing with the flag off.
func pose(rig: CutRig, f: BossFight, i: int, at: Vector2, out: Vector2) -> void:
	if i == 0:
		begin(f)
	if not BossPoseFlag.on():
		return
	var riding: bool = KingRigs.RIDING[i]
	var kind: StringName = KingCarLean.family(f)
	var k: float = KingCarLean.set_k(f) if kind != &"" else 0.0
	var thrown: float = maxf(BossHurt.recoil_k(f, null), BossHurt.counter_k(f))
	if thrown > 0.3:  # a turned blow: the gang flinches with the car, hands up
		kind = &"crush"
		k = thrown
	var nose: Vector2 = KingBeats.car_dir(f)
	var crouch: float = 1.0
	var move_m: Vector2 = Vector2.ZERO
	var hands: bool = false
	match kind:
		&"ram":
			crouch = lerpf(1.0, DUCK_K, k)
			move_m = -nose * BRACE_BACK_M * k
		&"crush":
			hands = k > 0.3
		&"sweep":
			hands = k > 0.3
			move_m = out * LEAN_OUT_M * k if riding else -nose * STEP_BACK_M * k
		&"toss":  # they duck under the volley; a single shot they stand through
			crouch = lerpf(1.0, DUCK_K, k) if f.attack.id == KingCarLean.VOLLEY else 1.0
		&"decree":
			move_m = _gang(rig, f, i, riding) * k
			crouch = lerpf(1.0, CROUCH_K, k) if riding and f.attack.id == &"gang_leap" else 1.0
	_was[i] = f.state if kind == &"decree" else -1
	rig.clips.fleeing = hands
	rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k * crouch
	rig.position = at + BossView.ink_px(move_m) + KingCarLean.body_px(f)
	if riding and rig.visible and kind == &"decree" and f.attack.id == SWAT:
		_swinging.append(rig.position)


## How many chains swing this frame (the swat's: the riders on the boards, or King's own).
func swings() -> int:
	return _swinging.size()


## Whether this frame's chain is King's own.
func by_king() -> bool:
	return _king


## After the riders (KingRigs.pose): when the swat is told and no rider is left on the boards to
## swing, King swings his own chain from the throne, out on Rivet's side. `king_at` = his body
## (px, KingRigs' space). Render only; nothing with the flag off or on foot.
func king_swings(f: BossFight, king_at: Vector2) -> void:
	_king = false
	if not BossPoseFlag.on() or not _swinging.is_empty() or f.attack == null:
		return
	if f.attack.id != SWAT or KingCarLean.family(f) != &"decree" or f.phase >= KingBeats.foot(f):
		return
	_king = true
	_swinging.append(king_at + BossView.ink_px(f.aim.normalized() * KING_OUT_M))


func _draw() -> void:
	var f: BossFight = _fight
	if f == null or f.attack == null or _swinging.is_empty():
		return
	var p: float = BossView.INK_PX_PER_M
	var up: Vector2 = ViewMode.shared().lift_px(CHAIN_UP_M)  # metres in, cast px out
	var late: bool = f.state == BossFight.State.RECOVER and f.t > LASH_HANG
	var big: float = KING_K if _king else 1.0
	up *= KING_UP_K if _king else 1.0
	for at: Vector2 in _swinging if not late else []:
		if f.state == BossFight.State.WINDUP:
			var a: float = float(f.t) * WHIRL_RATE
			_whirl(at + up, whirl_m(f) * p * big, a, KingCarLean.set_k(f))
		else:
			var done: float = clampf(float(f.t) / float(maxi(f.attack.active, 1)), 0.0, 1.0)
			var swing: float = lerpf(-LASH_SWEEP, LASH_SWEEP, done)
			swing = LASH_SWEEP if f.state == BossFight.State.RECOVER else swing
			var out: Vector2 = BossView.ink_px(f.body.pos).direction_to(at).rotated(swing)
			_chain(at + up * 0.7, at + up * 0.35 + out * LASH_M * p * big)


## The whirl's radius (m) this tick of the swat's tell: already most of a metre as it sets,
## growing to WHIRL_M.y at the lock.
static func whirl_m(f: BossFight) -> float:
	var k: float = KingCarLean.set_k(f) * (0.5 + 0.5 * KingCarLean.wind_k(f))
	return lerpf(WHIRL_M.x, WHIRL_M.y, k)


## The chain whirled over his head: most of a loop (seen at the view's pitch: flattened), its
## weight at the leading end, over a blur that fades in as the tell sets (`ramp`, 0..1).
func _whirl(c: Vector2, r: float, a: float, ramp: float) -> void:
	draw_set_transform(c, 0.0, Vector2(1.0, 0.55))
	var blur: Color = KingAccents.GOLD_HI
	blur.a = BLUR_A * ramp
	draw_arc(Vector2.ZERO, r * (1.0 - BLUR_BAND * 0.5), 0.0, TAU, 32, blur, r * BLUR_BAND)
	for i: int in 2:
		var trail: Color = KingAccents.GOLD_HI
		trail.a = ramp * (0.55 - 0.25 * float(i))
		var from: float = a + 4.8 - TRAIL_RAD * float(i + 1)
		var tr: float = r * (0.86 - 0.12 * float(i))
		draw_arc(Vector2.ZERO, tr, from - 1.6, from, 12, trail, CHAIN_PX * 0.6)
	draw_arc(Vector2.ZERO, r, a, a + 4.8, 18, BossView.INK_INK, CHAIN_PX + 5.0)
	draw_arc(Vector2.ZERO, r, a, a + 4.8, 18, KingAccents.GOLD_HI, CHAIN_PX)
	var tip: Vector2 = Vector2.from_angle(a + 4.8) * r
	draw_circle(tip, WEIGHT_PX + 1.5, BossView.INK_INK)
	draw_circle(tip, WEIGHT_PX, KingAccents.GOLD_HI)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _chain(from: Vector2, to: Vector2) -> void:
	draw_line(from, to, BossView.INK_INK, CHAIN_PX + 5.0)
	draw_line(from, to, KingAccents.GOLD_HI, CHAIN_PX)
	draw_circle(to, WEIGHT_PX + 1.5, BossView.INK_INK)
	draw_circle(to, WEIGHT_PX, KingAccents.GOLD_HI)


## The gang's own blow: a rider on the boards starts his swing with the tell and leans out
## toward Rivet (the aim); returns his lean (m).
func _gang(rig: CutRig, f: BossFight, i: int, riding: bool) -> Vector2:
	if not riding:
		return Vector2.ZERO
	var a: BossAttack = f.attack
	if f.state == BossFight.State.WINDUP and _was.get(i, -1) != BossFight.State.WINDUP:
		var dt: float = SimClock.TICK_DT
		if a.id != &"gang_leap":
			rig.clips.strike(rig, a.windup * dt, a.active * dt, a.recovery * dt, i % 2)
	rig.face_to = f.aim.angle()
	return f.aim * LEAN_OUT_M * 0.6
