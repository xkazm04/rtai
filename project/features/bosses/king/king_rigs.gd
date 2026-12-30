class_name KingRigs
extends Node2D
## King and his gang on the cutout rigs (render only, SIM-03: posed from the fights every frame).
## King is KingPlan (Rivet's skeleton, King's parts) at boss size: enthroned on the car in phases
## 1-2 (seated, facing its nose), on foot in phase 3. The gang is the robot thug's rig in the rich
## dress (GangPlan): two push the car, two ride its sides in phase 1, then the adds fight on foot.
## A hit shoves, a strike plays its window, a downed add powers down. KingBodyView's child: on top.

## King's boss scale over Rivet's skeleton (target: about 1.6x Rivet's bulk; KingPlan.SIZE_K 1.3).
const KING_SIZE_K: float = 1.55
const HIT_SHOVE: float = 30.0
## The gang's places on the car in phase 1, metres from its centre along (nose, right): two push
## from the back corners, two ride the running boards mid-car, still and facing out.
const RIDERS: Array[Vector2] = [
	Vector2(-2.9, -1.55), Vector2(-2.9, 1.55), Vector2(0.7, -1.6), Vector2(0.7, 1.6)
]
const RIDING: Array[bool] = [false, false, true, true]
## Where King sits on the car (the throne), metres back from its centre.
const THRONE_M: float = -0.55
const RIDER_ID: int = 9190
## King's gold leaf (print_part swap 5) on his chest and press arms: the target's gold-leafed
## plates, kept at 32 px/m where the part art's own gold is lost to the flat stickers. -1 = the
## plain cream-and-steel d5 King (the iteration-2 look).
const GOLD_SWAP: int = 5
## The target's flat press plates (tools/art/king_press_parts.py): the left hand cell and the right
## forearm's end. false = Rivet's claw (left) and the megaphone forearm (right), iterations 1-7.
const PRESS_PLATES: bool = true
## The shoulder megaphone (cut from the old megaphone forearm): rig px, radians, scale, z.
const HORN_AT: Vector2 = Vector2(10.0, 215.0)
const HORN_TURN: float = 0.35
## n7-king it12: 2.2 (was 1.6, a dark smudge under the plate at 32 px/m; 2.6 covers the plate).
const HORN_K: float = 2.2
const HORN_Z: int = 40
const RAISE_IN_TELL: Array[StringName] = KingPoses.RAISE_IN_TELL
const MAX_STEPS: int = 4  # pose steps caught up in one frame at most

var footing: KingFooting = KingFooting.new()  # n37: his lean, hop, skid and dust on foot
var poses: GangPoses = GangPoses.enrol()  # n45: the guards' own bodies; null with the flag off
var men: KingMen = KingMen.enrol()  # n45: his riders are his guards; null with the flag off
var _riders: KingRiderTells = KingRiderTells.new()
var _rigs: Dictionary[int, CutRig] = {}
var _last: Dictionary[int, Vector2] = {}
var _hurt_seen: Dictionary[int, int] = {}
var _was: Dictionary[int, int] = {}
var _fade: GangFade = GangFade.new()
var _tick: int = -1
var _steps: int = 0


## Poses every body: one drive step per sim tick since the last frame; `windup_px` = car tell.
func pose(fight: BossFight, adds: BossAdds, windup_px: Vector2) -> void:
	if _riders.get_parent() == null:
		add_child(_riders)  # n39 r2: it draws the swat's chains over the rigs
		footing.men = men
	_steps = 0 if _tick < 0 else clampi(fight.now() - _tick, 0, MAX_STEPS)
	_tick = fight.now()
	var b: Fighter = fight.body
	var riding: bool = fight.phase < KingBeats.foot(fight)
	var on_car: bool = riding and KingBeats.step_k(fight) <= 0.0
	var at: Vector2 = KingBeats.king_px(fight, windup_px)  # the throne, the step-down, on foot
	if riding:  # view lab: on the car's roof under a tilt, down with the step
		at += KingBeats.step_lift(fight, to_global(at))
	var king: CutRig = _rig(b.id, true, at, b.facing)
	_place(king, b.id, at, b.facing, Vector2.ZERO if on_car else Vector2.INF)
	_react(king, b, fight)
	footing.drive(self, king, fight, riding, _steps)
	if men != null:
		men.watch(fight, adds, _rigs)
		men.temper.step(adds != null and adds.buffed(fight.now()), _steps)
	_ride(fight, windup_px)
	_riders.king_swings(fight, at)  # n39 r3: the boards stripped, King swings the swat himself
	if adds != null:
		gang(adds.fights, adds.beat != null, fight.now(), _steps)
	if men != null:
		men.shed.step(men.body, _rigs, fight.now(), _steps, men.marks)
		footing.leave(men.marks, fight.now())
	if not ViewMode.shared().is_flat():  # view lab: far-side bodies behind the car
		KingCarStack.sort_rigs(_rigs, b.id, fight)


## The four on the car, each in his place.
func _ride(fight: BossFight, windup_px: Vector2) -> void:
	var nose: Vector2 = KingBeats.car_dir(fight)  # n37: the car's own heading, not his aim
	_riders.begin(fight)
	for i: int in RIDERS.size():
		if men != null and men.away(i):
			continue
		var id: int = RIDER_ID + i
		var r_at: Vector2 = Ink.px(fight.body.pos + ride_m(fight, i)) + windup_px
		var out: Vector2 = nose.orthogonal() * signf(RIDERS[i].y)
		var r_face: Vector2 = out if RIDING[i] else nose
		if men != null:
			r_face = men.look(fight, r_at)
		var r: CutRig = _rig(id, false, r_at, r_face)
		if men != null and _steps > 0:
			men.body.before(r)
		r.visible = KingBeats.rider_on(fight, i)
		_place(r, id, r_at, r_face, Vector2.ZERO if RIDING[i] else Vector2.INF)
		_riders.pose(r, fight, i, r_at, out)  # n39 r2: the gang tells the car's blow
		if men != null:
			men.ride(r, fight, i, r_at, _steps)


## The guards on foot: `waits` = BossBeat may hold an arm raised, `steps` ticks since last time.
func gang(guards: Array[BossFight], waits: bool, now: int, steps: int) -> void:
	_steps = steps
	for f: BossFight in guards:
		if men != null and not _rigs.has(f.body.id):
			men.take(_rigs, f, now)
		var g: CutRig = _rig(f.body.id, false, Ink.px(f.body.pos), f.body.facing)
		if men != null and poses == null and steps > 0:
			men.before(g, f.body.id, now)
		elif poses != null and steps > 0:
			poses.before(g, f)
		_place(g, f.body.id, Ink.px(f.body.pos), f.body.facing, Vector2.INF)
		if poses != null:  # n45: his own body for each moment
			_flinch(g, f.body)
			if steps > 0:
				_fade.step(g, f, now)
				poses.lay(g, f, now, steps)
				if men != null:
					men.settle(g, f, now, steps, false)
					men.temper.wear(g, f, now)
			continue
		_react(g, f.body, f)
		if waits and f.state == BossFight.State.WINDUP:  # n45: the arm waits as he does
			g.clips.strike_t = minf(g.clips.strike_t, f.t * SimClock.TICK_DT)
		_fade.step(g, f, now)  # a downed add is no longer stepped: the boss's clock
		if men != null and steps > 0:
			men.settle(g, f, now, steps, true)
			men.temper.wear(g, f, now)


## n45: rider `i`'s place on the car, metres from the boss's body.
static func ride_m(fight: BossFight, i: int) -> Vector2:
	var nose: Vector2 = KingBeats.car_dir(fight)
	return nose * RIDERS[i].x + nose.orthogonal() * RIDERS[i].y


## The visible car riders' places for the accents: (x px, y px, facing angle).
func rider_marks() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for i: int in RIDERS.size():
		var rig: CutRig = _rigs.get(RIDER_ID + i)
		if rig != null and rig.visible and not (men != null and men.in_air(i)):
			out.append(Vector3(rig.position.x, rig.position.y, rig.face_to))
	return out


func _rig(id: int, is_king: bool, at: Vector2, facing: Vector2) -> CutRig:
	if not _rigs.has(id):
		var rig: CutRig = CutRig.new()
		add_child(rig)
		rig.setup(king_plan() if is_king else GangPlan.build(), RigVariant.rivet())
		if is_king and PRESS_PLATES:
			_horn(rig)
		elif not is_king:
			GangShades.dress(rig)
		rig.actor_id = id
		GangPuppet.remember(rig)
		rig.position = at
		rig.snap_facing(facing.angle())
		_rigs[id] = rig
		_last[id] = at
	return _rigs[id]


## King's boss plan: KingPlan at boss size with the gold leaf (KingPlan stays the thug's base).
static func king_plan() -> BodyPlan:
	var p: BodyPlan = KingPlan.build(KING_SIZE_K)
	p.torso_swap = GOLD_SWAP
	p.arm_swap = GOLD_SWAP
	if PRESS_PLATES:
		p.hand_open = "press_plate"
		p.hand_closed = "press_plate"
		p.hand_pistol = "press_plate"
		p.fore_part[BodyPlan.R] = "r_forearm_press"
	return p


## The shoulder megaphone: a gilded rig part on the torso (tinted with the rest on a hit flash).
static func _horn(rig: CutRig) -> void:
	var spr: Sprite2D = Sprite2D.new()
	spr.name = KingArt.HORN
	spr.texture = PartLibrary.texture(rig.plan.art_dir, "megaphone")
	spr.centered = false
	spr.offset = -PartLibrary.of(rig.plan.art_dir).pivot("megaphone", spr.texture)
	spr.position = HORN_AT
	spr.rotation = HORN_TURN
	spr.scale = Vector2.ONE * HORN_K
	spr.z_index = HORN_Z
	spr.material = PartMaterials.get_mat(PartMaterials.PartKind.PART, false, GOLD_SWAP)
	rig.torso.add_child(spr)
	rig.sprites.append(spr)
	@warning_ignore_start("return_value_discarded")
	rig.sprite_kinds.append(int(PartMaterials.PartKind.PART))
	rig.sprite_swaps.append(GOLD_SWAP)
	@warning_ignore_restore("return_value_discarded")


## `vel` INF = the stride from the frame's own motion; a given vel overrides it (seated: zero).
func _place(rig: CutRig, id: int, at: Vector2, facing: Vector2, vel: Vector2) -> void:
	if _steps <= 0:
		return
	var moved: Vector2 = (at - _last.get(id, at)) / (SimClock.TICK_DT * float(_steps))
	_last[id] = at
	rig.position = at
	rig.vel_in = moved if vel == Vector2.INF else vel
	rig.face_to = facing.angle()
	rig.aim_at = at + facing * 4.0 * Ink.PX_PER_M
	for _k: int in _steps:
		rig.drive(SimClock.TICK_DT)
	KingArt.dress(rig)  # d8: the court's own card strip for this view's pitch (none straight down)
	RigDetail.sync(rig)


## A new hurt tick shoves the frame (never cancels the attack).
func _flinch(rig: CutRig, body: Fighter) -> void:
	if body.hurt_tick > _hurt_seen.get(body.id, body.hurt_tick) and body.alive():
		rig.hit(-body.facing, HIT_SHOVE)
	_hurt_seen[body.id] = body.hurt_tick


## Each attack plays on the rig from its windup: the arm twists back through the tell, strikes on
## the active window and eases back over the recovery (RigClips.strike on the attack's own timing);
## the slam raises both press plates over the head through its tell; death powers down.
func _react(rig: CutRig, body: Fighter, f: BossFight) -> void:
	_flinch(rig, body)
	if f.state == BossFight.State.WINDUP and _was.get(body.id, -1) != BossFight.State.WINDUP:
		var a: BossAttack = f.attack
		var dt: float = SimClock.TICK_DT
		var arm: int = KingPoses.ARMS.get(a.id, body.id % 2)
		rig.clips.strike(rig, a.windup * dt, a.active * dt, a.recovery * dt, arm)
	rig.clips.fleeing = (
		f.state == BossFight.State.WINDUP and f.attack != null and RAISE_IN_TELL.has(f.attack.id)
	)
	_was[body.id] = f.state
	if f.state == BossFight.State.DEFEATED and not rig.clips.down and footing.fallen(body, f):
		rig.clips.down = true
		rig.clips.die(false)
