class_name KingPlates
extends Node2D
## n37 visual (render only, on the fight's ticks, no RNG): the King's blows on his body. His card
## is one drawing per facing, so a jab, the crush and the sweep were only a zone on the street.
## He is a press: two piston arms ending in engraved gold plates. Each blow now throws them:
## - jab: one plate draws back beside his shoulder through the tell, punches out along the aim
##   to the blow's reach on its piston, and comes back over the recovery;
## - crush: both plates draw back wide and tremble through the long tell, then drive through;
## - sweep: both plates stand out at his sides and whip one full turn with his spin;
## - slam: the tell's raised plates (KingAccents) come down flat on the ring; ram: one in front.
## DOWN, coins circle his crown. The plate is the court's art (KingArt.part), else a gold slab.

const GOLD: Color = Color("#D9A933")
const GOLD_HI: Color = Color("#F6D678")
const STEEL: Color = Color("#8E8B86")
const OVER_Z: int = 900  # over every rig, whatever its depth level
## The plate (m), his shoulder's half-width and height, how far a plate draws back.
const PLATE_M: Vector2 = Vector2(1.05, 0.95)
const SHOULDER_M: float = 0.6
const CHEST_M: float = 1.05
## n38: under a card the pistons start at his elbow sockets (drawn m up, m out), not his hem.
const SOCKET_M: float = 5.0
const SOCKET_SIDE_M: float = 0.9
const BACK_M: float = 0.45
const RAISE_M: float = 7.2
const REACH_K: float = 0.82
const RETRACT_K: float = 0.45
## A parried plate swings this far off its line over this share of the recovery.
const TURNED_RAD: float = 1.3
const TURNED_K: float = 0.7
const STYLES: Dictionary[StringName, StringName] = {
	&"press_jab": &"jab",
	&"press_jab_b": &"jab",
	&"press_crush": &"crush",
	&"turn_sweep": &"sweep",
	&"duel_slam": &"slam",
	&"press_slam": &"slam",
	&"frenzy_slam": &"slam",
	&"royal_charge": &"ram",
	&"charge": &"ram",
}

var fight: BossFight = null
## He is on the throne: only the stars of a broken stance show (the car's rows are the car's).
var riding: bool = false
## His feet are this far off the street (KingMotion's hop): the plates go up with him.
var hop_m: float = 0.0


func _init() -> void:
	z_index = OVER_Z


func show_fight(f: BossFight, on_throne: bool) -> void:
	fight = f
	riding = on_throne
	queue_redraw()


## (Along the aim, out to its side) in metres for a plate of `style`, `k` 0..1 through state `s`.
static func throw_m(style: StringName, s: BossFight.State, k: float, reach: float) -> Vector2:
	var wide: float = 1.5 if style == &"crush" else 1.0
	match s:
		BossFight.State.WINDUP:
			return Vector2(-BACK_M * smoothstep(0.0, 0.6, k), SHOULDER_M * lerpf(1.0, wide, k))
		BossFight.State.ACTIVE:
			var out: float = 1.0 - (1.0 - k) * (1.0 - k)
			return Vector2(lerpf(-BACK_M, reach, out), SHOULDER_M * lerpf(wide, 0.5, out))
		BossFight.State.RECOVER:
			var back: float = smoothstep(0.0, RETRACT_K, k)
			return Vector2(lerpf(reach, 0.0, back), SHOULDER_M * lerpf(0.5, 1.0, back))
	return Vector2(0.0, SHOULDER_M)


func _draw() -> void:
	if fight == null or fight.state == BossFight.State.DEFEATED:
		return
	var at: Vector2 = BossView.ink_px(fight.body.pos) + ViewMode.shared().lift_px(hop_m)
	_stars(at)
	if riding or fight.state == BossFight.State.DOWN:
		return
	if fight.state == BossFight.State.TRANSITION:
		KingSigns.roar(self, fight, at)
		return
	var a: BossAttack = fight.attack
	var style: StringName = STYLES.get(a.id, &"") if a != null else &""
	var busy: bool = (
		fight.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER]
	)
	if not busy and _breathing() > 0:
		KingSigns.coin_flip(self, at, fight.t)
	KingHandTells.draw(self, fight, at)  # n38: the coin toss's and the decree's own tells
	if style == &"" or not busy:
		return
	var k: float = _progress(a)
	match style:
		&"sweep":
			KingPlateBlows.sweep(self, at, a, k)
		&"slam":
			KingPlateBlows.slam(self, at, a, k)
		&"ram":
			if fight.state == BossFight.State.ACTIVE:
				plate(at, at + fight.aim * 0.9 * BossView.INK_PX_PER_M, CHEST_M * 0.7, 1.15)
		_:
			var reach: float = a.range_m * REACH_K
			var t: Vector2 = throw_m(style, fight.state, k, reach)
			var arm: int = KingPoses.ARMS.get(a.id, BodyPlan.L)
			var turned: bool = fight.state == BossFight.State.RECOVER and _parried()
			for hand: float in [-1.0, 1.0]:
				var mine: bool = arm == 2 or (hand < 0.0) == (arm == BodyPlan.L)
				if mine and turned and k < TURNED_K:
					_knocked(at, reach, hand, k / TURNED_K)
				elif mine and (fight.state != BossFight.State.RECOVER or k < RETRACT_K):
					_throw(at, t, hand, k)


## Coins circle over his crown while he is down, or reeling from a parry (n38).
func _stars(at: Vector2) -> void:
	var km: KingMoves = fight.moves as KingMoves
	var reeling: bool = km != null and km.wits.stagger.reeling()
	if fight.state == BossFight.State.DOWN or reeling:
		KingSigns.stars(self, fight, at + (_roof() if riding else Vector2.ZERO), not riding)


## Ticks of breath he has left (KingRhythm): he flips a coin through it, and over a beaten Rivet.
func _breathing() -> int:
	var km: KingMoves = fight.moves as KingMoves
	if km == null or fight.state != BossFight.State.IDLE:
		return 0
	var beaten: bool = fight.brain != null and fight.brain.seen.hp_frac <= 0.0
	return 1 if beaten else km.wits.rhythm.left  # over a beaten Rivet he flips it too


## Rivet's parry turned this blow (KingWits.met).
func _parried() -> bool:
	var km: KingMoves = fight.moves as KingMoves
	return km != null and km.wits.met == KingMemory.PARRIED


## A parried plate: struck off its line, it swings wide on its piston and sags back.
func _knocked(at: Vector2, reach: float, hand: float, k: float) -> void:
	var p: float = BossView.INK_PX_PER_M
	var off: float = hand * TURNED_RAD * (1.0 - (1.0 - k) * (1.0 - k))
	var dir: Vector2 = fight.aim.rotated(off)
	var shoulder: Vector2 = at + fight.aim.orthogonal() * hand * _side() * p
	var to: Vector2 = at + dir * reach * lerpf(1.0, 0.45, k) * p
	plate(shoulder, to, CHEST_M * (1.0 - 0.5 * k), 1.0, _socket_h())


func _roof() -> Vector2:
	return ViewMode.shared().lift_px(KingCarStack.ROOF_M)


func _progress(a: BossAttack) -> float:
	var span: int = a.recovery
	if fight.state == BossFight.State.WINDUP:
		span = a.windup
	elif fight.state == BossFight.State.ACTIVE:
		span = a.active
	return clampf(float(fight.t) / float(maxi(span, 1)), 0.0, 1.0)


## One thrown plate on its piston: `t` = (along the aim, out to the side) in metres.
func _throw(at: Vector2, t: Vector2, hand: float, k: float) -> void:
	var p: float = BossView.INK_PX_PER_M
	var aim: Vector2 = fight.aim
	var shoulder: Vector2 = at + aim.orthogonal() * hand * _side() * p
	var to: Vector2 = at + (aim * t.x + aim.orthogonal() * hand * t.y) * p
	if fight.state == BossFight.State.WINDUP and k > 0.6:  # it strains before it goes
		to += aim.orthogonal() * sin(float(fight.t) * 2.3) * 1.5
	var grow: float = 1.0 + 0.15 * k if fight.state == BossFight.State.WINDUP else 1.0
	plate(shoulder, to, CHEST_M, grow, _socket_h())


## Where his pistons start: the elbow sockets under a card, else his shoulders at chest height.
static func _socket_h() -> float:
	return SOCKET_M if ViewMode.shared().cards else -1.0


static func _side() -> float:
	return SOCKET_SIDE_M if ViewMode.shared().cards else SHOULDER_M


## A plate at `to` (ground px) drawn `h_m` up, on a piston from `from` (`from_h` m up).
func plate(from: Vector2, to: Vector2, h_m: float, scale_k: float, from_h: float = -1.0) -> void:
	var up: Vector2 = ViewMode.shared().lift_px(h_m)
	var a: Vector2 = from + (ViewMode.shared().lift_px(from_h) if from_h >= 0.0 else up)
	var b: Vector2 = to + up
	if a.distance_to(b) > 6.0:
		draw_line(a, b, BossView.INK_INK, 13.0)
		draw_line(a, b, STEEL, 8.0)
		draw_line(a.lerp(b, 0.82), b, GOLD, 8.0)  # the gilded collar behind the plate
	var half: Vector2 = PLATE_M * 0.5 * BossView.INK_PX_PER_M * scale_k
	var art: Texture2D = KingArt.part("press_plate")
	if art != null:
		draw_texture_rect(art, Rect2(b - half, half * 2.0), false)
		return
	draw_rect(Rect2(b - half - Vector2(3, 3), half * 2.0 + Vector2(6, 6)), BossView.INK_INK)
	draw_rect(Rect2(b - half, half * 2.0), GOLD)
	draw_rect(Rect2(b - half * 0.6, half * 0.7), GOLD_HI)
