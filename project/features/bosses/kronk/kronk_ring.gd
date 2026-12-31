class_name KronkRing
extends RefCounted
## Kronk's scrap halo as drawn (KronkHalo is the fight's): the chunks in orbit, gathering at the
## magnet through the hurl's tell, and the spent scrap in flight. Render only.

const HURL_TICKS: int = 30
const HURL_M: float = 30.0
## A chunk hangs this high over its place (m).
const HANG_M: float = 1.6


## The halo's chunks over their shadows; through the hurl's tell they gather at the magnet, and
## for HURL_TICKS after it the spent scrap flies down the fan. Called twice a frame: `behind`
## draws the chunks farther up the floor than his feet (under the body), then the rest over it.
## `shares`: how strong each chunk prints (KronkGiveWay: the shadows lie elsewhere); empty = whole.
static func draw(
	ci: CanvasItem,
	f: BossFight,
	h: KronkHalo,
	behind: bool,
	shares: PackedFloat32Array = PackedFloat32Array()
) -> void:
	_chunks(ci, f, h, Vector2(float(behind), 1.0), shares)
	if not behind:
		hurled(ci, f, h)


## n45 kronk-scrap: the chunks' shadows, and the chunks that lie on somebody, for the layer under
## the men.
static func under(
	ci: CanvasItem, f: BossFight, h: KronkHalo, behind: bool, shares: PackedFloat32Array
) -> void:
	for c: Fighter in h.list():
		var at: Vector2 = _place(f, h, c)
		if (at.y < f.body.pos.y) == behind:
			_shadow(ci, at, c, 1.0)
	_chunks(ci, f, h, Vector2(float(behind), 1.0), shares)


## n45 seen: the ring once more for the layer that lights it, as strong as the hurl gathered it.
static func draw_hot(ci: CanvasItem, f: BossFight, h: KronkHalo, behind: bool) -> void:
	var gather: float = gathered(f, h)
	if gather > 0.0:
		_chunks(ci, f, h, Vector2(float(behind), smoothstep(0.0, 0.5, gather)))


## 0..1 through the hurl's tell.
static func gathered(f: BossFight, h: KronkHalo) -> float:
	if f.attack == null or f.attack.id != h.tuning.hurl_attack:
		return 0.0
	if f.state != BossFight.State.WINDUP:
		return 0.0
	return float(f.t) / float(maxi(f.attack.windup, 1))


## The chunks on one side of him (`how.x` 1 = behind) at `how.y` opacity, each times its share.
static func _chunks(
	ci: CanvasItem,
	f: BossFight,
	h: KronkHalo,
	how: Vector2,
	shares: PackedFloat32Array = PackedFloat32Array()
) -> void:
	var p: float = KronkDraw.PX
	for i: int in h.list().size():
		var c: Fighter = h.list()[i]
		var at: Vector2 = _place(f, h, c)
		if (at.y < f.body.pos.y) != (how.x > 0.5):  # each chunk is drawn once: behind him or in front
			continue
		var a: float = how.y
		if shares.is_empty():
			_shadow(ci, at, c, how.y)
		else:
			a *= shares[i] if i < shares.size() else 1.0
		if a <= 0.0:
			continue
		var turn: Vector2 = Vector2(h.angle, c.id)
		_scrap(ci, KronkDraw.px(at) + Vector2(0.0, -HANG_M * p), c.radius_m * p, turn, a)


## Where a chunk is drawn over the floor (m): in orbit, or on its way to the magnet.
static func _place(f: BossFight, h: KronkHalo, c: Fighter) -> Vector2:
	var m: Vector3 = KronkPoses.magnet(f)
	return c.pos.lerp(Vector2(m.x, m.y), gathered(f, h) * 0.85)


static func _shadow(ci: CanvasItem, at: Vector2, c: Fighter, a: float) -> void:
	var r: float = c.radius_m * KronkDraw.PX * 0.8
	ci.draw_circle(KronkDraw.px(at), r, Color(KronkDraw.INK, 0.25 * a))


## The spent scrap flying down the fan for HURL_TICKS.
static func hurled(ci: CanvasItem, f: BossFight, h: KronkHalo) -> void:
	var p: float = KronkDraw.PX
	var since: int = f.now() - h.hurl_tick
	if h.hurl_tick < 0 or since > HURL_TICKS or f.attack == null:
		return
	var k: float = float(since) / float(HURL_TICKS)
	for i: int in h.tuning.halo_max:
		var spread: float = (
			deg_to_rad(f.attack.arc_deg) * (float(i) / float(h.tuning.halo_max - 1) - 0.5)
		)
		var fly: Vector2 = f.origin + f.aim.rotated(spread * 0.9) * (KronkDraw.REST_M + HURL_M * k)
		_scrap(
			ci, KronkDraw.px(fly) + Vector2(0.0, -1.2 * p * (1.0 - k)), 0.7 * p, Vector2(k * 9.0, i)
		)


## One piece of scrap; `turn_kind` is its turn (radians) and which piece it is.
static func _scrap(
	ci: CanvasItem, at: Vector2, r: float, turn_kind: Vector2, a: float = 1.0
) -> void:
	var kind: int = roundi(turn_kind.y)
	KronkScrap.piece(ci, at, r, turn_kind.x + float(kind), kind, Color(KronkDraw.INK, a))
