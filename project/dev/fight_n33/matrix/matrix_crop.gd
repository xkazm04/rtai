class_name MatrixCrop
extends RefCounted
## Measure the current drawing after the view has posed. A card's transparent padding,
## its ground point and a detached weapon can all be far from the visible body.

const CARDS: Array[StringName] = [
	FoeThugCardView.CARD,
	FoeShieldCardView.CARD,
	FoeGunnerCardView.CARD,
	FoeTurretCardView.CARD,
	FoeWarCardView.CARD,
]
const HIT_FRAMING: Dictionary[StringName, Vector2] = {
	&"robot_thug": Vector2(0.49, 0.84), &"swat": Vector2(0.48, 0.70)
}

var tile: Vector2i = Vector2i.ZERO
var _cells: Dictionary[Texture2D, Dictionary] = {}
var _images: Array[Image] = []
var _rects: Array[Rect2i] = []


func put_attacker_behind(cast: ArenaRigs, attacker_id: int) -> void:
	var rig: CutRig = cast.rigs.rig_for(attacker_id)
	if rig != null:
		rig.z_index = -4 * RigDepthSort.STEP
	for node: Node in cast.rigs.get_parent().get_children():
		if node is RivetHeldView or node is WeaponMagView:
			(node as Node2D).z_index = cast.rigs.z_index - 3 * RigDepthSort.STEP


func frame(cast: ArenaRigs, facts: MatrixFacts, anchor: Vector2, side: int, lethal: bool) -> Rect2i:
	var size_px: Vector2i = Vector2i(side, side)
	var kind: StringName = facts.victim.archetype
	if facts.weapon in MeleeWound.MELEE_IDS or (lethal and facts.style == &"blowback"):
		var body: Rect2 = _body_bounds(cast, facts)
		if body.has_area():
			# Keep an oversized pose or separated halves at native resolution.
			size_px = size_px.max(Vector2i(body.size.ceil()) + Vector2i(4, 4))
			return Rect2i(Vector2i((body.get_center() - Vector2(size_px) * 0.5).round()), size_px)
	var at: Vector2 = (
		cast.rigs.get_canvas_transform() * (facts.crop_focus(anchor) * SimConst.PX_PER_M)
	)
	var foot: Vector2 = Vector2(0.5, 0.84 if kind == &"war_machine" else 0.70)
	if not lethal:
		foot = HIT_FRAMING.get(kind, foot)
	return Rect2i(Vector2i(at - side * foot), size_px)


func keep(im: Image, rect: Rect2i) -> void:
	tile = tile.max(rect.size)
	_images.append(im)
	_rects.append(rect)


func strip() -> Image:
	var out: Image = Image.create_empty(tile.x * _images.size(), tile.y, false, Image.FORMAT_RGB8)
	for i: int in _images.size():
		var im: Image = _images[i]
		var corner: Vector2i = _rects[i].get_center() - tile / 2
		corner = corner.clamp(Vector2i.ZERO, im.get_size() - tile)
		im.convert(Image.FORMAT_RGB8)
		out.blit_rect(im, Rect2i(corner, tile), Vector2i(i * tile.x, 0))
	return out


func _body_bounds(cast: ArenaRigs, facts: MatrixFacts) -> Rect2:
	var hook: BrutalityHook = facts.session.kills_hook
	if facts.serial >= 0:
		var remains: Rect2 = Rect2()
		var gibs: GibSim = hook.kills.gibs
		for i: int in GibSim.CAPACITY:
			if gibs.kill_of[i] != facts.serial or gibs.piece[i] >= SignatureKill.KIT:
				continue
			var part: Node2D = hook.view._node(i)
			if part != null and gibs.piece[i] != SignatureKill.HAT:
				remains = _union(remains, _bounds(part))
		if remains.has_area():
			return remains
	var rig: CutRig = RobotShutdownFx.rig_for(cast, facts.victim.id)
	if rig != null:
		for key: StringName in CARDS:
			if rig.has_meta(key):
				var card: Sprite2D = rig.get_meta(key)
				if card.is_visible_in_tree():
					return _bounds(card)
		if rig.is_visible_in_tree():
			return _bounds(rig)
	var rest: Sprite2D = cast.rigs.rest.top_sprite(facts.victim.id)
	return _bounds(rest) if rest != null else Rect2()


func _bounds(node: Node) -> Rect2:
	var item: CanvasItem = node as CanvasItem
	if item != null and not item.is_visible_in_tree():
		return Rect2()
	var box: Rect2 = Rect2()
	var sprite: Sprite2D = node as Sprite2D
	for child: Node in node.get_children():
		box = _union(box, _bounds(child))
	if sprite == null or sprite.texture == null:
		return box
	var ink: Rect2 = _sprite_ink(sprite)
	if sprite.clip_children == CanvasItem.CLIP_CHILDREN_ONLY:
		return box.intersection(ink)
	return _union(box, ink)


func _sprite_ink(sprite: Sprite2D) -> Rect2:
	var cell: Rect2 = sprite.get_rect()
	var src: Rect2i = Rect2i(Vector2(sprite.frame_coords) * cell.size, cell.size)
	if sprite.region_enabled:
		src.position += Vector2i(sprite.region_rect.position)
	var tex: Texture2D = sprite.texture
	if not _cells.has(tex):
		_cells[tex] = {}
	if not _cells[tex].has(src):
		var im: Image = tex.get_image()
		if im.is_compressed():
			var err: Error = im.decompress()
			assert(err == OK)
		_cells[tex][src] = im.get_region(src).get_used_rect()
	var used: Rect2i = _cells[tex][src]
	var ink: Rect2 = Rect2(used)
	if sprite.flip_h:
		ink.position.x = cell.size.x - ink.end.x
	if sprite.flip_v:
		ink.position.y = cell.size.y - ink.end.y
	ink.position += cell.position
	return sprite.get_global_transform_with_canvas() * ink


func _union(a: Rect2, b: Rect2) -> Rect2:
	if not a.has_area():
		return b
	return a.merge(b) if b.has_area() else a
