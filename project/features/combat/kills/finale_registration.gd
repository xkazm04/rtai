class_name FinaleRegistration
extends RefCounted
## Registration of the existing fall art, measured once by tools/art/finale_registration.py.
## The alpha centre and lightly trimmed bounds are in cell pixels, before flip or fitting.
## Avoid reading back textures on a crowded frame.

const PATH: String = "res://data/tables/finale_registration.json"
const SCHEMA: String = "gtai.finale_registration/1"


class Sheet:
	extends RefCounted
	var file: String
	var ink: Array[Vector2] = []
	var boxes: Array[Rect2] = []
	var starts: Dictionary[String,PackedFloat32Array] = {}

	func lead(card: Sprite2D, fallback: Vector2) -> Vector2:
		var file_id: String = card.texture.resource_path.get_file()
		if file_id == file and card.frame < ink.size():
			var source: Vector2 = ink[card.frame]
			var box: Rect2 = card.get_rect()
			if card.flip_h:
				source.x = box.size.x - source.x
			return card.transform * (box.position + source)
		if not starts.has(file_id):
			return fallback
		var grid: PackedFloat32Array = starts[file_id]
		if grid.size() != card.hframes * card.vframes * 2:
			return fallback
		var at: int = 2 * card.frame
		var point: Vector2 = Vector2(grid[at], grid[at + 1])
		var rect: Rect2 = card.get_rect()
		if card.region_enabled:
			# A tighter cell can remove empty margin from one side of the atlas.
			# First locate the crop in the original cell, then mirror what remains.
			var size: Vector2 = card.texture.get_size() / Vector2(card.hframes, card.vframes)
			var delta: Vector2 = Vector2(card.frame_coords) * (rect.size - size)
			var crop: Rect2 = Rect2(card.region_rect.position + delta, rect.size)
			if not Rect2(Vector2.ZERO, size).encloses(crop) or not crop.has_point(point):
				return fallback
			point -= crop.position
		if card.flip_h:
			point.x = rect.size.x - point.x
		return card.transform * (rect.position + point)


static var _sheets: Dictionary[StringName,Sheet] = {}

var _sheet: Sheet
var _rect: Rect2
var _standing: Vector2
var _end: Vector2
var _scale: Vector2
var _last: int


static func warm() -> void:
	if not _sheets.is_empty():
		return
	var t: DataTable = DataTable.open(PATH, SCHEMA)
	var rows: Dictionary = t.object(t.raw, "sheets")
	for key: String in rows:
		var row: Dictionary = t.object(rows, key)
		var data: Sheet = Sheet.new()
		data.file = t.text(row, "sheet")
		var poses: Dictionary = t.object(row, "starts")
		for pose: String in poses:
			data.starts[pose] = PackedFloat32Array(t.array(poses, pose))
		for item: Variant in t.array(row, "cells"):
			var cell: Array[float] = []
			var values: Array = item if item is Array else []
			cell.assign(values)
			if cell.size() != 6:
				continue
			data.ink.append(Vector2(cell[0], cell[1]))
			var lo: Vector2 = Vector2(cell[2], cell[3])
			var hi: Vector2 = Vector2(cell[4], cell[5])
			data.boxes.append(Rect2(lo, hi - lo))
		_sheets[StringName(t.text(row, "id"))] = data
	if not t.ok():
		_sheets.clear()
		Log.error("finale_registration", str(t.errors()))


static func signature(texture: Texture2D, rows: int) -> Sheet:
	var path: String = texture.resource_path
	var key: StringName = StringName(
		"%s_%s" % [path.get_base_dir().get_file(), path.get_file().get_basename()]
	)
	var s: Sheet = _sheets.get(key, null)
	if s != null and s.file == path.get_file() and s.ink.size() == rows * RigHeadCard.FRAMES:
		return s
	return null


static func bind(cue: FinaleCue, fall: Sprite2D, start: Sprite2D) -> FinaleRegistration:
	if cue.fixed:
		return null
	var key: StringName = StringName("%s_%s" % [cue.actor, ViewMode.shared().art])
	var sheet: Sheet = _sheets.get(key, _sheets.get(cue.actor, null))
	if sheet == null:
		return null
	var live: Sheet = sheet
	if sheet.file != fall.texture.resource_path.get_file():
		sheet = signature(fall.texture, fall.vframes)
		if sheet == null:
			return null
	if sheet.ink.size() != fall.vframes * fall.hframes:
		return null
	var reg: FinaleRegistration = FinaleRegistration.new()
	reg._sheet = sheet
	reg._rect = fall.get_rect()
	reg._scale = fall.scale
	reg._last = sheet.ink.size() - RigHeadCard.FRAMES
	var height: float = StreetWalkerFall.STILL_PX * fall.scale.y
	var inferred: Vector2 = Vector2.UP.rotated(start.rotation) * height * 0.53
	reg._standing = live.lead(start, inferred)
	return reg


func _local(at: Vector2, flip: bool) -> Vector2:
	if flip:
		at.x = _rect.size.x - at.x
	return _rect.position + at


# A few signatures use very wide cells. Keep the centre on the chosen piece
# of pavement, with the same correction in the clearance check and the drawing.
func _seat(face: Vector2i) -> Vector2:
	var ink: Vector2 = _local(_sheet.ink[_last + face.x], face.y == 1) * _scale
	return ink.limit_length(22.0) - ink if _sheet.starts.is_empty() else Vector2.ZERO


func rest(face: Vector2i) -> Rect2:
	var index: int = _last + face.x
	var box: Rect2 = _sheet.boxes[index]
	var flip: bool = face.y == 1
	var a: Vector2 = _local(box.position, flip) * _scale
	var b: Vector2 = _local(box.end, flip) * _scale
	return Rect2(a + _seat(face), b - a).abs()


func orient(face: Vector2i) -> void:
	_end = _local(_sheet.ink[_last + face.x], face.y == 1) * _scale + _seat(face)


func register_lead(card: Sprite2D) -> void:
	card.position = Vector2.ZERO
	card.position = (_standing - _sheet.lead(card, _standing)).limit_length(24.0)


func register_pose(card: Sprite2D, fold: float) -> void:
	var ink: Vector2 = _local(_sheet.ink[card.frame], card.flip_h) * card.scale
	var u: float = smoothstep(-0.15, 1.0, fold)
	var focus: Vector2 = _standing.lerp(_end, u)
	card.position = (focus - ink).limit_length(72.0 if _sheet.starts.is_empty() else 36.0)
