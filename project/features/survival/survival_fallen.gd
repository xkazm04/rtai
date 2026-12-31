class_name SurvivalFallen
extends RefCounted
## n45 survival-roof: a signature kill's body copy in the yard. The kill's drawing slides it up to
## four metres along the blow and asks no wall, so a man thrown by the claw lay on top of the yard's
## right wall. Here the ink of the copy is held inside the yard, as the wall would have stopped him.
## KillView places it anew every frame while it flies and leaves it alone afterwards; what is inside
## already is not moved, so both are right. Drawing only.

## (sheet, cell, mirrored) -> the ink of the cell, px from the cell's middle.
static var _ink: Dictionary[String, Rect2] = {}

## The copies' ink this frame (world px) and the points they lie from, for the covering.
var inks: Array[Rect2] = []
var feet: PackedVector2Array = PackedVector2Array()
var _view: KillView = null
var _sprites: Dictionary[int, Array] = {}


## Holds every copy on `layer` inside `yard` (world px); `near`: the drawn pieces he may lie behind.
func step(layer: Node, yard: Rect2, near: Array[Rect2]) -> void:
	inks.clear()
	feet.clear()
	if _view == null:
		for c: Node in layer.get_children():
			_view = c as KillView if c is KillView else _view
		return
	for serial: int in _sprites.keys():
		if not _view._groups.has(serial):
			@warning_ignore("return_value_discarded")
			_sprites.erase(serial)
	for serial: int in _view._groups:
		var body: Node2D = _body(serial)
		var shown: Sprite2D = _shown(serial, body) if body != null else null
		if shown == null or not _asks(shown, yard, near):
			continue
		var ink: Rect2 = shown.global_transform * ink_of(shown)
		var by: Vector2 = back(ink, yard, shown.frame_coords.y == shown.vframes - 1)
		if by != Vector2.ZERO:
			body.global_position += by
			_carry(serial, by)
		inks.append(Rect2(ink.position + by, ink.size))
		@warning_ignore("return_value_discarded")
		feet.append(shown.global_position)


## How far `ink` has to go to lie inside `yard`. The far wall stands behind a man on his feet: only
## one who lies is kept off it.
static func back(ink: Rect2, yard: Rect2, lies: bool) -> Vector2:
	var by: Vector2 = Vector2.ZERO
	by.x = maxf(yard.position.x - ink.position.x, 0.0) + minf(yard.end.x - ink.end.x, 0.0)
	by.y = minf(yard.end.y - ink.end.y, 0.0)
	if lies:
		by.y += maxf(yard.position.y - ink.position.y, 0.0)
	return by


## The marks of the kill that are drawn on him this frame go with him.
func _carry(serial: int, by: Vector2) -> void:
	for d: KillNewStyles.Death in _view.styles.new_fx._deaths:
		if d.serial == serial:
			d.xf.origin += by
			d.feet_px += by
			d.head_px += by


func _body(serial: int) -> Node2D:
	var parts: Array = _view._groups[serial]
	var body: Variant = parts[SignatureKill.BODY] if parts.size() > SignatureKill.BODY else null
	return body if is_instance_valid(body) else null


## The whole drawing of him that is up now (null: he is in pieces, or ash).
func _shown(serial: int, body: Node2D) -> Sprite2D:
	if not _sprites.has(serial):
		_sprites[serial] = body.find_children("*", "Sprite2D", true, false)
	var up: Sprite2D = null
	for n: Node in _sprites[serial].filter(is_instance_valid):
		var s: Sprite2D = n as Sprite2D
		var whole: bool = s.hframes == RigHeadCard.FRAMES and s.name != RigBuild.HALO
		if whole and s.texture != null and s.is_visible_in_tree():
			up = s
	return up


## Is his cell at a wall or a piece at all? The ink is read only then.
static func _asks(s: Sprite2D, yard: Rect2, near: Array[Rect2]) -> bool:
	var cell: Rect2 = s.global_transform * s.get_rect()
	if not yard.encloses(cell):
		return true
	return near.any(func(area: Rect2) -> bool: return area.intersects(cell))


## The drawn part of the cell `s` shows, in its own px.
static func ink_of(s: Sprite2D) -> Rect2:
	var cell: Rect2 = s.get_rect()
	var key: String = "%d %d %s" % [s.texture.get_rid().get_id(), s.frame, s.flip_h]
	if not _ink.has(key):
		var size: Vector2i = Vector2i(cell.size)
		var part: Image = StripReadback.image(s.texture).get_region(
			Rect2i(s.frame_coords * size, size)
		)
		var used: Rect2 = Rect2(part.get_used_rect())
		if s.flip_h:
			used.position.x = cell.size.x - used.end.x
		_ink[key] = used if used.has_area() else Rect2(cell.size * 0.5, Vector2.ZERO)
	var ink: Rect2 = _ink[key]
	return Rect2(cell.position + ink.position, ink.size)
