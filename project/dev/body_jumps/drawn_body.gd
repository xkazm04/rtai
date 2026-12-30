class_name DrawnBody
extends RefCounted
## Where a body is on screen: the sprite that shows it now, and the middle of the ink of its cell
## in world metres. The rig's own card, the lying sprite under it, the sprites a rig left behind,
## a far wave card or a machine's card, whichever is up.

## (texture path, cell, mirrored) -> the middle of the ink, px from the cell's middle.
static var _ink: Dictionary[String, Vector2] = {}

var at: Vector2 = Vector2.INF
## "rig", "fall", "lying", "kept", "far", "machine".
var by: String = ""
var cell: int = -1
var rows: int = 1
var sheet: String = ""


static func of_foe(cast: ArenaRigs, h: Fighter) -> DrawnBody:
	if cast.robots != null and ArenaRobotRigs.takes(h):
		var rig: CutRig = cast.robots.rig_for(h.id)
		return of_sprite(RobotDeaths.card_of(rig) if rig != null else null, "machine")
	var far: Sprite2D = cast.wave_cards.card_for(h.id) if cast.wave_cards != null else null
	if far != null and far.is_visible_in_tree():
		return of_sprite(far, "far")
	return of_person(cast.rigs, h.id)


static func of_person(rigs: CharacterRigs, actor: int) -> DrawnBody:
	var kept: Sprite2D = rigs.rest.top_sprite(actor)
	if kept != null:
		return of_sprite(kept, "kept")
	var rig: CutRig = rigs.rig_for(actor)
	if rig == null or rig.head_card == null or not rig.head_card.is_visible_in_tree():
		return null
	var lying: Sprite2D = rig.head_card.get_node_or_null(StreetDeadPlan.NODE) as Sprite2D
	if lying != null:
		return of_sprite(lying, "lying")
	return of_sprite(rig.head_card, "fall" if StreetWalkerFall.down(rig) else "rig")


static func of_sprite(s: Sprite2D, how: String) -> DrawnBody:
	if s == null or s.texture == null or not s.is_visible_in_tree():
		return null
	var b: DrawnBody = DrawnBody.new()
	b.by = how
	b.cell = s.frame
	b.rows = s.vframes
	b.sheet = s.texture.resource_path.get_file().get_basename()
	b.at = s.global_transform * _middle(s) / SimConst.PX_PER_M
	return b


static func _middle(s: Sprite2D) -> Vector2:
	var key: String = "%d %d %s" % [s.texture.get_rid().get_id(), s.frame, s.flip_h]
	if not _ink.has(key):
		var image: Image = s.texture.get_image()
		var size: Vector2 = s.texture.get_size() / Vector2(s.hframes, s.vframes)
		var mid: Vector2 = size * 0.5
		if image != null and not image.is_empty():
			if image.is_compressed() and image.decompress() != OK:
				return Vector2.ZERO
			var cell_at: Rect2i = Rect2i(Vector2(s.frame_coords) * size, size)
			var ink: Rect2i = image.get_region(cell_at).get_used_rect()
			if ink.has_area():
				mid = Vector2(ink.position) + Vector2(ink.size) * 0.5
		mid -= size * 0.5
		_ink[key] = Vector2(-mid.x, mid.y) if s.flip_h else mid
	var half: Vector2 = s.texture.get_size() / Vector2(s.hframes, s.vframes) * 0.5
	return s.offset + _ink[key] + (Vector2.ZERO if s.centered else half)
