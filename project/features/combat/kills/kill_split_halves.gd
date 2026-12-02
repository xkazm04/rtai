class_name KillSplitHalves
extends RefCounted
## The two halves of a blade split (KillSplitFx), render only, no RNG: the half-plane clip mask
## each half is drawn through, and (n16 kills-polish, DEFECTS "blade kills" #2) the topple: once the
## hit-stop (and a saw's grind) ends, each half falls away from the cut about its ground point, so
## a cut man drops in two pieces instead of two upright pieces sliding apart. Row
## split_topple_deg: how far each half turns (0 = the before, upright).

## The fall's length (ticks); it eases in (slow, then fast), as a body tips over.
const TOPPLE_TICKS: int = 16
## wk03 CB-05: `--execution-open=on` reads the rows' split_open_m / split_topple_linear (a first-
## contact blade kill opens on the contact ticks instead of standing upright through the hit-stop);
## off (default) is the n36 split.
const OPEN_FLAG: String = "--execution-open"
## The contact ticks over which the halves part (ticks 0..OPEN_TICKS-1 after the hit).
const OPEN_TICKS: int = 3
## A half root's meta: its drawn centre in its own px (KillSplitFx.cut), where its shadow lies.
const SHADOW: StringName = &"split_shadow_at"
## How far from the cut line into its side a half's shadow sits (m).
const SHADOW_IN_M: float = 0.35

static var _white: ImageTexture = null
## Tests: &"on" / &"off" overrides the launch flag; &"" reads it.
static var open_mode: StringName = &""


class Topple:
	extends RefCounted
	var halves: Array[Node2D] = []
	var start: int = 0
	var rad: float = 0.0
	## +1 / -1: the blow's screen side (the way a half falls when the halves are stacked).
	var lean: float = 1.0
	## wk03 CB-05 (--execution-open): the hit tick, the parting (px) and the linear share.
	var hit: int = 0
	var open_px: float = 0.0
	var linear: float = 0.0

	## Reads the row's opening keys when the flag is on (else the n36 split stays).
	func open(row: SignatureKill, tick: int, ppm: float) -> void:
		if not KillSplitHalves.opens():
			return
		hit = tick
		open_px = row.split_open_m * ppm
		linear = clampf(row.split_topple_linear, 0.0, 1.0)

	## The share of the turn at fall progress `k`: linear up to `linear`, then the n16 ease-in,
	## continuous at the seam (k * k from 0 when `linear` is 0).
	func turned(k: float) -> float:
		if k < linear:
			return k * linear
		return k * k

	## The halves' parting this tick: rises over the contact ticks, then holds.
	func parted(tick: int) -> float:
		if open_px <= 0.0 or tick < hit:
			return 0.0
		return open_px * minf(float(tick - hit + 1) / OPEN_TICKS, 1.0)

	## After KillView placed the halves this frame: side by side (a diagonal cut), each turns away
	## from the other; stacked (the saw's level cut), both fall along the blow, off the attacker.
	func pose(tick: int) -> void:
		var k: float = clampf(float(tick - start) / TOPPLE_TICKS, 0.0, 1.0)
		var part: float = parted(tick)
		if (k <= 0.0 and part <= 0.0) or halves.size() < 2:
			return
		var gap: Vector2 = halves[0].position - halves[1].position
		var apart: Vector2 = gap.normalized() * part * 0.5
		for i: int in halves.size():
			var away: float = lean
			if absf(gap.x) > absf(gap.y):
				away = signf(gap.x) * (1.0 if i == 0 else -1.0)
			halves[i].rotation += away * rad * turned(k)
			halves[i].position += apart if i == 0 else -apart


## True when the CB-05 opening is live (`open_mode`, else the flag; default off).
static func opens() -> bool:
	if open_mode != &"":
		return open_mode == &"on"
	return LaunchArgs.value(OPEN_FLAG) == "on"


## n16 kills-polish (DEFECTS 10): where a part's flying shadow goes, in its parent's space: a blade
## half's drawn centre (its root's `SHADOW` meta, set by KillSplitFx.cut) through the root's
## transform, so it follows the topple; any other part: its origin. The top half lay ~1 m from its
## shadow (the root's origin is the body's ground point; the half is drawn above the lifted cut).
static func shadow_at(part: Node2D) -> Vector2:
	if not part.has_meta(SHADOW):
		return part.position
	var local: Vector2 = part.get_meta(SHADOW)
	return part.transform * local


## The topple for `parts`' two halves from tick `start`; null when `deg` is 0 or a half is gone.
static func topple(parts: Array[Node2D], start: int, deg: float, blow_x: float) -> Topple:
	var t: Topple = Topple.new()
	for p: int in [SignatureKill.HALF_A, SignatureKill.HALF_B]:
		if p < parts.size() and parts[p] != null:
			t.halves.append(parts[p])
	if deg <= 0.0 or t.halves.size() < 2:
		return null
	t.start = start
	t.rad = deg_to_rad(deg)
	t.lean = -1.0 if blow_x < 0.0 else 1.0
	return t


## A half-plane (2 m deep) on `side` of the line through `o` along `cut_dir`, clipping its children.
## (A white sprite stretched over the half-plane: a Polygon2D clipped nothing in the 4.7 print.)
static func mask(o: Vector2, cut_dir: Vector2, side: Vector2, view_ppm: float) -> Sprite2D:
	if _white == null:
		var img: Image = Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(img)
	var m: Sprite2D = Sprite2D.new()
	m.texture = _white
	m.centered = false
	var l: float = 2.0 * view_ppm
	var up: float = 1.0 if side.dot(cut_dir.rotated(PI * 0.5)) > 0.0 else -1.0
	m.rotation = cut_dir.angle()
	m.scale = Vector2(l, l * 0.5 * up)  # the 2 px texture: 2l along the cut, l deep
	m.position = o - cut_dir * l
	m.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	return m
