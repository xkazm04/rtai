class_name KillCharCells
extends RefCounted
## n15 combat (brief item 2, n11 REPORT "a fire death is still brutality's charred silhouette"):
## a burn kill of a kind with the asset lane's drawn charred man (it272 the patrol cop, B;
## it359 the thug, the hooded pedestrian and the riot cop, A, no smoke: charcoal bodies, ember
## cracks; it363 the capped and jogging pedestrians, the punk and the SWAT man, so every kind
## with a burning figure has one; tools/art/street_hit.py CHARS) stands as that
## drawing instead of its card under KillCharFx's char print. KillStyles tags the body group with
## the victim's card row when the parts are cut, and swaps its whole-figure card after the char
## print: the drawn cell for the card's facing, upright, sized as StreetWalkerCards sizes the
## kind's burning figure (the char cells are packed at the burn cells' scale), feet on the card's
## point, its own colours (no char shader). The embers, smoke and crumble stay KillCharFx's.
## Render only. `--char-cells=off` = the char-printed card (the before).

const GRIDS: Dictionary[String, String] = {
	"cop/head_cap": "res://features/characters/art/view/p70/cop_patrol_char_hit.png",
	"cop/head_helmet": "res://features/characters/art/view/p70/cop_riot_char_hit.png",
	"thug": "res://features/characters/art/view/p70/thug_char_hit.png",
	"ped/head_hood": "res://features/characters/art/view/p70/ped_hood_char_hit.png",
	"cop/head_swat": "res://features/characters/art/view/p70/swat_char_hit.png",
	"ped/head_cap": "res://features/characters/art/view/p70/ped_cap_char_hit.png",
	"ped/head_punk": "res://features/characters/art/view/p70/ped_punk_char_hit.png",
	"ped/head_jogger": "res://features/characters/art/view/p70/ped_jogger_char_hit.png",
}
## The burning figure's FILL (StreetWalkerHit.FILL) per grid: the char cells share its scale.
const FILL_OF: Dictionary[String, String] = {
	"cop/head_cap": "cop_patrol_burn_hit.png",
	"cop/head_helmet": "cop_riot_burn_hit.png",
	"thug": "thug_burn_hit.png",
	"ped/head_hood": "ped_hood_burn_hit.png",
	"cop/head_swat": "swat_burn_hit.png",
	"ped/head_cap": "ped_cap_burn_hit.png",
	"ped/head_punk": "ped_punk_burn_hit.png",
	"ped/head_jogger": "ped_jogger_burn_hit.png",
}
## n16 kills-polish item 3 (asset lane A8, it434): the drawn collapse, three cells in the char
## cells' format and scale (tools/art/char_collapse_cells.py): crumbling, slumped on the knees with
## the skull and ribs showing, the ash heap with the skull and the kind's charred gear. Over the
## row's crumble the burnt man plays them instead of fading; the heap stays as his body.
## `--char-collapse=off` = the fade (the before). A kind with no drawing keeps the fade.
const COLLAPSE: Dictionary[String, Texture2D] = {
	"cop/head_cap": preload("res://features/combat/weapons/art/gore/char_collapse_cop_patrol.png"),
	"cop/head_helmet": preload("res://features/combat/weapons/art/gore/char_collapse_cop_riot.png"),
	"thug": preload("res://features/combat/weapons/art/gore/char_collapse_thug.png"),
	"ped/head_hood": preload("res://features/combat/weapons/art/gore/char_collapse_ped_hood.png"),
	"cop/head_swat": preload("res://features/combat/weapons/art/gore/char_collapse_swat.png"),
	"ped/head_cap": preload("res://features/combat/weapons/art/gore/char_collapse_ped_cap.png"),
	"ped/head_punk": preload("res://features/combat/weapons/art/gore/char_collapse_ped_punk.png"),
	"ped/head_jogger":
	preload("res://features/combat/weapons/art/gore/char_collapse_ped_jogger.png"),
}
const KIT_COLLAPSE: Dictionary[String, Texture2D] = {
	"cop/head_helmet":
	preload("res://features/combat/weapons/art/gore/char_collapse_cop_riot_kit.png"),
	"cop/head_swat": preload("res://features/combat/weapons/art/gore/char_collapse_swat_kit.png"),
}
const CAST: String = "cast"
const COLLAPSE_FRAMES: int = 3
const META: StringName = &"kill_char_row"
const CARD: StringName = &"head_card"
## Keep enough of the standing victim's cloth colour for the player to follow him into the ash.
const SOOT: Color = Color(0.58, 0.53, 0.47)

static var _off: int = -1
static var _no_collapse: int = -1


## True unless `--char-cells=off`.
static func enabled() -> bool:
	if _off < 0:
		_off = 1 if ArenaArgs.parse().text("--char-cells") == "off" else 0
	return _off == 0


## Marks `body` (the burn kill's BODY group) with `rig`'s card row when that row has a char grid.
## A rig with no head card (a non-card view, the top reel) has no card to swap: left as it is.
static func tag(body: Node2D, rig: CutRig) -> void:
	if body == null or rig == null or rig.head_card == null or not enabled():
		return
	if not GibCardPieces.cast_donor(rig).is_empty():
		body.set_meta(META, CAST)
		if collapses() and not KillCardFall.path_of(rig).is_empty():
			# Keep the standing ember bounds before the wider, hidden fall grid joins the body.
			@warning_ignore("return_value_discarded")
			KillFigure.cached(body, 8.0)
			@warning_ignore("return_value_discarded")
			KillFallCells.attach(rig, body, Vector2.from_angle(rig.facing))
		return
	var row: String = StreetWalkerCards.row_of(rig)
	if GRIDS.has(row) and ResourceLoader.exists(GRIDS[row]):
		body.set_meta(META, row)


## Swaps the tagged group's card copy to the drawn char cell; returns it (null = not swapped).
static func swap(body: Node2D) -> Sprite2D:
	if body == null or not body.has_meta(META):
		return null
	var card: Sprite2D = body.get_node_or_null(NodePath(String(CARD))) as Sprite2D
	if card == null:
		return null
	var row: String = str(body.get_meta(META))
	if row == CAST:
		card.material = null
		card.self_modulate = SOOT
		return card
	var col: int = card.frame % RigHeadCard.FRAMES if card.hframes == RigHeadCard.FRAMES else 0
	var tex: Texture2D = StreetStrips.get_tex(GRIDS[row])  # PF-06a: counted, warmable
	card.texture = tex
	card.region_enabled = false
	card.hframes = RigHeadCard.FRAMES
	card.vframes = 1
	card.frame = col
	card.material = null
	var cell: Vector2 = Vector2(tex.get_width() / float(RigHeadCard.FRAMES), tex.get_height())
	card.centered = false
	card.offset = Vector2(-cell.x * 0.5, -cell.y * StreetWalkerCards.FOOT_Y)
	var s: float = scale_of(row, tex.get_height())
	card.transform = Transform2D(0.0, Vector2(s, s), 0.0, card.position)
	return card


## The cell's scale in rig px: the kind's standing height x the burning figure's FILL over the
## cell height (StreetWalkerCards.place for a hit grid, without the per-person size jitter).
static func scale_of(row: String, tex_h: int) -> float:
	var h: float = StreetWalkerCards.HEIGHT_BY_ART.get(
		ViewMode.shared().art, StreetWalkerCards.HEIGHT_M
	)
	var fill: float = StreetWalkerHit.FILL.get(FILL_OF.get(row, ""), 1.0)
	return h * CharacterRigs.PX_PER_M * fill / float(tex_h)


## True unless `--char-collapse=off`.
static func collapses() -> bool:
	if _no_collapse < 0:
		_no_collapse = 1 if ArenaArgs.parse().text("--char-collapse") == "off" else 0
	return _no_collapse == 0


## The collapse cell for crumble `k` (0..1; 0 = still standing: -1, keep the char cell).
static func collapse_frame(k: float) -> int:
	return -1 if k <= 0.0 else mini(int(k * COLLAPSE_FRAMES), COLLAPSE_FRAMES - 1)


## Shows the swapped body's collapse cell at crumble `k`; false when its kind has none (fade).
static func collapse(body: Node2D, k: float) -> bool:
	if body == null or not body.has_meta(META) or not collapses():
		return false
	var row: String = str(body.get_meta(META))
	var card: Sprite2D = body.get_node_or_null(NodePath(String(CARD))) as Sprite2D
	if row == CAST and card != null:
		var fall: Sprite2D = KillFallCells.of(body)
		if fall != null and k > 0.0:
			card.hide()
			fall.show()
			fall.material = null
			fall.self_modulate = SOOT.lerp(Color(0.28, 0.25, 0.22), k)
			KillFallCells.step(fall, k)
		return false  # KillCharFx fades the last drawing into the ash.
	if not COLLAPSE.has(row) or card == null:
		return false
	var f: int = collapse_frame(k)
	if f < 0:
		return true
	if card.hframes != COLLAPSE_FRAMES:  # same cell size: the offset and scale hold
		card.texture = (
			KIT_COLLAPSE.get(row, COLLAPSE[row]) if GibCardPieces.own_enabled() else COLLAPSE[row]
		)
		card.hframes = COLLAPSE_FRAMES
	card.frame = f
	return true
