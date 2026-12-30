class_name HudPaper
extends RefCounted
## n8-hud: the HUD's torn memo paper (HudArt's 9-slice memo frame, the dialogue box's paper) for a
## widget drawn outside HudView (the ghost-form card). One HudArt shared by every caller.

static var _art: HudArt = null


static func draw(ci: CanvasItem, r: Rect2) -> void:
	var a: HudArt = art()
	HudView.nine(ci, a.texture(a.memo_art), r, a.memo_margin_px, a.memo_scale)


## The shared HudArt (n45 roam-health: the city's vitals card draws its numerals from it).
static func art() -> HudArt:
	if _art == null:
		_art = HudArt.new()
	return _art
