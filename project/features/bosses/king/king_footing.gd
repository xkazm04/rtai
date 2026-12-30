class_name KingFooting
extends RefCounted
## n37 grounding (render only): lays KingMotion's pose on the King's rig each frame and hands its
## marks to KingGroundFx (a child of KingRigs, added before any rig: drawn under them). Seated on
## the throne-car nothing here runs.

const META: StringName = &"king_motion"
const PUMP_EVERY: int = 30
const PARRY_ROCK: float = 2.2
## While he is down he sways once per this many ticks.
const DIZZY_EVERY: int = 22
## The defeat: he reels and sinks on his feet this long (ticks) before he lies down, to this
## share of his height, spilling this many purses.
const FALL_TICKS: int = 50
const FALL_SAG: float = 0.62
const FALL_PURSES: int = 2
## Under a card view the rig's top-down arm parts hang out beside his bust like a placard on a
## stick (the hand part is the press plate); true hides them: KingPlates shows his plates.
const HIDE_ARMS: bool = true
const STEAM_EVERY: int = 16

var motion: KingMotion = KingMotion.new()
var fx: KingGroundFx = null
## n37: the throne-car's body sway and tyre marks while he rides it.
var car: KingCarSway = KingCarSway.new()
## n37: his blows on his body (the thrown press plates), over the rigs.
var plates: KingPlates = null
## n43 weight: his limbs from one drawing to the next.
var weight: KingWeight = KingWeight.new()
var men: KingMen = null  # n45: who rides the car; null with --kings-men-n45 off
var _hurt_seen: int = -1
var _down: bool = false
var _rode: bool = false
var _fell_at: int = -1
var _riders: int = -1
var _dropped: int = 0


## All of this is the duel's (--boss-brain): the flag-off King is drawn as he always was.
static func armed(f: BossFight) -> bool:
	var km: KingMoves = f.moves as KingMoves
	return km != null and km.duel != null


## `steps` sim ticks passed since the last frame (0: nothing to do, the pose stands).
func drive(host: Node2D, king: CutRig, fight: BossFight, riding: bool, steps: int) -> void:
	if steps <= 0 or not armed(fight):
		return
	if fx == null:
		fx = KingGroundFx.new()
		host.add_child(fx)
		host.move_child(fx, 0)
		plates = KingPlates.new()
		host.add_child(plates)
	plates.show_fight(fight, riding)
	_struck(fight)
	var km: KingMoves = fight.moves as KingMoves
	var rolling: bool = riding and km != null and km.drive.on() and fight.phase == 0
	KingCarWalls.sway = KingCarLean.of(fight) if riding else Vector2.ZERO  # n39 r2: the blow's lean
	if rolling:
		_shed(fight, km)
		var a: BossAttack = fight.attack
		var spin: bool = (
			a != null and a.id == km.duel.spin and fight.state == BossFight.State.ACTIVE
		)
		car.step(fight, km.drive, steps, spin)
		KingCarWalls.sway += car.sway
		fx.take(car.marks, fight.now())
	if riding:
		king.set_meta(KingLegsCard.META_FORCE, -1)
		_dress(king, fight, true)
		fx.take(motion.marks, fight.now())  # coins off the car
		_rode = true
		return
	if _rode:  # n37: he has just come down off the throne
		motion.land(fight.body.pos)
	_rode = false
	_rage(fight)
	_stamp(fight, km)
	motion.step(fight, steps)
	plates.hop_m = motion.hop_m
	apply(king)
	_spin(king, fight)
	_dress(king, fight, false)
	fx.take(motion.marks, fight.now())


## n45: what the feet of his men leave on the street.
func leave(marks: Array[Array], now: int) -> void:
	if fx != null and not marks.is_empty():
		fx.take(marks, now)
	marks.clear()


## n38: his body tells the blow; n39: each blow its own; n43: and travels from one to the next.
func _dress(king: CutRig, fight: BossFight, riding: bool) -> void:
	KingPoseCard.show(king, fight, riding)
	weight.follow(king, fight, riding)


## n38: a blow Rivet left before its lock is dropped with a stamp (a squash and a ring of dust).
func _stamp(fight: BossFight, km: KingMoves) -> void:
	if km != null and km.track.dropped > _dropped:
		motion.land(fight.body.pos)
	_dropped = km.track.dropped if km != null else 0


## n37: a hit shows on him: his body rocks away from Rivet and coins fly off his chains; the
## stance break spills a purse of them and he sags until he is up again.
func _struck(fight: BossFight) -> void:
	var b: Fighter = fight.body
	var away: Vector2 = -fight.brain.seen.rel.normalized() if fight.brain != null else -b.facing
	if b.hurt_tick > _hurt_seen and _hurt_seen >= 0:
		motion.rock(away)
		motion.marks.append([&"coins", b.pos, away])
	_hurt_seen = b.hurt_tick
	var km: KingMoves = fight.moves as KingMoves
	var turned: bool = km != null and km.wits.met == KingMemory.PARRIED
	if turned and fight.state == BossFight.State.RECOVER and fight.t == 1:
		motion.rock(away * PARRY_ROCK)  # his blow was turned: he reels
	var a: BossAttack = fight.attack
	if fight.state == BossFight.State.ACTIVE and fight.t == 1 and a != null and a.melee:
		motion.marks.append([&"clang", b.pos, Vector2.ZERO])  # the plate goes out: heard
	var down: bool = fight.state == BossFight.State.DOWN
	if down and fight.t % DIZZY_EVERY == 0:  # down, he sways on his feet
		motion.rock(Vector2.RIGHT * (0.6 if (fight.t / DIZZY_EVERY) % 2 == 0 else -0.6))
	if down and not _down:
		motion.marks.append([&"purse", b.pos, away])
	_down = down
	motion.slump = down or _fell_at >= 0


## Lays the pose on `rig` after it is placed and dressed: the whole upper figure (card, legs
## card, arms) leans, squashes and lifts about his ground point; the legs take the forced row.
func apply(rig: CutRig) -> void:
	var m: KingMotion = motion
	var bare: bool = rig.head_card == null or not rig.head_card.visible
	for side: RigLimbs in rig.sides:  # under a card his blows are KingPlates': no dangling arm parts
		for part: Sprite2D in [side.upper, side.fore, side.hand]:
			if part != null:
				part.visible = bare or not HIDE_ARMS
	rig.set_meta(KingLegsCard.META_FORCE, m.legs_row)
	rig.set_meta(META, m)
	if rig.torso == null or ViewMode.shared().is_flat():
		return  # straight down a lean about his feet would read as a twist: dust and plates only
	var ground: Vector2 = rig.global_position
	var host: Node2D = rig.get_parent() as Node2D
	var up: Vector2 = ViewMode.shared().lift_at(ground, m.hop_m)
	up = host.global_transform.basis_xform(up) if host != null else up
	rig.set_meta(RigCastShadows.CAST_HIP, RigTilt.hip_h(rig) * absf(rig.global_scale.x))
	rig.set_meta(RigCastShadows.CAST_LIFT, up.length())
	var wide: float = 1.0 + (1.0 - m.squash) * 0.5
	var pose: Transform2D = Transform2D(m.lean, Vector2(wide, m.squash), 0.0, Vector2.ZERO)
	var about: Transform2D = Transform2D(0.0, ground + up) * pose * Transform2D(0.0, -ground)
	rig.torso.scale = Vector2.ONE
	rig.torso.skew = 0.0
	rig.torso.global_transform = about * rig.torso.global_transform


## n37, the arc: turning into his last phase he roars (he stomps, a purse spills), and through it
## the press runs hot: steam off him every STEAM_EVERY ticks.
func _rage(fight: BossFight) -> void:
	var last: int = fight.spec.phases.size() - 1
	var turning: bool = fight.state == BossFight.State.TRANSITION and fight.phase == last - 1
	if turning and fight.t % PUMP_EVERY == 1:
		motion.land(fight.body.pos)  # a stomp
		var kind: StringName = &"purse" if fight.t < PUMP_EVERY else &"steam"
		motion.marks.append([kind, fight.body.pos, Vector2.DOWN])
	if fight.phase == last and fight.now() % STEAM_EVERY == 0 and fight.body.alive():
		motion.marks.append([&"steam", fight.body.pos, Vector2.DOWN])  # thrown up the screen


## n37: the King's defeat is a beat, not a pop from his card to a heap: KingRigs asks before it
## lays `body` down. Anybody else (the gang) falls at once.
func fallen(body: Fighter, f: BossFight) -> bool:
	if body != f.body or not armed(f):
		return true
	if _fell_at < 0:
		_fell_at = f.now()
		motion.sag = FALL_SAG
		motion.rock(Vector2.RIGHT * PARRY_ROCK)
		for i: int in FALL_PURSES:
			motion.marks.append([&"purse", body.pos, Vector2.UP])
	return f.now() - _fell_at >= FALL_TICKS


## n37: a rider shaken off the worn car goes with a spill of coins and dust where he stood.
func _shed(fight: BossFight, km: KingMoves) -> void:
	var now: int = KingBeats.riders(fight)
	if men != null:  # n45: who jumped was not shaken off
		now = KingRigs.RIDERS.size() - men.shaken(fight)
	if _riders > now:
		var at: Vector2 = fight.body.pos + km.drive.heading.orthogonal() * KingCarSway.HALF_W_M
		car.marks.append([&"purse", at, km.drive.heading.orthogonal()])
		car.marks.append([&"land", at, Vector2.ZERO])
	_riders = now


## n37: the sweep turns HIM, not only his plates: through its active window his card runs once
## round its facings (and the legs card with it).
func _spin(rig: CutRig, fight: BossFight) -> void:
	var a: BossAttack = fight.attack
	var card: Sprite2D = rig.head_card
	if card == null or a == null or fight.state != BossFight.State.ACTIVE:
		return
	if KingPlates.STYLES.get(a.id, &"") != &"sweep":
		return
	var turn: float = TAU * float(fight.t) / float(maxi(a.active, 1))
	var look: Vector2i = RigHeadCard.frame_of(fight.aim.angle() + turn)
	card.frame = look.x
	card.flip_h = look.y == 1
	var legs: Sprite2D = card.get_parent().get_node_or_null(NodePath(KingLegsCard.NAME)) as Sprite2D
	if legs != null:
		legs.frame = (legs.frame / KingLegsCard.COLS) * KingLegsCard.COLS + look.x
		legs.flip_h = card.flip_h
