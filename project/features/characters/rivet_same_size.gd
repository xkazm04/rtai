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
## Slower than this a dodge's running drawing gives way: he has stopped (RivetDodge).
const STOPPED_MPS: float = 1.5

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


## What a card showing `path` is drawn by to be his size, `plain` without a row.
static func fit(path: String, plain: float) -> float:
	var row: Sheet = sheet(path)
	return row.by.x if row != null else plain


## What is left of that factor in the height of a walk or run (RivetBob.stretch).
static func tall(path: String) -> float:
	var row: Sheet = sheet(path)
	return row.by.y / row.by.x if row != null else 1.0


## The strip a card was built for.
static func path_of(card: Sprite2D) -> String:
	return str(card.get_meta(RivetFrames.ON, "")) if card != null else ""


## True when he hardly moves: a run is not drawn for him any more.
static func stopped(rig: CutRig) -> bool:
	return on() and rig.speed_now < STOPPED_MPS * CharacterRigs.PX_PER_M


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
