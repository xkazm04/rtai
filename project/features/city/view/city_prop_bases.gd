class_name CityPropBases
extends RefCounted
## wk 05 GA-08: the n31 rule in the streamed city. Every solid prop (city_textures.json `class`
## prop with `solid`: the same flag StageCells.first_solid reads, so the base also marks what stops
## rounds under 07's --city-cover) stands on PropBase's dark contact base the size of its
## footprint, drawn into the prop card's own canvas item just before the card (no new item per
## chunk). `--city-bases=on` (default off; off = no base, the before). A passable prop gets none.

const FLAG: String = "--city-bases"
const TABLE: String = "res://data/tables/city_textures.json"

## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""
static var _solid: Dictionary[String, bool] = {}


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## True when texture `name` is a solid prop (cached from the table).
static func solid(name: String) -> bool:
	if _solid.is_empty():
		var parser: JSON = JSON.new()
		if parser.parse(FileAccess.get_file_as_string(TABLE)) == OK:
			var d: Dictionary = parser.data
			for row: Dictionary in d.get("textures", []):
				_solid[str(row.get("name", ""))] = (
					row.get("class") == "prop" and row.get("solid", false) == true
				)
	return _solid.get(name, false)


## The footprint (m) of a prop at ground centre `at` (world px) with drawn extent `ext` (px).
static func footprint(at: Vector2, ext: Vector2) -> Rect2:
	return Rect2((at - ext * 0.5) / SimConst.PX_PER_M, ext / SimConst.PX_PER_M)


## True when prop `name` stands on a base now (bases on, the prop solid).
static func wants(name: String) -> bool:
	return on() and solid(name)


## Draws the base of prop `name` into `item` when it wants one (wants()).
static func draw(item: RID, name: String, at: Vector2, ext: Vector2) -> void:
	if not wants(name):
		return
	RenderingServer.canvas_item_add_set_transform(item, Transform2D.IDENTITY)
	PropBase.draw_rid(item, footprint(at, ext), PropBase.TINT, SimConst.PX_PER_M)
