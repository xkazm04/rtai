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
const HURL_TICKS: int = 30
const HURL_M: float = 30.0
## The pull's inward rings: how many, and the share of the fan one runs per tick.
const PULL_RINGS: int = 5
const PULL_RUN: float = 0.025
## With the floor zones off the pull's rings run in round the magnet only, out to this (m).
const FIELD_M: float = 3.2

var pins: Vector4 = Vector4.INF
var _boom: KronkBoom = KronkBoom.new()
## BossTellView.zones_shown() (n38): the blow's shape painted on the floor only when zones show.
var _zones: bool = BossTellView.zones_shown()


## Metres to the print's px (the one place Kronk's views name Ink).
static func px(m: Vector2) -> Vector2:
	return Ink.px(m)


## The crane jib, the magnet where `s` has swung it, and the claw arm (KronkBoom).
func arms(ci: CanvasItem, f: BossFight, s: KronkSway) -> void:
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
	_boom.magnet(ci, disc, DISC_M * p, s.live, Vector2(1.0 if s.dead else 0.0, s.flash))
	if s.stuck_k > 0.0:
		_boom.open_ring(ci, disc, DISC_M * p * 1.25, Vector2(s.stuck_k, s.jam_k), Ink.CREAM)
	if s.dead or s.flash > 0.0:
		_boom.sparks(ci, disc, f.now(), Ink.AMBER)
	var claw: Vector2 = Ink.px(KronkPoses.claw_at(f)) + Vector2(0.0, -1.2 * p)
	var side: Vector2 = f.body.facing.orthogonal() * ARM_SIDE_M
	var shoulder: Vector2 = Ink.px(f.body.pos + side) + Vector2(0.0, -ARM_H_M * p) + s.lean_px * 0.6
	if pins.is_finite():
		shoulder = Vector2(pins.z, pins.w)
	_boom.claw(ci, shoulder, claw, KronkPoses.claw_open(f))


## The halo's chunks over their shadows; through the hurl's tell they gather at the magnet, and
## for HURL_TICKS after it the spent scrap flies down the fan. Called twice a frame: `behind`
## draws the chunks farther up the floor than his feet (under the body), then the rest over it.
func halo(ci: CanvasItem, f: BossFight, h: KronkHalo, behind: bool) -> void:
	var p: float = Ink.PX_PER_M
	var gather: float = 0.0
	if (
		f.attack != null
		and f.attack.id == h.tuning.hurl_attack
		and f.state == BossFight.State.WINDUP
	):
		gather = float(f.t) / float(maxi(f.attack.windup, 1))
	var m: Vector3 = KronkPoses.magnet(f)
	for i: int in h.list().size():
		var c: Fighter = h.list()[i]
		var at: Vector2 = c.pos.lerp(Vector2(m.x, m.y), gather * 0.85)
		if (at.y < f.body.pos.y) != behind:  # each chunk is drawn once: behind him or in front
			continue
		ci.draw_circle(Ink.px(at), c.radius_m * p * 0.8, Color(Ink.INK, 0.25))
		_scrap(ci, Ink.px(at) + Vector2(0.0, -1.6 * p), c.radius_m * p, Vector2(h.angle, c.id))
	var since: int = f.now() - h.hurl_tick
	if behind or h.hurl_tick < 0 or since > HURL_TICKS or f.attack == null:
		return
	var k: float = float(since) / float(HURL_TICKS)
	for i: int in h.tuning.halo_max:
		var spread: float = (
			deg_to_rad(f.attack.arc_deg) * (float(i) / float(h.tuning.halo_max - 1) - 0.5)
		)
		var fly: Vector2 = f.origin + f.aim.rotated(spread * 0.9) * (REST_M + HURL_M * k)
		_scrap(ci, Ink.px(fly) + Vector2(0.0, -1.2 * p * (1.0 - k)), 0.7 * p, Vector2(k * 9.0, i))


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


## One piece of scrap; `turn_kind` is its turn (radians) and which piece it is.
func _scrap(ci: CanvasItem, at: Vector2, r: float, turn_kind: Vector2) -> void:
	var kind: int = roundi(turn_kind.y)
	KronkScrap.piece(ci, at, r, turn_kind.x + float(kind), kind, INK)
