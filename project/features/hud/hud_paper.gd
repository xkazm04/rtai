class_name HudPaper
extends RefCounted
## n8-hud: the HUD's torn memo paper (HudArt's 9-slice memo frame, the dialogue box's paper) for a
## widget drawn outside HudView (the ghost-form card). One HudArt shared by every caller.

static var _art: HudArt = null


## `torn`: the size of its torn edge against the usual (n45: the boss bar's thin strip).
static func draw(ci: CanvasItem, r: Rect2, torn: float = 1.0) -> void:
	var a: HudArt = art()
	HudView.nine(ci, a.texture(a.memo_art), r, a.memo_margin_px, a.memo_scale * torn)


## The shared HudArt (n45 roam-health: the city's vitals card draws its numerals from it).
static func art() -> HudArt:
	if _art == null:
		_art = HudArt.new()
	return _art
