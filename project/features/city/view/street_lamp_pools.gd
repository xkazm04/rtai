class_name StreetLampPools
extends RefCounted
## n39 gfx (--sky-n39=dusk|rain): the gauntlet street's own lights at dusk, held where its art
## has them. A block whose frontage has shop windows (LIT_FRONTS) fans a `shop_spill` cone out of
## each lot's front over the pavement and into the road, on both sides of the street (d40: the
## n40 fan ships with the n39 dusk; the round-2 `shop_window` disc printed a grey fog disc); a
## `lamp_post` fixture holds a `lamp_pool` under its head, at the kerb. A block of warehouses
## with no lamp stays dark: dusk has lit and unlit places instead of one dimmer street. (Round 1
## laid a synthetic lamp every 14 m; the street's art has three lamp posts in eight blocks.)
## Re-laid when the street rolls on; by day it holds nothing. Render only.

## How far inside the kerb line a lamp's pool sits (m). d40 gfx: 0.3, under the post's head at
## the kerb, half on the pavement (was 2.0: a disc floating in the road 3.5 m from its post).
const INSET_M: float = 0.3
## A shopfront's spill is centred this far outside the road's edge (m): on the kerb.
const KERB_M: float = 0.4
const KIND: StringName = &"lamp_pool"
## n40 gfx: a window's light fans out of the front line (a cone kind); the n39 dusk's since d40.
const SPILL_KIND: StringName = &"shop_spill"
## n40 gfx (--look-n40): a lamp post's pool as a crisp two-band disc.
const DISC_KIND: StringName = &"lamp_disc"
## A north fan's source sits at least this far behind the kerb (m), so a shop on a narrow pavement
## does not throw its light half across the road (it lights its own glass instead). The south
## fronts show their roofs to the camera: their fans start at the front line.
const FAN_BACK_M: float = 2.8
const LAMP_ART: String = "lamp_post"
## The frontages (gauntlet.json dressing.front) with lit windows at street level.
const LIT_FRONTS: Array[String] = ["retail", "arcade", "glass", "office"]

var lights: LightLayer
var held: PackedInt32Array = PackedInt32Array()
## Re-lays the street's retained blocks (follow()); a place's sky falling calls it (StreetSky).
var refresh: Callable = Callable()
var _street: GauntletStreet


func _init(layer: LightLayer) -> void:
	lights = layer


## The gauntlet's hook: the lights of `street`'s retained blocks, re-laid as the street rolls on.
## Null by day (nothing is connected, nothing is held), unless a place's sky can fall in the run.
static func follow(layer: LightLayer, street: GauntletStreet) -> StreetLampPools:
	if layer == null or (SkyN39.id() == SkyN39.DAY and not StreetSky.any()):
		return null
	var pools: StreetLampPools = StreetLampPools.new(layer)
	# An ordinary method reference lets the view release the lamp rig. A
	# closure over pools kept its owner and the last loaded window alive.
	pools._street = street
	pools.refresh = pools._relay
	@warning_ignore("return_value_discarded")
	street.window_changed.connect(pools.refresh)
	pools.refresh.call()
	return pools


func _relay() -> void:
	var all: Array[Array] = []
	var presses: Array[Array] = []
	for block: GauntletSegment in _street.window:
		for row: Array in block_lights(
			block.dressing, block.start_x, block.length_m, block.road_bounds(0.0)
		):
			var at: Vector2 = row[1]
			if at.x < block.cut_x:  # n45 road-ahead
				all.append(row)
		if block.id == &"loading_bay" and LaunchArgs.on(GauntletPrintworks.FLAG):
			GauntletPrintworks.install(lights)
			presses.append(GauntletPrintworks.work_lamp(block, true))
			presses.append(GauntletPrintworks.work_lamp(block, false))
	# Keep the street lights first if a full room competes for the last slot.
	all.append_array(presses)
	lay(all, 0)


## One block's lights as [kind, at (m)] rows: `deck` is its dressing, `road` the inside faces of
## its side walls, the block running `length_m` east from `start_x`.
static func block_lights(
	deck: Dictionary, start_x: float, length_m: float, road: Rect2
) -> Array[Array]:
	var out: Array[Array] = []
	var front: String = deck.get("front", "")
	if LIT_FRONTS.has(front):
		var lot_count: float = deck.get("lots", 1.0)
		var lots: int = maxi(roundi(lot_count), 1)
		var walk: float = deck.get("sidewalk_m", 2.0)
		for i: int in lots:
			var x: float = start_x + (i + 0.5) * length_m / lots
			# n40 gfx, shipped with the n39 dusk (d40): from the shopfront, aimed across the pavement
			var back: float = maxf(walk, FAN_BACK_M)  # the north fronts show their glass: it lights
			out.append([SPILL_KIND, Vector2(x, road.position.y - KERB_M - back), PI * 0.5])
			out.append([SPILL_KIND, Vector2(x, road.end.y + KERB_M + walk), -PI * 0.5])
	var fixtures: Array = deck.get("fixtures", [])
	for row: Dictionary in fixtures:
		if row.get("art", "") != LAMP_ART:
			continue
		var at: Array = row["at"]
		var x: float = at[0]
		var y: float = at[1]
		var north: bool = y < road.get_center().y
		var lamp: StringName = DISC_KIND if LookN40.on() else KIND
		out.append(
			[
				lamp,
				Vector2(start_x + x, road.position.y + INSET_M if north else road.end.y - INSET_M)
			]
		)
	return out


## Re-lays `rows` ([kind, at m] or [kind, at m, heading rad]) at sim tick `tick`; nothing on a
## grade without lamps.
func lay(rows: Array[Array], tick: int) -> void:
	for h: int in held:
		lights.remove(h)
	held.clear()
	if not lit(lights.grade):
		return
	for row: Array in rows:
		var kind: StringName = row[0]
		var at: Vector2 = row[1]
		var heading: float = row[2] if row.size() > 2 else 0.0
		var h: int = lights.add(kind, at * FxPool.PX_PER_M, heading, tick)
		if h >= 0:
			@warning_ignore("return_value_discarded")
			held.append(h)


## True on a grade whose lamps are on (lights.json prop_lights.grades).
static func lit(grade: StringName) -> bool:
	var row: Dictionary = CityGen.read_json(CityPropLights.TABLE).get("prop_lights", {})
	var grades: Array = row.get("grades", [])
	return grades.has(String(grade))
