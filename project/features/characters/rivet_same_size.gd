class_name RivetSameSize
extends RefCounted
## n45 (`--same-size-n45`): Rivet keeps his size. His sheets draw him up to a quarter larger or
## smaller than his run does; with the plasma sword he shrank or swelled by turning round. Each
## sheet of what a fight hands out is drawn by one factor, helmet against the bare run's helmet
## (data/tables/rivet_same_size.json, tools/art/rivet_same_size.py). A standing drawing with
## longer legs than his walk is pressed under the neck (RivetPress). Needs `--stand-n44`, whose
## bare stand is the one measured. Off, or for a sheet without a row, the sizes as before. Render
## only.

const FLAG: String = "--same-size-n45"
const TABLE: String = "res://data/tables/rivet_same_size.json"
const SCHEMA: String = "gtai.rivet-same-size/1"
## Slower than this and losing pace, a dodge's running drawing gives way: he stops (RivetDodge).
const STOPPED_MPS: float = 1.5
const PACE: StringName = &"rivet_same_size_pace"

static var _sheets: Dictionary[String, Sheet] = {}


static func on() -> bool:
	return LaunchArgs.on(FLAG) and RivetStand.on()


## The row of the strip `path` as it is drawn now; null when nothing is to be changed.
static func sheet(path: String) -> Sheet:
	if path.is_empty() or not on():
		return null
	if _sheets.is_empty():
		_load()
	return _sheets.get(RivetArmedBody.drawn(path))


## What a card showing cell `cell` of `path` is drawn by to be his size, `plain` without a row.
static func fit(path: String, plain: float, cell: int = -1) -> float:
	var row: Sheet = sheet(path)
	return row.by.x / row.own_of(cell) if row != null else plain


## What is left of that factor in the height of a walk or run (RivetBob.stretch).
static func tall(path: String) -> float:
	var row: Sheet = sheet(path)
	return row.by.y / row.by.x if row != null else 1.0


## The strip a card was built for.
static func path_of(card: Sprite2D) -> String:
	return str(card.get_meta(RivetFrames.ON, "")) if card != null else ""


## True when he hardly moves and picks up no pace (driving off out of a dodge begins as slow).
static func stops(rig: CutRig) -> bool:
	return pace(rig) and rig.speed_now < STOPPED_MPS * CharacterRigs.PX_PER_M


## Once a tick, through a dodge and after it: true while he is no faster than the tick before.
static func pace(rig: CutRig) -> bool:
	if not on():
		return false
	var was: PackedFloat64Array = [-1.0, 0.0, 0.0]  # when, how fast, whether it was faster
	was = rig.get_meta(PACE, was)
	if was[0] != rig.t_alive:
		was = [rig.t_alive, rig.speed_now, 1.0 if rig.speed_now > was[1] else 0.0]
		rig.set_meta(PACE, was)
	return was[2] == 0.0


static func _load() -> void:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var rows: Dictionary = t.object(t.raw, "sheets")
	for name: String in rows:
		var row: Dictionary = t.object(rows, name)
		var out: Sheet = Sheet.new()
		out.size = t.num(row, "size")
		out.by = t.vec(row, "by") if row.has("by") else Vector2.ONE / out.size
		if row.has("press"):
			out.press = _numbers(t.array(row, "press"))
			out.neck = _numbers(t.array(row, "neck"))
		if row.has("own"):
			out.own = _numbers(t.array(row, "own"))
		_sheets["%s%s.png" % [RivetStrips.DIR, name]] = out


static func _numbers(from: Array) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for k: Variant in from:
		@warning_ignore("return_value_discarded")
		out.append(float(str(k)))
	return out


class Sheet:
	extends RefCounted
	## How much wider than his run's the sheet's helmet is, and what a card is drawn by for it.
	var size: float = 1.0
	var by: Vector2 = Vector2.ONE
	## A cell's height factor under its neck line (texels from the cell's top); empty: as painted.
	var press: PackedFloat32Array = []
	var neck: PackedFloat32Array = []
	## How much wider than the sheet's helmet a cell's is; empty: they are all alike.
	var own: PackedFloat32Array = []

	func own_of(cell: int) -> float:
		return own[cell] if cell >= 0 and cell < own.size() else 1.0
