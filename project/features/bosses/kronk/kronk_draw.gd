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
## The boom's root above the body's feet (m).
const SHOULDER_H_M: float = 4.4
const HURL_TICKS: int = 30
const HURL_M: float = 30.0
## The pull's inward rings: how many, and the share of the fan one runs per tick.
const PULL_RINGS: int = 5
const PULL_RUN: float = 0.025


## Metres to the print's px (the one place Kronk's views name Ink).
static func px(m: Vector2) -> Vector2:
	return Ink.px(m)


## The boom, the magnet and the claw arm.
func arms(ci: CanvasItem, f: BossFight) -> void:
	var p: float = Ink.PX_PER_M
	var root: Vector2 = Ink.px(f.body.pos) + Vector2(0.0, -SHOULDER_H_M * p)
	var m: Vector3 = KronkPoses.magnet(f)
	var ground: Vector2 = Ink.px(Vector2(m.x, m.y))
	var disc: Vector2 = ground + Vector2(0.0, -m.z * p)
	ci.draw_circle(ground, DISC_M * p * 0.9, Color(Ink.INK, 0.28))  # its shadow on the floor
	ci.draw_line(root, disc, Ink.INK, 16.0)
	ci.draw_line(root, disc, RUST, 9.0)
	ci.draw_dashed_line(root, disc, HAZARD, 3.0, 14.0)
	ci.draw_circle(disc, DISC_M * p, Ink.INK)
	ci.draw_circle(disc, DISC_M * p - 4.0, STEEL)
	ci.draw_arc(disc, DISC_M * p * 0.72, 0.0, TAU, 28, HAZARD, 7.0)
	ci.draw_circle(disc, DISC_M * p * 0.34, RUST_DARK)
	var claw: Vector2 = Ink.px(KronkPoses.claw_at(f)) + Vector2(0.0, -1.2 * p)
	var elbow: Vector2 = Ink.px(f.body.pos) + Vector2(0.0, -2.6 * p)
	ci.draw_line(elbow, claw, Ink.INK, 13.0)
	ci.draw_line(elbow, claw, RUST, 7.0)
	var grip: Vector2 = (claw - elbow).normalized()
	for side: float in [-0.6, 0.0, 0.6]:
		ci.draw_line(claw, claw + grip.rotated(side) * 0.7 * p, Ink.INK, 6.0)


## The halo's chunks over their shadows; through the hurl's tell they gather at the magnet, and
## for HURL_TICKS after it the spent scrap flies down the fan.
func halo(ci: CanvasItem, f: BossFight, h: KronkHalo) -> void:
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
		ci.draw_circle(Ink.px(at), c.radius_m * p * 0.8, Color(Ink.INK, 0.25))
		_scrap(ci, Ink.px(at) + Vector2(0.0, -1.6 * p), c.radius_m * p, float(c.id) + h.angle)
	var since: int = f.now() - h.hurl_tick
	if h.hurl_tick < 0 or since > HURL_TICKS or f.attack == null:
		return
	var k: float = float(since) / float(HURL_TICKS)
	for i: int in h.tuning.halo_max:
		var spread: float = (
			deg_to_rad(f.attack.arc_deg) * (float(i) / float(h.tuning.halo_max - 1) - 0.5)
		)
		var fly: Vector2 = f.origin + f.aim.rotated(spread * 0.9) * (REST_M + HURL_M * k)
		_scrap(ci, Ink.px(fly) + Vector2(0.0, -1.2 * p * (1.0 - k)), 0.7 * p, float(i) + k * 9.0)


## The solid scrap heaps.
func heaps(ci: CanvasItem, boxes: Array[Rect2]) -> void:
	var p: float = Ink.PX_PER_M
	for b: Rect2 in boxes:
		var r: Rect2 = Rect2(b.position * p, b.size * p)
		ci.draw_rect(r.grow(3.0), Ink.INK)
		ci.draw_rect(r, RUST_DARK)
		ci.draw_rect(Rect2(r.position + r.size * 0.12, r.size * 0.5), RUST)
		ci.draw_rect(
			Rect2(r.position + r.size * Vector2(0.5, 0.45), r.size * 0.38), STEEL.darkened(0.3)
		)
		ci.draw_line(r.position, r.end, Color(Ink.INK, 0.5), 3.0)


## The pull: through its tell and its active window rings run inward down the fan (it reads as
## a pull, not a blast); while Rivet is dragged, field lines tie him to the magnet.
func pull(ci: CanvasItem, f: BossFight, moves: KronkMoves, rivet: Vector2) -> void:
	var a: BossAttack = f.attack
	var telling: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if a != null and a.id == moves.tuning.pull_attack and telling:
		var half: float = deg_to_rad(a.arc_deg) * 0.5
		var mid: float = f.aim.angle()
		for k: int in PULL_RINGS:
			var run: float = fposmod(float(f.now()) * PULL_RUN + float(k) / PULL_RINGS, 1.0)
			var r: float = a.range_m * (1.0 - run) * PX
			ci.draw_arc(
				px(f.origin), r, mid - half, mid + half, 24, Color(Ink.CREAM, run * 0.6), 4.0
			)
	if moves.pull_left <= 0 or rivet == Vector2.INF:
		return
	var m: Vector3 = KronkPoses.magnet(f)
	var from: Vector2 = px(rivet)
	var to: Vector2 = px(Vector2(m.x, m.y))
	var side: Vector2 = (to - from).normalized().orthogonal()
	for k: float in [-1.0, 0.0, 1.0]:
		var bend: Vector2 = from.lerp(to, 0.5) + side * k * 26.0
		ci.draw_polyline(PackedVector2Array([from, bend, to]), Color(Ink.CREAM, 0.7), 3.0)


## A hooded scrap cultist (first pass: a robe, a hood, a hook arm along its facing).
func cultist(ci: CanvasItem, c: BossFight) -> void:
	var p: float = Ink.PX_PER_M
	var at: Vector2 = Ink.px(c.body.pos)
	var r: float = c.body.radius_m * p
	ci.draw_circle(at, r * 1.1, Color(Ink.INK, 0.25))
	var robe: PackedVector2Array = PackedVector2Array(
		[
			at + Vector2(-r, 0.0),
			at + Vector2(r, 0.0),
			at + Vector2(r * 0.6, -r * 2.6),
			at + Vector2(-r * 0.6, -r * 2.6),
		]
	)
	ci.draw_colored_polygon(robe, Ink.INK)
	ci.draw_colored_polygon(
		PackedVector2Array([robe[0] + Vector2(3, -2), robe[1] + Vector2(-3, -2), robe[2], robe[3]]),
		HOOD
	)
	ci.draw_circle(at + Vector2(0.0, -r * 2.9), r * 0.75, Ink.INK)
	ci.draw_circle(at + Vector2(0.0, -r * 2.9), r * 0.55, STEEL)
	var reach: float = 1.2 if c.state == BossFight.State.ACTIVE else 0.7
	var hand: Vector2 = at + Vector2(0.0, -r * 1.6)
	ci.draw_line(hand, hand + c.body.facing * reach * p, Ink.INK, 6.0)
	ci.draw_line(hand, hand + c.body.facing * reach * p, HAZARD, 2.0)


func _scrap(ci: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	var pts: Array[Vector2] = []
	var inner: Array[Vector2] = []
	for i: int in 5:
		var k: float = 0.7 + 0.3 * absf(sin(turn * 1.7 + float(i) * 2.1))
		var off: Vector2 = Vector2.from_angle(turn + TAU * float(i) / 5.0) * r * k
		pts.append(at + off)
		inner.append(at + off * 0.72)
	ci.draw_colored_polygon(PackedVector2Array(pts), Ink.INK)
	var fill: Color = RUST if int(turn) % 2 == 0 else STEEL.darkened(0.25)
	ci.draw_colored_polygon(PackedVector2Array(inner), fill)
