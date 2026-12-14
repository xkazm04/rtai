class_name FigureTop
extends RefCounted
## n36 hudfx: where a fighter's figure is drawn on screen (viewport px): the top of its head and
## its foot, read off the node that draws it, never the sim radius. A card stands on its origin;
## its top is CELL_TOP of the cell above it (the cell's own top edge floated the 64 px/m thug's
## bar 40 px over his head; SparkBody's 0.85 would cut into it). Robots: their shown
## card (ArenaRobotRigs); people: the rig's standing card (a cast card, or the head card under a
## tilted view, whose rect top is the head), else the pooled-out far card (FoeCastView) or the wave
## card; anything else (quest 1's sprite cast, a rig drawn without a card): FALLBACK_M above its
## sim point on the rigs' world (or the cast view's). Render only.

const FALLBACK_M: float = 1.9
## The drawn head top as a share of a card's cell above its foot row.
const CELL_TOP: float = 0.93
## How long the search for the arena rigs and the far cards waits after a miss (frames).
const RETRY_FRAMES: int = 30

var _view: CollectCallView
var _cast: ArenaRigs
var _foes: FoeCastView = null
var _next_look: int = 0


func _init(view: CollectCallView, cast: ArenaRigs = null) -> void:
	_view = view
	_cast = cast


## (top.x, top.y, foot.x, foot.y) of `h` as drawn, viewport px; x = INF when nothing places it.
func locate(h: Fighter) -> Vector4:
	_find()
	if _cast != null:
		var robot: bool = _cast.robots != null and ArenaRobotRigs.takes(h)
		var rig: CutRig = _cast.robots.rig_for(h.id) if robot else _cast.rigs.rig_for(h.id)
		var card: Sprite2D = SparkBody.card_of(rig) if robot and rig != null else null
		if card != null and card.is_visible_in_tree():  # a robot's card stands in for its rig
			return _join(figure_top(card), _origin(card))
		if rig != null and rig.is_visible_in_tree():
			card = rig.head_card
			if card != null and card.is_visible_in_tree():
				return _join(figure_top(card), _origin(rig))
			var top: Vector2 = parts_top(rig)  # drawn as cut parts (a near rig at 64 px/m)
			if top.is_finite():
				return _join(top, _origin(rig))
		var far: Sprite2D = _far_card(h.id)
		if far != null:
			return _join(figure_top(far), _origin(far))
	return _fallback(h)


## The standing card that draws `h` near Rivet, or null (far away, or drawn as cut parts).
func card_of(h: Fighter) -> Sprite2D:
	if _cast == null:
		return null
	var robot: bool = _cast.robots != null and ArenaRobotRigs.takes(h)
	var rig: CutRig = _cast.robots.rig_for(h.id) if robot else _cast.rigs.rig_for(h.id)
	if rig == null:
		return null
	return SparkBody.card_of(rig) if robot else rig.head_card


## The top centre of `card`'s drawn figure on screen: CELL_TOP of its cell above its origin.
static func figure_top(card: Sprite2D) -> Vector2:
	var r: Rect2 = card.get_rect()
	var up: float = r.position.y * CELL_TOP * NewFoeCard.top_k(card)  # n40 foes: a slumped kind
	return card.get_global_transform_with_canvas() * Vector2(r.get_center().x, up)


## The highest drawn point of a rig drawn as cut parts: the top of its head or torso sprite
## (whichever reaches higher on screen, all four corners through its turn); INF when neither shows.
static func parts_top(rig: CutRig) -> Vector2:
	var best: Vector2 = Vector2(INF, INF)
	for spr: Sprite2D in [rig.head_spr, rig.torso_spr]:
		if spr == null or not spr.is_visible_in_tree():
			continue
		var r: Rect2 = spr.get_rect()
		var xf: Transform2D = spr.get_global_transform_with_canvas()
		var c: Vector2 = xf * r.get_center()
		var p: Vector2 = r.position
		var e: Vector2 = r.end
		for corner: Vector2 in [p, Vector2(e.x, p.y), e, Vector2(p.x, e.y)]:
			var y: float = (xf * corner).y
			if y < best.y:
				best = Vector2(c.x, y)
	return best


func _far_card(id: int) -> Sprite2D:
	var card: Sprite2D = _foes.card_for(id) if is_instance_valid(_foes) else null
	if (card == null or not card.is_visible_in_tree()) and _cast.wave_cards != null:
		card = _cast.wave_cards.card_for(id)
	return card if card != null and card.is_visible_in_tree() else null


func _fallback(h: Fighter) -> Vector4:
	var world: CanvasItem = _world()
	if world == null:
		return Vector4(INF, INF, INF, INF)
	var unit: float = SimConst.PX_PER_M if _cast != null else Ink.PX_PER_M
	var xf: Transform2D = world.get_global_transform_with_canvas()
	var foot: Vector2 = xf * (h.pos * unit)
	return _join(xf * ((h.pos - Vector2(0.0, FALLBACK_M)) * unit), foot)


## World px (the rigs' own, else the cast view's) to viewport px; identity before they are placed.
func world_xf() -> Transform2D:
	var world: CanvasItem = _world()
	return world.get_global_transform_with_canvas() if world != null else Transform2D.IDENTITY


func _world() -> CanvasItem:
	var world: CanvasItem = _cast.rigs if _cast != null else (_view.cast_view if _view else null)
	return world if is_instance_valid(world) and world.is_inside_tree() else null


## The arena rigs beside the view (the gauntlet, survival and quest 1 add them to the view's
## parent) and the far cards' layer among the rigs' children; retried every RETRY_FRAMES.
func _find() -> void:
	if (_cast != null and is_instance_valid(_foes)) or Engine.get_process_frames() < _next_look:
		return
	_next_look = Engine.get_process_frames() + RETRY_FRAMES
	if _cast == null and _view != null and _view.get_parent() != null:
		for child: Node in _view.get_parent().get_children():
			if child is ArenaRigs:
				_cast = child as ArenaRigs
	if _cast == null or _cast.rigs == null:
		return
	for child: Node in _cast.rigs.get_children():
		if child is FoeCastView:
			_foes = child as FoeCastView


static func _origin(node: CanvasItem) -> Vector2:
	return node.get_global_transform_with_canvas().origin


static func _join(top: Vector2, foot: Vector2) -> Vector4:
	return Vector4(top.x, top.y, foot.x, foot.y)
