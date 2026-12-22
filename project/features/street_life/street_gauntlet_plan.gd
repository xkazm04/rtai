class_name StreetGauntletPlan
extends RefCounted
## The places of one gauntlet block (n43 street), from what GauntletFrontage draws: a lot's front
## over the north pavement, and the pavement before the roofs to the south. The parapets (1 m,
## `GauntletSegment` side walls) stand between every one of them and the fight.

const PX: float = SimConst.PX_PER_M
const PARAPET_M: float = 1.0
## Under the viaduct the pavement is roofed by the road deck GauntletLandmarks draws.
const DECK_HALF_M: float = 7.0
const PHONE_ART: String = "payphone"


static func places(table: StreetLifeTable, block: GauntletSegment) -> Array[StreetPlace]:
	var out: Array[StreetPlace] = []
	var deck: Dictionary = block.dressing
	var front: StreetLifeTable.Front = table.fronts.get(StringName(str(deck["front"])))
	if front == null:
		return out
	var lots: int = deck["lots"]
	var walk: float = deck["sidewalk_m"]
	var road: Rect2 = block.road_bounds(0.0)
	var span: float = block.length_m / lots
	for i: int in lots:
		var x: float = block.start_x + i * span
		var key: int = roundi(x * 10.0) + 7
		var top: float = road.position.y - walk
		var north: Rect2 = Rect2(x + 0.3, top + 0.12, span - 0.6, walk - PARAPET_M - 0.2)
		var place: StreetPlace = _place(table, key, north)
		_wall(place, table.sheets[front.sheet], Rect2(x + 0.12, top, span - 0.24, 0.0))
		_furniture(place, table, block, true)
		_people(place, table, front, 2 if walk > 2.2 else 1)
		StreetExtras.doorman(place, 0.45)
		StreetExtras.breathe(place, 0.5)
		StreetExtras.roost(place, 0.4)
		StreetExtras.pass_by(place, 0.5 if walk > 2.2 else 0.0)
		out.append(place)
		var low: Rect2 = Rect2(x + 0.3, road.end.y + PARAPET_M + 0.2, span - 0.6, 0.0)
		low.size.y = maxf(road.end.y + walk - 0.1 - low.position.y, 0.0)
		if low.size.y > 0.3:
			var south: StreetPlace = _place(table, key + 3, low)
			south.south = true
			south.exits.face_away()
			_furniture(south, table, block, false)
			_people(south, table, front, 1)
			StreetExtras.pass_by(south, 0.35)
			StreetExtras.roost(south, 0.35)
			out.append(south)
	return out


static func _place(table: StreetLifeTable, key: int, strip_m: Rect2) -> StreetPlace:
	var strip: Rect2 = Rect2(strip_m.position * PX, strip_m.size.max(Vector2.ZERO) * PX)
	return StreetPlace.new(table, key, strip.get_center(), strip)


## The lot's sheet stands on the pavement's edge, one sheet to a lot (GauntletFrontage.draw).
static func _wall(place: StreetPlace, sheet: StreetLifeTable.Sheet, base_m: Rect2) -> void:
	var art: Texture2D = load(sheet.path) as Texture2D
	if art == null:
		return
	var k: float = base_m.size.x * PX / art.get_width()
	var origin: Vector2 = base_m.position * PX - Vector2(0.0, art.get_height() * k)
	for o: StreetLifeTable.Opening in sheet.openings:
		place.open_wall(o.kind, Rect2(origin + o.rect.position * k, o.rect.size * k))


## Keeps clear of the block's own pavement furniture; somebody is on the payphone.
static func _furniture(
	place: StreetPlace, table: StreetLifeTable, block: GauntletSegment, north: bool
) -> void:
	if block.dressing["landmark"] == "viaduct":
		place.block(block.road_bounds(0.0).get_center().x * PX, DECK_HALF_M * PX)
	for row: Dictionary in block.dressing["fixtures"]:
		var at: Array = row["at"]
		var fx: float = at[0]
		var fy: float = at[1]
		if (fy < 0.0) != north:
			continue
		var x: float = (block.start_x + fx) * PX
		if x < place.strip.position.x or x > place.strip.end.x:
			continue
		if row["art"] == PHONE_ART and table.scenes.has(&"phone"):
			@warning_ignore("return_value_discarded")
			place.stage(table.scenes[&"phone"], 9, x)
		else:
			place.block(x, 1.1 * PX)


static func _people(
	place: StreetPlace, table: StreetLifeTable, front: StreetLifeTable.Front, count: int
) -> void:
	var first: int = int(StreetEnv.unit(place.key, 30) * front.scenes.size())
	var placed: int = 0
	for n: int in front.scenes.size():
		if placed >= count:
			return
		var s: StreetLifeTable.Scene = table.scenes[front.scenes[(first + n) % front.scenes.size()]]
		if place.south and s.needs_wall():
			continue
		if s.prop != &"" and place.strip.size.y < 1.2 * PX:
			continue
		placed += 1 if place.stage(s, n) else 0
