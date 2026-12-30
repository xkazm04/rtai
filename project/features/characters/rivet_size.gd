class_name RivetSize
extends RefCounted
## n43 halves: one size through an action. His sheets are painted at different sizes (helmet
## against helmet, rivet_hips.json): a claw strike to the left a quarter larger than his run, his
## stand up to 17 % larger. An action is drawn at the size of the strip he was on when it began,
## standing or running, and keeps it to its end: he neither swells nor shrinks into a blow, and
## starting or stopping to walk in the middle of one changes nothing.

const FROM: StringName = &"rivet_size_from"


## Before the action's card is sized (RivetHalves.join): remembers the strip an action could start
## from while no action plays.
static func note(rig: CutRig, card: Sprite2D, path: String) -> void:
	if RivetHips.starts(path, 0) > 0.0 and not _acts(card, path):
		rig.set_meta(FROM, RivetArmedBody.stand(path))  # n45


## The factor that brings `item`'s cell of `path` to the size he started the action at; 1 when the
## cell is no action.
static func fit(rig: CutRig, item: Sprite2D, path: String) -> float:
	var from: String = rig.get_meta(FROM, "")
	if from == path or not _acts(item, path):
		return 1.0
	if RivetSameSize.on():
		return _same(item, path)
	var want: float = RivetHips.starts(from, RivetFrames.oct_of(rig)) * _strip(from)
	var painted: float = RivetLevel.size(path, item.frame, RivetHips.size(path, item.frame))
	return (want if want > 0.0 else 1.0) / (painted * _strip(path))


## n45 same-size: he is one size on every strip, so an action is brought to that one. A strip's
## cell was placed at it already (RivetFit.of_card).
static func _same(item: Sprite2D, path: String) -> float:
	if RivetSameSize.sheet(path) != null:
		return 1.0 if not RivetCut.shows(item) else RivetSameSize.fit(path, 1.0)
	var painted: float = RivetLevel.size(path, item.frame, RivetHips.size(path, item.frame))
	return 1.0 / (painted * _strip(path))


## An action sheet's cell; a blade's strip holds its stand too, and only its swing cells are cut.
static func _acts(item: Sprite2D, path: String) -> bool:
	if not RivetHips.has(RivetHips.UPPER, path):
		return false
	if RivetHips.starts(path, 0) <= 0.0:
		return true
	return RivetHips.cut(RivetHips.UPPER, path, item.frame) != null


## RivetFit draws the boss pitch's one-row strips larger, the eight-row grids and claw's blows not.
static func _strip(path: String) -> float:
	for grid: String in ["_run8", "_walk8", "rivet_strike.", RivetBlow.FILE]:
		if path.contains(grid):
			return 1.0
	return RivetFit.of(ViewMode.shared().art)
