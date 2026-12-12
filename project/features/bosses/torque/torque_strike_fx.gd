class_name TorqueStrikeFx
extends Node2D
## In the duel the arm catches the light on the plant and fires from its
## drawn tip. Rivets travel to the end of the actual lane. The spin's arc
## and the wall-kick's landing ring belong to the optional ground zones.
## Legacy thrust and charge keep their original origins. Render only.

const CREAM: Color = Color(0.96, 0.93, 0.85)
const AMBER: Color = Color("#edab42")
const INK: Color = Color("#17131B")
## A blow's flash lingers this many ticks into its recovery.
const FADE_TICKS: int = 5
const RIVETS: int = 5

var _fight: BossFight = null
var _up: Vector2 = Vector2.ZERO
var _tip: Vector2 = Vector2.ZERO
var _zones: bool = true


func _ready() -> void:
	_zones = BossTellView.zones_shown()


## Once per frame. `arms`: how far up the screen his forearms ride above his ground point (px).
func follow(f: BossFight, arms: Vector2, card: TorqueCard = null, rig: CutRig = null) -> void:
	_fight = f
	_up = arms
	z_index = 2 + (TorqueBodyView.FRONT_Z if TorqueGlint.pulse(f) > 0.0 else 0)
	if f.brain != null and f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
		_tip = TorqueGlint.tip(card, f.body.pos * SimConst.PX_PER_M + arms + f.aim * 20.0)
		if rig != null and rig.visible:
			_tip = TorqueRigPose.tip(rig, self, f.attack.id)
	queue_redraw()


## How far through its flash the blow is: 0 at the active window's first tick, 1 when the fade
## ends; -1 = nothing to draw.
static func progress(f: BossFight) -> float:
	if f.attack == null or f.attack.damage <= 0.0:
		return -1.0
	var whole: float = float(f.attack.active + FADE_TICKS)
	if f.state == BossFight.State.ACTIVE:
		return float(f.t) / whole
	if f.state == BossFight.State.RECOVER and f.t <= FADE_TICKS:
		return float(f.attack.active + f.t) / whole
	return -1.0


## How far a HEAVY blow's tell has run (0..1; 0 = no heavy tell): its rivet guns charge where a
## quick blow's do not, so the heavy tell reads on his body as well as on the floor.
static func charging(f: BossFight) -> float:
	if f.state != BossFight.State.WINDUP or f.attack.tier != &"heavy":
		return 0.0
	return clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)


func _draw() -> void:
	if _fight == null:
		return
	var charge: float = charging(_fight)
	if _fight.brain != null:
		TorqueGlint.show(self, _fight, _tip, charge)
	elif charge > 0.0:
		_charge(_fight.body.pos * SimConst.PX_PER_M + _up + _fight.aim * 20.0, charge)
	var k: float = progress(_fight)
	if k < 0.0:
		return
	var a: BossAttack = _fight.attack
	var px: float = SimConst.PX_PER_M
	var at: Vector2 = _fight.origin * px
	var aim: Vector2 = _fight.aim
	match a.shape:
		BossAttack.Shape.CONE:
			if _fight.brain != null:
				_spark(_tip, a.range_m * px * 0.16 * (1.0 - k), 1.0 - k)
			else:
				_thrust(at + _up, aim, a.range_m * px, k)
		BossAttack.Shape.LINE:
			var n: int = RIVETS if a.range_m > 8.0 else 1
			if _fight.brain != null:
				var path: Vector2 = at + _up + aim * a.range_m * px - _tip
				_rivets(_tip, path.normalized(), path.length(), k, n)
			else:
				_rivets(at + _up, aim, a.range_m * px, k, n)
		BossAttack.Shape.CIRCLE:
			if not _zones:
				if _fight.brain != null:
					_spark(_tip, 13.0 * (1.0 - k), 1.0 - k)
			elif a.id == TorqueMoves.SPIN:
				_sweep(at, a.radius_m * px, k)
			else:
				_shock(at, a.radius_m * px, k)
		BossAttack.Shape.CHARGE:
			_streaks(_fight.body.pos * px + _up * 0.6, aim, k)


## A forearm thrust: a tapering streak out to most of the cone's reach, a spark at its end.
func _thrust(from: Vector2, aim: Vector2, reach: float, k: float) -> void:
	var tip: Vector2 = from + aim * reach * minf(0.45 + k * 2.0, 0.85)
	var side: Vector2 = aim.orthogonal() * reach * 0.12 * (1.0 - k)
	var body: PackedVector2Array = PackedVector2Array([from + side, tip, from - side])
	draw_colored_polygon(body, Color(CREAM, 0.85 * (1.0 - k)))
	_spark(tip, reach * 0.16 * (1.0 - k), 1.0 - k)


## Rivets down a lane: each a short bright streak that runs out to the lane's end.
func _rivets(from: Vector2, aim: Vector2, reach: float, k: float, n: int) -> void:
	_spark(from if _fight.brain != null else from + aim * 18.0, 16.0 * (1.0 - k), 1.0 - k)
	for i: int in n:
		var run: float = k * 1.6 - float(i) * 0.14
		if run <= 0.0 or run >= 1.0:
			continue
		var head: Vector2 = from + aim * reach * run
		draw_line(head - aim * reach * 0.12, head, Color(AMBER, 0.9), 3.0)
		draw_circle(head, 2.5, CREAM)


## The spin: an arc a third of the ring wide that goes round with his whirl.
static func sweep_angle(f: BossFight, k: float) -> float:
	if f.brain != null:
		return TorqueCard.drawn_facing(f).angle()
	return f.aim.angle() + TAU * TorqueCard.WHIRL_TURNS * minf(k * 1.2, 1.0)


func _sweep(at: Vector2, radius: float, k: float) -> void:
	var turn: float = sweep_angle(_fight, k)
	var fade: float = 1.0 - maxf(k * 1.2 - 1.0, 0.0) / 0.2
	for i: int in 3:
		var back: float = float(i) * 0.5
		var alpha: float = clampf(fade, 0.0, 1.0) * (0.75 - 0.22 * float(i))
		var r: float = radius * (0.82 - 0.05 * float(i))
		draw_arc(
			at, r, turn - back - 0.9, turn - back, 14, Color(CREAM, alpha), 7.0 - float(i) * 2.0
		)


## A landing: a ring that runs out to the blow's edge, and cracks in the lot.
func _shock(at: Vector2, radius: float, k: float) -> void:
	draw_arc(at, radius * (0.3 + 0.7 * k), 0.0, TAU, 32, Color(CREAM, 0.8 * (1.0 - k)), 5.0)
	for i: int in 7:
		var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 7.0 + 0.3)
		draw_line(
			at + way * radius * 0.15, at + way * radius * (0.4 + 0.4 * k), Color(INK, 0.5), 2.0
		)


## The lunge: speed lines off his back.
func _streaks(at: Vector2, aim: Vector2, k: float) -> void:
	var side: Vector2 = aim.orthogonal()
	for i: int in 5:
		var off: Vector2 = side * (float(i) - 2.0) * 7.0
		var from: Vector2 = at + off - aim * 14.0
		draw_line(
			from, from - aim * (46.0 + 9.0 * float(i % 2)), Color(CREAM, 0.6 * (1.0 - k)), 2.0
		)


## The heavy tell: a glow at the muzzles that grows and tightens to a point as the blow comes.
func _charge(at: Vector2, k: float) -> void:
	draw_circle(at, 6.0 + 16.0 * k, Color(AMBER, 0.18 + 0.2 * k))
	draw_circle(at, 3.0 + 6.0 * k, Color(AMBER, 0.5 + 0.4 * k))
	draw_arc(at, 30.0 * (1.0 - k) + 8.0, 0.0, TAU, 20, Color(CREAM, 0.7 * k), 2.0)


func _spark(at: Vector2, size: float, alpha: float) -> void:
	for i: int in 6:
		var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 6.0 + 0.5)
		draw_line(at, at + way * size, Color(AMBER, alpha), 2.5)
	draw_circle(at, size * 0.35, Color(CREAM, alpha))
