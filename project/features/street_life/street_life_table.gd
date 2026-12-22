class_name StreetLifeTable
extends RefCounted
## data/tables/street_life.json, typed (n43 street): where each facade sheet's windows and doors
## are, the small scenes people play, which scenes a front may hold, and the alarm's timing.

const TABLE: String = "res://data/tables/street_life.json"
const SCHEMA: String = "gtai.street_life/1"
const FACES: PackedStringArray = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]

static var _shared: StreetLifeTable = null

var sheets: Dictionary[StringName, Sheet] = {}
var scenes: Dictionary[StringName, Scene] = {}
var fronts: Dictionary[StringName, Front] = {}
var timing: Dictionary[StringName, float] = {}


class Opening:
	extends RefCounted
	var kind: StringName
	## Sheet px.
	var rect: Rect2


class Sheet:
	extends RefCounted
	var id: StringName
	var path: String
	var cells: int = 1
	var ground_y: float = 0.0
	var openings: Array[Opening] = []


class Beat:
	extends RefCounted
	var pose: StringName
	## Octant, 0 = east, clockwise (2 = to the camera).
	var face: int
	var ticks: int
	var moves: bool = false
	## Offset from the role's `at` when the beat ends (x m, y share of the strip).
	var to: Vector2 = Vector2.ZERO
	var item: StringName
	var mark: StringName


class Role:
	extends RefCounted
	var who: PackedStringArray = PackedStringArray()
	var at: Vector2
	var beats: Array[Beat] = []
	var total: int = 0

	## The beat playing at loop tick `t`, how far in it is (0..1) and the offset it started from.
	func sample(t: int, out: Sample) -> void:
		var left: int = posmod(t, maxi(total, 1))
		var held: Vector2 = Vector2.ZERO
		for b: Beat in beats:
			if left < b.ticks:
				out.beat = b
				out.k = float(left) / float(b.ticks)
				out.offset = held.lerp(b.to, out.k) if b.moves else held
				return
			left -= b.ticks
			held = b.to if b.moves else held


class Sample:
	extends RefCounted
	var beat: Beat
	var k: float = 0.0
	var offset: Vector2


class Scene:
	extends RefCounted
	var id: StringName
	var half_m: float
	var prop: StringName
	var shelter: bool = false
	var roles: Array[Role] = []

	## It makes no sense with the front out of sight.
	func needs_wall() -> bool:
		return shelter or prop != &"" or id == &"window_shop"


class Front:
	extends RefCounted
	var sheet: StringName
	var scenes: Array[StringName] = []


static func shared() -> StreetLifeTable:
	if _shared == null:
		_shared = StreetLifeTable.new()
		_shared._load(DataTable.open(TABLE, SCHEMA))
	return _shared


## Seconds of `key` in ticks.
func ticks(key: StringName) -> int:
	return roundi(num(key) * SimClock.TICK_RATE)


func num(key: StringName) -> float:
	var v: float = timing.get(key, 0.0)
	return v


func _load(t: DataTable) -> void:
	for row: Dictionary in t.array(t.raw, "sheets"):
		_sheet(t, row)
	for row: Dictionary in t.array(t.raw, "scenes"):
		_scene(t, row)
	for row: Dictionary in t.array(t.raw, "fronts"):
		var f: Front = Front.new()
		f.sheet = StringName(t.text(row, "sheet"))
		for id: String in t.array(row, "scenes"):
			f.scenes.append(StringName(id))
		fronts[StringName(t.text(row, "id"))] = f
	var times: Dictionary = t.object(t.raw, "timing")
	for key: String in times:
		timing[StringName(key)] = t.num(times, key)
	if not t.ok():
		Log.error("street_life", "; ".join(t.errors()))


func _sheet(t: DataTable, row: Dictionary) -> void:
	var s: Sheet = Sheet.new()
	s.id = StringName(t.text(row, "id"))
	s.path = t.text(row, "art")
	s.cells = t.integer(row, "cells")
	s.ground_y = t.num(row, "ground_y")
	for o: Dictionary in t.array(row, "openings"):
		var a: Array = t.array(o, "rect")
		var from: Vector2 = t.vec({"p": a.slice(0, 2)}, "p")
		var to: Vector2 = t.vec({"p": a.slice(2, 4)}, "p")
		var opening: Opening = Opening.new()
		opening.kind = StringName(t.text(o, "kind"))
		opening.rect = Rect2(from, to - from)
		s.openings.append(opening)
	sheets[s.id] = s


func _scene(t: DataTable, row: Dictionary) -> void:
	var s: Scene = Scene.new()
	s.id = StringName(t.text(row, "id"))
	s.half_m = t.num(row, "half_m")
	s.shelter = row.get("shelter", false) == true
	if row.has("prop"):
		s.prop = StringName(t.text(row, "prop"))
	for r: Dictionary in t.array(row, "roles"):
		var role: Role = Role.new()
		role.who = PackedStringArray(t.array(r, "who"))
		role.at = t.vec(r, "at")
		for b: Dictionary in t.array(r, "beats"):
			var beat: Beat = _beat(t, b)
			role.total += beat.ticks
			role.beats.append(beat)
		s.roles.append(role)
	scenes[s.id] = s


static func _beat(t: DataTable, b: Dictionary) -> Beat:
	var beat: Beat = Beat.new()
	beat.pose = StringName(t.text(b, "pose"))
	beat.face = maxi(0, FACES.find(t.text(b, "face")))
	beat.ticks = maxi(1, roundi(t.num(b, "s") * SimClock.TICK_RATE))
	beat.moves = b.has("to")
	if beat.moves:
		beat.to = t.vec(b, "to")
	beat.item = StringName(t.text(b, "item")) if b.has("item") else &""
	beat.mark = StringName(t.text(b, "mark")) if b.has("mark") else &""
	return beat
