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

var _cells: Dictionary[Texture2D, Dictionary] = {}
var _images: Array[Image] = []
var _grounds: Array[Vector2i] = []
var _bounds_at_contact: Array[Rect2i] = []


func put_attacker_behind(cast: ArenaRigs, attacker_id: int) -> void:
	var rig: CutRig = cast.rigs.rig_for(attacker_id)
	if rig != null:
		rig.z_index = -4 * RigDepthSort.STEP
	for node: Node in cast.rigs.get_parent().get_children():
		if node is RivetHeldView or node is WeaponMagView:
			(node as Node2D).z_index = cast.rigs.z_index - 3 * RigDepthSort.STEP


func keep(im: Image, cast: ArenaRigs, facts: MatrixFacts) -> void:
	# The camera follows the body. Register every column to the same point on the street.
	var canvas: Transform2D = cast.rigs.get_canvas_transform()
	var ground: Vector2i = Vector2i((canvas * (facts.contact_ground * SimConst.PX_PER_M)).round())
	var body: Rect2 = _body_bounds(cast, facts)
	if body.has_area():
		var corner: Vector2i = Vector2i(body.position.floor())
		var bounds: Rect2i = Rect2i(corner - ground, Vector2i(body.end.ceil()) - corner)
		_bounds_at_contact.append(bounds.grow(2))
	_images.append(im)
	_grounds.append(ground)


static func strip_rect(first: Rect2i, bodies: Array[Rect2i], lethal: bool) -> Rect2i:
	var whole: Rect2i = first
	for body: Rect2i in bodies:
		if body.has_area():
			whole = whole.merge(body)
	if lethal:
		return whole
	var size_px: Vector2i = whole.size.min(first.size * 2)
	# At the cap, keep the first frame and as much travel on either side as fits.
	var corner: Vector2i = whole.position.clamp(first.end - size_px, first.position)
	return Rect2i(corner, size_px)


func strip(kind: StringName, side: int, lethal: bool) -> Image:
	var foot: Vector2 = Vector2(0.5, 0.84 if kind == &"war_machine" else 0.70)
	if not lethal:
		foot = HIT_FRAMING.get(kind, foot)
	var first: Rect2i = Rect2i(-Vector2i((side * foot).round()), Vector2i(side, side))
	var rect: Rect2i = strip_rect(first, _bounds_at_contact, lethal)
	var width: int = rect.size.x * _images.size()
	var out: Image = Image.create_empty(width, rect.size.y, false, Image.FORMAT_RGB8)
	out.fill(Color("#e3e8df"))
	for i: int in _images.size():
		var im: Image = _images[i]
		var corner: Vector2i = rect.position + _grounds[i]
		var viewport: Rect2i = Rect2i(Vector2i.ZERO, im.get_size())
		var src: Rect2i = Rect2i(corner, rect.size).intersection(viewport)
		im.convert(Image.FORMAT_RGB8)
		out.blit_rect(im, src, Vector2i(i * rect.size.x, 0) + src.position - corner)
	return out


func _body_bounds(cast: ArenaRigs, facts: MatrixFacts) -> Rect2:
	var hook: BrutalityHook = facts.session.kills_hook
	if facts.serial >= 0 and hook.view._holders.has(facts.serial):
		var remains: Rect2 = _bounds(hook.view._holders[facts.serial])
		if remains.has_area():
			return remains
	var death: Rect2 = robot_death_bounds(cast, facts.victim.id)
	if death.has_area():
		return death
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


## n36 routes2 W3: a robot's type death as drawn (its pivot: the copy, the cut halves, the trunk;
## and a burst's thrown regions), so a lethal strip keeps the parts that slide or fly off.
func robot_death_bounds(cast: ArenaRigs, id: int) -> Rect2:
	var fx: RobotDeathFx = cast.robots.deaths.fx_of(id) if cast.robots != null else null
	if fx == null:
		return Rect2()
	var box: Rect2 = _bounds(fx.pivot)
	if fx is RobotDeathBurst:
		box = _union(box, _bounds((fx as RobotDeathBurst).flyer))
	return box


func _bounds(node: Node) -> Rect2:
	var item: CanvasItem = node as CanvasItem
	if item != null and not item.is_visible_in_tree():
		return Rect2()
	var box: Rect2 = Rect2()
	var sprite: Sprite2D = node as Sprite2D
	if item != null and sprite == null:
		var drawn: Rect2 = RenderingServer.debug_canvas_item_get_rect(item.get_canvas_item())
		box = item.get_global_transform_with_canvas() * drawn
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
