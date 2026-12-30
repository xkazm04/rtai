class_name KronkDraw
extends RefCounted
## Kronk's drawn parts (KronkBodyView): the crane boom and the magnet disc that follows each
## attack's tell, the claw arm, the scrap halo's chunks and its hurl, the scrap heaps, the
## pull's field lines and the hooded cultists. First-pass shapes in the print's ink and rust.
## Render only: poses come from the fight's own tick counters, never from a frame delta.

const PX: float = Ink.PX_PER_M
const INK: Color = Ink.INK
const STEEL: Color = Color("#8E8B86")
const RUST: Color = Color("#8A5A32")
const RUST_DARK: Color = Color("#4F3320")
const HAZARD: Color = Color("#E8962A")
const HOOD: Color = Color("#6B4A2E")
const DISC_M: float = KronkPoses.DISC_M
const REST_M: float = KronkPoses.REST_M
## The jib's root and the claw arm's shoulder above the body's feet (m).
const SHOULDER_H_M: float = 6.8
const ARM_H_M: float = 5.0
## The claw arm's shoulder sits this far to his claw side of the centre line (m).
const ARM_SIDE_M: float = 3.0
## The shadow he stands on: its half-size round the feet (m).
const SHADOW_M: Vector2 = Vector2(2.3, 1.3)
## The pull's inward rings: how many, and the share of the fan one runs per tick.
const PULL_RINGS: int = 5
const PULL_RUN: float = 0.025
## With the floor zones off the pull's rings run in round the magnet only, out to this (m).
const FIELD_M: float = 3.2

var pins: Vector4 = Vector4.INF
var _boom: KronkBoom = KronkBoom.new()
## BossTellView.zones_shown() (n38): the blow's shape painted on the floor only when zones show.
var _zones: bool = BossTellView.zones_shown()


## n45 seen: the code-drawn iron goes dark with the painted parts.
func soot() -> void:
	_boom.arm = KronkSeen.ARM
	_boom.pin = KronkSeen.PIN


## Metres to the print's px (the one place Kronk's views name Ink).
static func px(m: Vector2) -> Vector2:
	return Ink.px(m)


## The shadow he stands on, smaller while he is `hop` (0..1) off the ground.
func shadow(ci: CanvasItem, at: Vector2, hop: float) -> void:
	ci.draw_set_transform(px(at), 0.0, Vector2(1.0, SHADOW_M.y / SHADOW_M.x))
	ci.draw_circle(
		Vector2.ZERO, SHADOW_M.x * PX * (1.0 - 0.22 * hop), Color(INK, 0.44 - 0.08 * hop)
	)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The crane, the magnet and the claw arm, one over the other.
func arms(ci: CanvasItem, f: BossFight, s: KronkSway) -> void:
	crane(ci, f, s)
	magnet(ci, f, s)
	claw(ci, f, s)


## The crane jib over the magnet's shadow, up to where `s` has swung the magnet (KronkBoom).
func crane(ci: CanvasItem, f: BossFight, s: KronkSway) -> void:
	var p: float = Ink.PX_PER_M
	_boom.ink = Ink.INK
	_boom.p = p
	var root: Vector2 = Ink.px(f.body.pos) + Vector2(0.0, -SHOULDER_H_M * p) + s.lean_px
	if pins.is_finite():
		root = Vector2(pins.x, pins.y)
	var ground: Vector2 = Ink.px(Vector2(s.at.x, s.at.y))
	var disc: Vector2 = ground + Vector2(0.0, -s.at.z * p)
	var high: float = clampf(s.at.z / KronkPoses.REST_H_M, 0.0, 1.0)
	ci.draw_set_transform(ground, 0.0, Vector2(1.0, KronkBoom.FLAT))  # its shadow on the floor
	ci.draw_circle(
		Vector2.ZERO, DISC_M * p * (1.0 - 0.2 * high), Color(Ink.INK, 0.36 - 0.14 * high)
	)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_boom.jib(ci, root, disc, lerpf(0.5, 1.5, high))


## The magnet where `s` has swung it.
func magnet(ci: CanvasItem, f: BossFight, s: KronkSway) -> void:
	var p: float = Ink.PX_PER_M
	_boom.ink = Ink.INK
	_boom.p = p
	var disc: Vector2 = Ink.px(Vector2(s.at.x, s.at.y)) + Vector2(0.0, -s.at.z * p)
	_boom.fallen = KronkWind.fallen(f)
	_boom.magnet(ci, disc, DISC_M * p, s.live, Vector2(1.0 if s.dead else 0.0, s.flash))
	if s.stuck_k > 0.0:
		_boom.open_ring(ci, disc, DISC_M * p * 1.25, Vector2(s.stuck_k, s.jam_k), Ink.CREAM)
	if s.dead or s.flash > 0.0:
		_boom.sparks(ci, disc, f.now(), Ink.AMBER)


## The claw arm.
func claw(ci: CanvasItem, f: BossFight, s: KronkSway) -> void:
	var p: float = Ink.PX_PER_M
	_boom.ink = Ink.INK
	_boom.p = p
	var tip: Vector3 = KronkPoses.claw(f)
	var hand: Vector2 = Ink.px(Vector2(tip.x, tip.y)) + Vector2(0.0, -tip.z * p)
	var side: Vector2 = f.body.facing.orthogonal() * ARM_SIDE_M
	var shoulder: Vector2 = Ink.px(f.body.pos + side) + Vector2(0.0, -ARM_H_M * p) + s.lean_px * 0.6
	if pins.is_finite():
		shoulder = Vector2(pins.z, pins.w)
	_boom.bend = KronkPoses.bend(f)
	_boom.claw(ci, shoulder, hand, KronkPoses.claw_open(f))


## The storm lurch's landing, told on the floor from the crouch's first tick: a vermilion ring
## of the quake's radius round the landing spot that fills as he comes.
func quake(ci: CanvasItem, st: KronkStride, t: KronkTuning) -> void:
	var coming: bool = st.lurch == KronkStride.Lurch.CROUCH or st.lurch == KronkStride.Lurch.PUSH
	if st.quake_r <= 0.0 or not coming or not _zones:
		return
	var at: Vector2 = px(st.land_at)
	var done: float = float(st.beat) / float(maxi(t.crouch_ticks, 1)) * 0.4
	if st.lurch == KronkStride.Lurch.PUSH:
		done = 0.4 + 0.6 * clampf(float(st.beat) / 27.0, 0.0, 1.0)
	ci.draw_circle(at, st.quake_r * PX, Color(Ink.VERMILION, 0.16))
	ci.draw_circle(at, st.quake_r * PX * done, Color(Ink.VERMILION, 0.22))
	ci.draw_arc(at, st.quake_r * PX, 0.0, TAU, 56, Color(Ink.VERMILION, 0.9), 4.0)


## The solid scrap heaps.
func heaps(ci: CanvasItem, boxes: Array[Rect2]) -> void:
	for b: Rect2 in boxes:
		KronkScrap.heap(ci, Rect2(b.position * PX, b.size * PX), INK)


## The pull: through its tell and its active window rings run inward down the fan (it reads as
## a pull, not a blast); while Rivet is dragged, field lines tie him to the magnet.
func pull(ci: CanvasItem, f: BossFight, moves: KronkMoves, rivet: Vector2) -> void:
	var a: BossAttack = f.attack
	var telling: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if a != null and a.id == moves.tuning.pull_attack and telling:
		var half: float = deg_to_rad(a.arc_deg) * 0.5
		var mid: float = f.aim.angle()
		var reach: float = a.range_m if _zones else FIELD_M  # zones off: a field round the disc
		var from: Vector2 = px(f.origin)
		if not _zones:  # round the disc where it hangs, not on the floor
			var at: Vector3 = KronkPoses.magnet(f)
			from = px(Vector2(at.x, at.y)) + Vector2(0.0, -at.z * PX)
			half = PI
		for k: int in PULL_RINGS:
			var run: float = fposmod(float(f.now()) * PULL_RUN + float(k) / PULL_RINGS, 1.0)
			var r: float = reach * (1.0 - run) * PX
			ci.draw_arc(from, r, mid - half, mid + half, 24, Color(Ink.CREAM, run * 0.6), 4.0)
	if moves.pull_left <= 0 or rivet == Vector2.INF:
		return
	var m: Vector3 = KronkPoses.magnet(f)
	var from: Vector2 = px(rivet)
	var to: Vector2 = px(Vector2(m.x, m.y))
	var side: Vector2 = (to - from).normalized().orthogonal()
	for k: float in [-1.0, 0.0, 1.0]:
		var bend: Vector2 = from.lerp(to, 0.5) + side * k * 26.0
		ci.draw_polyline(PackedVector2Array([from, bend, to]), Color(Ink.CREAM, 0.7), 3.0)


## The cultists on one side of him: `behind` = those farther up the floor than `line_y` (drawn
## under his body), else the ones in front of him (drawn over it).
func cultists(ci: CanvasItem, list: Array[BossFight], line_y: float, behind: bool) -> void:
	for c: BossFight in list:
		if (c.body.pos.y < line_y) == behind:
			KronkCultistView.draw(ci, c)
