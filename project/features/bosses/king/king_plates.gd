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
## DOWN (the stance broke), three coins circle his crown. The plate is the court's art for this
## view's pitch (KingArt.part), else a gold slab.

const GOLD: Color = Color("#D9A933")
const GOLD_HI: Color = Color("#F6D678")
const STEEL: Color = Color("#8E8B86")
const OVER_Z: int = 41
## The plate (m), his shoulder's half-width and height, how far a plate draws back.
const PLATE_M: Vector2 = Vector2(1.05, 0.95)
const SHOULDER_M: float = 0.6
const CHEST_M: float = 1.05
const BACK_M: float = 0.45
const REACH_K: float = 0.82
const RETRACT_K: float = 0.45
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
const STARS: int = 3
## The roar as he goes into his last phase: danger rings off him through the transition.
const ROAR_RINGS: int = 3
const ROAR_M: float = 4.5
const STAR_M: float = 0.55
const CROWN_M: float = 2.5

var fight: BossFight = null
## He is on the throne: only the stars of a broken stance show (the car's rows are the car's).
var riding: bool = false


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
	var at: Vector2 = BossView.ink_px(fight.body.pos)
	if fight.state == BossFight.State.DOWN:
		_stars(at + (ViewMode.shared().lift_px(KingCarStack.ROOF_M) if riding else Vector2.ZERO))
	if riding or fight.state == BossFight.State.DOWN:
		return
	if fight.state == BossFight.State.TRANSITION:
		_roar(at)
		return
	var a: BossAttack = fight.attack
	var style: StringName = STYLES.get(a.id, &"") if a != null else &""
	var busy: bool = (
		fight.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER]
	)
	if style == &"" or not busy:
		return
	var k: float = _progress(a)
	match style:
		&"sweep":
			_sweep(at, a, k)
		&"slam":
			_slam(a, k)
		&"ram":
			if fight.state == BossFight.State.ACTIVE:
				_plate(at, at + fight.aim * 0.9 * BossView.INK_PX_PER_M, CHEST_M * 0.7, 1.15)
		_:
			var reach: float = a.range_m * REACH_K
			var t: Vector2 = throw_m(style, fight.state, k, reach)
			var arm: int = KingPoses.ARMS.get(a.id, BodyPlan.L)
			for hand: float in [-1.0, 1.0]:
				var mine: bool = arm == 2 or (hand < 0.0) == (arm == BodyPlan.L)
				if mine and (fight.state != BossFight.State.RECOVER or k < RETRACT_K):
					_throw(at, t, hand, k)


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
	var shoulder: Vector2 = at + aim.orthogonal() * hand * SHOULDER_M * p
	var to: Vector2 = at + (aim * t.x + aim.orthogonal() * hand * t.y) * p
	if fight.state == BossFight.State.WINDUP and k > 0.6:  # it strains before it goes
		to += aim.orthogonal() * sin(float(fight.t) * 2.3) * 1.5
	_plate(shoulder, to, CHEST_M, 1.0 + 0.15 * k if fight.state == BossFight.State.WINDUP else 1.0)


## A plate at `to` (ground px) drawn `h_m` up, on a piston from `from`.
func _plate(from: Vector2, to: Vector2, h_m: float, scale_k: float) -> void:
	var up: Vector2 = ViewMode.shared().lift_px(h_m)
	var a: Vector2 = from + up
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


## The sweep: both plates at arm's length, one full turn through the active window.
func _sweep(at: Vector2, a: BossAttack, k: float) -> void:
	var p: float = BossView.INK_PX_PER_M
	var turn: float = TAU * k if fight.state == BossFight.State.ACTIVE else 0.0
	var r: float = a.radius_m * 0.75
	if fight.state == BossFight.State.WINDUP:
		r = lerpf(SHOULDER_M, a.radius_m * 0.75, k)
	elif fight.state == BossFight.State.RECOVER:
		r = lerpf(a.radius_m * 0.75, SHOULDER_M, smoothstep(0.0, RETRACT_K, k))
		if k >= RETRACT_K:
			return
	var up: Vector2 = ViewMode.shared().lift_px(CHEST_M)
	for hand: float in [-1.0, 1.0]:
		var dir: Vector2 = fight.aim.orthogonal().rotated(turn) * hand
		if fight.state == BossFight.State.ACTIVE:  # the arc it has just swept
			var from: float = dir.angle() - minf(turn, 1.2)
			draw_arc(at + up, r * p, from, dir.angle(), 12, Color(GOLD_HI, 0.7), 7.0)
		_plate(at, at + dir * r * p, CHEST_M, 1.0)


## The slam: the plates come down flat on the ring and stay there while he recovers.
func _slam(a: BossAttack, k: float) -> void:
	if fight.state == BossFight.State.WINDUP:
		return
	if fight.state == BossFight.State.RECOVER and k > 0.7:
		return
	var at: Vector2 = BossView.ink_px(fight.origin)
	var side: Vector2 = fight.aim.orthogonal() * a.radius_m * 0.3 * BossView.INK_PX_PER_M
	for hand: float in [-1.0, 1.0]:
		_plate(at + side * hand, at + side * hand, 0.1, 1.35)


## Three coins circling over the crown of a King who is DOWN.
func _stars(at: Vector2) -> void:
	var up: Vector2 = ViewMode.shared().lift_px(CROWN_M)
	for i: int in STARS:
		var ang: float = float(fight.now()) * 0.14 + TAU * float(i) / float(STARS)
		var c: Vector2 = (
			at + up + Vector2(cos(ang), sin(ang) * 0.4) * STAR_M * BossView.INK_PX_PER_M
		)
		draw_circle(c, 6.0, BossView.INK_INK)
		draw_circle(c, 4.6, GOLD)
		draw_circle(c + Vector2(-1.4, -1.4), 1.6, GOLD_HI)


## The last stand's roar: vermilion (danger) rings off him while the phase turns.
func _roar(at: Vector2) -> void:
	for i: int in ROAR_RINGS:
		var k: float = fposmod(float(fight.t) / 40.0 + float(i) / float(ROAR_RINGS), 1.0)
		var r: float = (0.6 + ROAR_M * k) * BossView.INK_PX_PER_M
		draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_INK, (1.0 - k) * 0.8), 11.0)
		draw_arc(at, r, 0.0, TAU, 40, Color(BossView.INK_VERMILION, 1.0 - k), 7.0)
