extends "res://dev/fight_n33/gauntlet_take.gd"
## n34 recoil R2 (dev only): the gauntlet take (env GTAI_TAKE_GUN grants the gun) counting, per
## drawn frame with the gun out, how Rivet is drawn while he moves: on a stepping walk/run grid,
## or on a one-row strip cell (a standing pose: the fire cell, a facing card) that glides.
## Headless: GTAI_TAKE_GUN=pistol godot --headless --fixed-fps 60 --quit-after 3000
##   res://dev/recoil_n34/armed_census.tscn -- --seed=1 --bot=average --pick-view [--armed-walk=off]

var _n: Dictionary[String, int] = {}
var _glide_px: float = 0.0
var _kind: String = ""
var _was_at: Vector2 = Vector2.INF


func _process(_delta: float) -> void:
	super(0.0)
	if _entry.session == null or _entry.cast == null:
		return
	var rig: CutRig = _entry.cast.rigs.rig_for(_entry.session.stage.arena.rivet.id)
	if rig == null or rig.head_card == null or RivetFrames.weapon_of(rig) == &"":
		_was_at = Vector2.INF
		return
	_draw_census(rig)
	var at: Vector2 = rig.global_position
	var step: float = 0.0 if _was_at == Vector2.INF else at.distance_to(_was_at)
	_was_at = at
	if not RivetWalk.moving(rig):
		_kind = ""
		_bump("still")
		return
	var card: Sprite2D = rig.head_card
	var kind: String = "grid"
	if not RivetWalk.is_grid(card):
		kind = (
			"fire" if card.frame in [RivetFrames.Eq.FIRE_SIDE, RivetFrames.Eq.FIRE_CAM] else "strip"
		)
		_glide_px += step
	if _kind != "" and _kind != kind:
		_bump("swaps")  # a drawing swap while he moves: grid <-> fire cell <-> facing card
	_kind = kind
	_bump(kind)
	_bump("moving")


## The drawn recoil in play: frames whose muzzle push is >= 3 / >= 6 px, by the cell drawn.
func _draw_census(rig: CutRig) -> void:
	var push: float = RecoilReading.muzzle_px(rig).length()
	if push <= 0.0:
		return
	var card: Sprite2D = rig.head_card
	if OS.has_environment("GTAI_CENSUS_TRACE") and card.has_meta(RivetRecoilDraw.NOW):
		var w: RivetRecoilDraw.Warp = card.get_meta(RivetRecoilDraw.NOW)
		Log.info(
			"census",
			(
				"warp %s f%d %dx%d flip %s cell %s tex %s now %s mat %s off %s"
				% [
					card.texture.resource_path.get_file(),
					card.frame,
					card.hframes,
					card.vframes,
					card.flip_h,
					w.cell_px,
					w.tex_px,
					card.texture.get_size(),
					card.material == card.get_meta(RivetRecoilDraw.MAT),
					card.offset
				]
			)
		)
	var cell: String = (
		"c%d_%s" % [card.frame, "diag" if card.hframes < RivetFrames.EQ_CELLS else "eq"]
	)
	_bump("draw_" + cell)
	if push >= 3.0:
		_bump("draw3_" + cell)
	if push >= 6.0:
		_bump("draw6_" + cell)


func _bump(key: String) -> void:
	_n[key] = _n.get(key, 0) + 1


func _exit_tree() -> void:
	Log.info("census", "armed %s glide_px %.0f" % [JSON.stringify(_n, "", true), _glide_px])
