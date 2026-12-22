class_name LampShadowBody
extends RefCounted
## n43 light: one body LampShadows can throw, found on the actor layer: a rig (Rivet, the squad, the
## people near the camera) or a whole-figure card (the machines, the bosses). Its shadow is its
## drawn cell laid on the ground: the drawing's height runs away from the light, its width across.
## A rig still drawn from parts throws RigCastShadows' plain figure instead. Render only.

## The strip's rows from the feet to the head (the fade is per vertex).
const ROWS: int = 5
## The narrowest a silhouette turns (a light straight to the side sees the figure's profile).
const PROFILE_K: float = 0.5
## A cell whose bottom edge ends this far (px) above the feet is a bust, not a whole figure.
const BUST_PX: float = 14.0
## How much ink the head end keeps.
const HEAD_INK: float = 0.55
## The longest shadow (px): a boss's stays inside the room's middle.
const LONGEST_PX: float = 96.0
## A hull's shadow may be this much longer (it starts under a body metres wide), and narrows to
## HULL_TOP_K of its foot.
const HULL_REACH_K: float = 1.5
const HULL_TOP_K: float = 0.72
const HULL_ARC: int = 9
## The silhouette starts this far (px) back under the body: a leap's would else lie apart from it.
const TUCK_PX: float = 9.0

static var _index: PackedInt32Array = PackedInt32Array()

var node: Node2D = null
var id: int = 0
## A body drawn by hand (Kronk, Krump's suit, Servo's rack) throws its hull instead of a cell: its
## half-width and height (px) and where it stands; BossRoom keeps them. ZERO = a drawn cell.
var hull: Vector2 = Vector2.ZERO
var hull_at: Vector2 = Vector2.ZERO


## Every body on actor layer `layer`: rigs and whole-figure cards up to four levels down.
static func collect(layer: Node) -> Array[LampShadowBody]:
	var out: Array[LampShadowBody] = []
	_walk(layer, -1, out)
	return out


static func _walk(n: Node, depth: int, out: Array[LampShadowBody]) -> void:
	if n is CutRig or n is CastFarCard:
		var b: LampShadowBody = LampShadowBody.new()
		b.node = n as Node2D
		b.id = n.get_instance_id()
		out.append(b)
		return
	if depth >= 3:
		return
	for c: Node in n.get_children():
		_walk(c, depth + 1, out)


## True while the body is on screen and upright (a dead rig has a corpse's own shadow).
func stands() -> bool:
	if hull != Vector2.ZERO:
		return true
	if not is_instance_valid(node) or not node.is_visible_in_tree():
		return false
	var rig: CutRig = node as CutRig
	return rig == null or not rig.dead


## The ground point under the body (the actor canvas's px).
func feet() -> Vector2:
	if hull != Vector2.ZERO:
		return hull_at
	var rig: CutRig = node as CutRig
	if rig != null:
		return rig.global_position + RigCastShadows.card_push(rig)
	for c: Node in node.get_children():  # the card's own contact shadow lies on the ground point
		if c is CardContactShadow or c is NewFoeMarks:
			return (c as Node2D).global_position
	var s: Sprite2D = node as Sprite2D
	var r: Rect2 = s.get_global_transform() * s.get_rect()
	return Vector2(r.get_center().x, r.end.y)


func feet_m() -> Vector2:
	return feet() / SimConst.PX_PER_M


## The whole-figure sprite that is this body's drawing now, or null.
func figure() -> Sprite2D:
	var rig: CutRig = node as CutRig
	var s: Sprite2D = rig.head_card if rig != null else node as Sprite2D
	if s != null and rig != null and s.scale == Vector2.ZERO:
		s = _stand_in(s)  # the King's pose card draws in the bust's place
	if s == null or s.texture == null or not s.is_visible_in_tree():
		return null
	var r: Rect2 = s.get_global_transform() * s.get_rect()
	return s if r.end.y > feet().y - BUST_PX else null


## The card shown in the place of `card` (shrunk to nothing): the tallest one beside it, or null.
static func _stand_in(card: Sprite2D) -> Sprite2D:
	var best: Sprite2D = null
	for c: Node in card.get_parent().get_children():
		var s: Sprite2D = c as Sprite2D
		if s == null or s == card or not s.visible or s.texture == null:
			continue
		if best == null or s.get_rect().size.y * s.scale.y > best.get_rect().size.y * best.scale.y:
			best = s
	return best


## Draws the shadow on `ci`: away along `dir`, `len_k` body heights long, `k` strong.
func throw_on(ci: CanvasItem, dir: Vector2, len_k: float, k: float) -> void:
	if hull != Vector2.ZERO:
		_throw_hull(ci, dir, minf(len_k * hull.y, LONGEST_PX * HULL_REACH_K), k)
		return
	var s: Sprite2D = figure()
	var at: Vector2 = feet()
	if s == null:
		var rig: CutRig = node as CutRig
		if rig != null:
			_throw_parts(ci, at, dir, RigCastShadows.hip_px(rig) * len_k, k)
		return
	var r: Rect2 = s.get_rect()
	var xf: Transform2D = s.get_global_transform()
	var tall: float = maxf(at.y - (xf * r).position.y, 1.0)
	var foot: Vector2 = at - dir * TUCK_PX
	var basis: Transform2D = ground_basis(dir, minf(len_k, LONGEST_PX / tall), foot)
	var pts: PackedVector2Array = PackedVector2Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var cell: Rect2 = cell_uv(s)
	for i: int in ROWS + 1:
		var v: float = 1.0 - float(i) / ROWS  # the cell's bottom edge first
		for side: int in 2:
			var p: Vector2 = xf * (r.position + r.size * Vector2(side, v)) - at
			var up: float = clampf(-p.y / tall, 0.0, 1.0)
			@warning_ignore("return_value_discarded")
			pts.append(basis * p)
			@warning_ignore("return_value_discarded")
			uvs.append(cell.position + cell.size * Vector2(1 - side if s.flip_h else side, v))
			@warning_ignore("return_value_discarded")
			cols.append(Color(up, 0.0, 0.0, k * lerpf(1.0, HEAD_INK, up)))
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), strip(), pts, cols, uvs, [], [], s.texture.get_rid()
	)


## Maps a drawn point relative to the feet (x across, -y up) onto the ground: up runs along `dir`
## x `len_k`, across runs square to it, narrower as the light comes from the side.
static func ground_basis(dir: Vector2, len_k: float, at: Vector2) -> Transform2D:
	var side: float = 1.0 if dir.y >= 0.0 else -1.0
	var across: Vector2 = Vector2(dir.y, -dir.x) * side
	return Transform2D(across * maxf(absf(dir.y), PROFILE_K), -dir * len_k, at)


## The drawn cell of `s` in texture uv.
static func cell_uv(s: Sprite2D) -> Rect2:
	var size: Vector2 = Vector2(1.0 / s.hframes, 1.0 / s.vframes)
	if s.region_enabled:
		var tex: Vector2 = s.texture.get_size()
		var region: Rect2 = Rect2(s.region_rect.position / tex, s.region_rect.size / tex)
		size = region.size * size
		return Rect2(region.position + size * Vector2(s.frame_coords), size)
	return Rect2(size * Vector2(s.frame_coords), size)


## The triangle indices of the strip (two points a row).
static func strip() -> PackedInt32Array:
	if _index.is_empty():
		for i: int in ROWS:
			var a: int = i * 2
			_index.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	return _index


func _throw_parts(ci: CanvasItem, at: Vector2, dir: Vector2, hip: float, k: float) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	var tall: float = maxf(hip * RigCastShadows.BODY_IN_HIPS, 1.0)
	for p: Vector2 in RigCastShadows.figure(Vector2.ZERO, dir, hip):
		var up: float = clampf(p.dot(dir) / tall, 0.0, 1.0)
		@warning_ignore("return_value_discarded")
		out.append(at + p)
		@warning_ignore("return_value_discarded")
		cols.append(Color(up, 0.0, 0.0, k * lerpf(1.0, HEAD_INK, up)))
	ci.draw_polygon(out, cols)


## The hull's shadow: from half round its foot to half round its narrower top, `reach` px away.
func _throw_hull(ci: CanvasItem, dir: Vector2, reach: float, k: float) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	var cols: PackedColorArray = PackedColorArray()
	for end: int in 2:
		for i: int in HULL_ARC:
			var a: float = PI * (0.5 + float(i) / (HULL_ARC - 1)) + PI * end
			var r: float = hull.x * (HULL_TOP_K if end == 1 else 1.0)
			var p: Vector2 = Vector2.from_angle(dir.angle() + a) * r + dir * reach * end
			@warning_ignore("return_value_discarded")
			out.append(hull_at + p)
			@warning_ignore("return_value_discarded")
			cols.append(Color(float(end), 0.0, 0.0, k * (HEAD_INK if end == 1 else 1.0)))
	ci.draw_polygon(out, cols)
