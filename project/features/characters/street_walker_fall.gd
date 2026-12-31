class_name StreetWalkerFall
extends RefCounted
## Lane n8 street: a dying walker's whole figure through StreetWalkerCards.DEATH_HOLD. FOLLOW (it6):
## the figure leans and shortens along the hidden parts' own head vector (feet -> head on screen),
## eased in, so at the swap the drawing lies where the parts' body lies. FOLLOW false = the it5
## topple: a fixed screen-x tip of DEATH_TIP, which jumped where the corpse lies north-south.
## DRAWN (it7): a row with a drawn fall grid (FALLS) keeps its figure through the whole death: it
## buckles, falls and lies along the blow (the facing whose fall points that way, mirrored as the
## head cards are), and the lying frame is the corpse. No swap to the parts, so no jump.

const FOLLOW: bool = true
## The it5 tip (rad at the swap) and the follow's limits (the figure's length, of standing).
const DEATH_TIP: float = 0.6
const MIN_LEN: float = 0.3
const MAX_LEN: float = 1.15
const LEN0: StringName = &"street_fall_len0"
## DRAWN false = the hold and the follow for every row (it6).
const DRAWN: bool = true
## view art -> card row -> fall grid (5 facings across, 3 frames down: buckle, mid-fall, lying;
## tools/art/street_fall.py, the feet at the cell centre, the still strip's px per metre).
const FALLS: Dictionary[String, Dictionary] = {
	"p70":
	{
		"ped/head_hair": "ped_suit_fall.png",
		"ped/head_hood": "ped_hood_fall.png",
		"ped/head_worker": "ped_worker_fall.png",
		"ped/head_cap": "ped_cap_fall.png",
		"ped/head_bald": "ped_elder_fall.png",
		"ped/head_hat": "ped_hat_fall.png",
		"ped/head_jogger": "ped_jogger_fall.png",
		"ped/head_punk": "ped_punk_fall.png",
		"ped/head_shopper": "ped_shopper_fall.png",
		"cop/head_cap": "cop_patrol_fall.png",
		"cop/head_helmet": "cop_riot_fall.png",
		"cop/head_swat": "swat_fall.png",
		"thug": "thug_fall.png",
	},
	"p55":
	{
		"cop/head_cap": "cop_patrol_fall.png",
		"cop/head_helmet": "cop_riot_fall.png",
		"cop/head_swat": "swat_fall.png",
		"thug": "thug_fall.png",
	},
}
## LONG (it12): the round-0630 redraws (POST FIX BY EXAMPLE), the lying frames drawn long raw
## (~1.4-1.7x of standing, not a post stretch), every back corpse the 3/4-away one
## (--back-from-away: the drawn back corpse read as a person standing). it13: at 55 the riot cop,
## SWAT and the thug lie as their round-0650/0710 redraws (A), at 70 the thug as its 0740 v3 (B,
## standing-build legs drawn long raw; the 0630 v2 drew the stretch as long legs).
## LONG false = FALLS (it7-it9).
const LONG: bool = true
const LONG_FALLS: Dictionary[String, Dictionary] = {
	"p70":
	{
		"ped/head_hair": "ped_suit_long_fall.png",
		"ped/head_hood": "ped_hood_long_fall.png",
		"ped/head_worker": "ped_worker_long_fall.png",
		"ped/head_cap": "ped_cap_long_fall.png",
		"ped/head_bald": "ped_elder_long_fall.png",
		"ped/head_hat": "ped_hat_long_fall.png",
		"ped/head_jogger": "ped_jogger_long_fall.png",
		"ped/head_punk": "ped_punk_long_fall.png",
		"ped/head_shopper": "ped_shopper_long_fall.png",
		"cop/head_cap": "cop_patrol_long_fall.png",
		"cop/head_helmet": "cop_riot_long_fall.png",
		"cop/head_swat": "swat_long_fall.png",
		"thug": "thug_long_fall.png",
	},
	"p55":
	{
		"cop/head_cap": "cop_patrol_long_fall.png",
		"cop/head_helmet": "cop_riot_long_fall.png",
		"cop/head_swat": "swat_long_fall.png",
		"thug": "thug_long_fall.png",
	},
}
const FALL_FRAMES: int = 3
## Each fall frame's start, of the death family's progress (the lying frame from FALL_AT[2] on).
const FALL_AT: PackedFloat32Array = [0.0, 0.18, 0.4]
## A row with no fall grid in the view's art (p55's pedestrians: boss fights under combo) draws this
## art's, at that art's height, as d8 drew the 55 drawings at 70; "" = the hold and the parts there.
const FALLBACK: String = "p70"
## The px a standing figure of HEIGHT_M is drawn in the grid (the still strip's cell height).
const STILL_PX: float = 192.0
const OCT: StringName = &"street_fall_oct"


## The fall grid the person draws now, as "<art>/<file>" ("" = none: alive, the row has none in
## the art or its FALLBACK, or DRAWN off).
static func grid_of(rig: CutRig, art: String, row: String) -> String:
	if not down(rig):
		return ""
	return path_of(art, row)


## The fall grid a row draws in an art once down, as "<art>/<file>" ("" = none or DRAWN off);
## StreetStrips prefetches it while the person still stands.
static func path_of(art: String, row: String) -> String:
	if not DRAWN:
		return ""
	var own: Dictionary = table().get(art, {})
	var from: String = art if own.has(row) else FALLBACK
	var rows: Dictionary = table().get(from, {})
	if not rows.has(row):
		return ""
	return StreetFallBetween.swap(from + "/" + str(rows[row]))


## The fall grids drawn now: LONG_FALLS, or FALLS with LONG off.
static func table() -> Dictionary[String, Dictionary]:
	return LONG_FALLS if LONG else FALLS


## Dying or dead, or knocked down and not up yet (n17: StreetKnockdown).
static func down(rig: CutRig) -> bool:
	return rig.dead or (rig.react != null and rig.react.dying) or StreetKnockdown.down(rig)


## The fall frame for a death progress (the last frame once the family is over), of `rows`.
static func fall_frame(progress: float, rows: int = FALL_FRAMES) -> int:
	var at: PackedFloat32Array = FALL_AT
	if rows == StreetFallBetween.FRAMES:
		at = StreetFallBetween.AT
	var f: int = 0
	for i: int in at.size():
		if progress >= at[i]:
			f = i
	return LooseLie.row(f, rows)  # n45 no-boards


## Faces, frames and sizes a fall grid card (k: the person's crowd scale; the height is the grid's
## own art's; the corpse decay's sink read back from the rig, as CorpseFade shrinks the parts).
static func draw(rig: CutRig, card: Sprite2D, k: float) -> void:
	var from: String = card.texture.resource_path.get_base_dir().get_file()
	var h: float = StreetWalkerCards.HEIGHT_BY_ART.get(from, StreetWalkerCards.HEIGHT_M)
	var s: float = h * CharacterRigs.PX_PER_M * k / STILL_PX
	var r: HumanReact = rig.react
	if r != null and not r.dying and StreetPedShock.active(r, StreetWalkerCards.row_of(rig)):
		StreetPedShock.place_drop(rig, card, s)
		return
	if not card.has_meta(OCT):
		var blow: Vector2 = r.dir.rotated(rig.facing) if r != null else Vector2.DOWN
		card.set_meta(OCT, RigHeadCard.frame_of(blow.angle()))
	var f: Vector2i = card.get_meta(OCT)
	var p: float = r.progress() if r != null and r.dying else 1.0
	var living: bool = StreetKnockdown.down(rig)
	p = StreetKnockdown.fall_progress(r.progress()) if living else p
	card.frame_coords = Vector2i(f.x, fall_frame(p, card.vframes))
	card.flip_h = f.y == 1
	var ks: float = s * sink_of(rig)
	card.global_rotation = 0.0
	card.global_scale = Vector2(ks, ks) * StreetFallFit.k(card)  # n17: buckle/mid-fall at the walk
	card.global_position = rig.global_position
	if living:  # n17: a knockdown lies as its own grid's frame, never the plan-view dead
		StreetDeadPlan.drop(card)
		return
	StreetDeadPlan.draw(rig, card, CastCardPose.rest_row(rig), ks, p)


## The corpse decay's sink (CorpseFade shrinks the rig): 1 while it lies, down to 1 - sink.
static func sink_of(rig: CutRig) -> float:
	if rig.plan == null:  # a bare test rig, never decayed
		return 1.0
	return minf(absf(rig.scale.x) / maxf(CutRig.SC * rig.plan.size_k, 0.0001), 1.0)


## `ks` with the decay's sink taken out: the pelvis lies where it lay, the body sinks on the spot.
static func rest_scale(ks: float, sink: float) -> float:
	return ks / maxf(sink, 0.0001)


## (rotation rad, the figure's length factor) for the rig now; (0, 1) when not dying in the hold.
static func pose(rig: CutRig, card: Sprite2D) -> Vector2:
	var r: HumanReact = rig.react
	var hold: float = StreetWalkerCards.DEATH_HOLD
	if r == null or not r.dying or hold <= 0.0:
		if card.has_meta(LEN0):
			card.remove_meta(LEN0)
		return Vector2(0.0, 1.0)
	var k: float = clampf(r.progress() / hold, 0.0, 1.0)
	var e: float = k * k
	var v: Vector2 = rig.head.global_position - rig.global_position
	if not FOLLOW:
		return Vector2(_side(rig, v.x) * DEATH_TIP * e, 1.0)
	if not card.has_meta(LEN0):
		card.set_meta(LEN0, maxf(v.length(), 1.0))
	var len0: float = card.get_meta(LEN0)
	var lean: float = atan2(v.x, -v.y) if v.length() > 1.0 else 0.0
	var length: float = clampf(v.length() / len0, MIN_LEN, MAX_LEN)
	return Vector2(lean * e, lerpf(1.0, length, e))


## The it5 side: toward where the hidden head is falling on screen, else away from the blow.
static func _side(rig: CutRig, fall: float) -> float:
	if absf(fall) > 1.0:
		return signf(fall)
	var blow: Vector2 = rig.react.dir.rotated(rig.facing)
	return signf(blow.x) if blow.x != 0.0 else 1.0
