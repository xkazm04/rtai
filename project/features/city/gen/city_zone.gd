class_name CityZone
extends RefCounted
## One zone row of the district table (city_district.json `zones`, gtai.city-district/2): the
## layout rules the generator paints a chunk of this zone with. The defaults ARE the n14 city
## (generator v14), so a row that names nothing paints today's look.

const FLOATS: Array[String] = [
	"plaza_share",
	"big_share",
	"landmark_share",
	"long_share",
	"empty_share",
	"plaza_prop_share",
	"yard_prop_share",
	"apron_prop_share",
	"basin_boat_share",
	"ped_corner",
	"ped_kerb",
	"ped_plaza",
	"density_min",
	"density_span",
	"alley_share",
	"court_share",
]

const UNRESOLVED: Vector2i = Vector2i(-2, -2)

const LISTS: Array[String] = [
	"landmark_roofs",
	"generic_roofs",
	"big_roofs",
	"long_roofs",
	"plaza_props",
	"water_ground",
	"quay_ground",
	"yard_props",
	"apron_props",
	"kerb_props",
	"wall_props",
	"upright_roofs",
	"plaza_singles",
	"car_art",
	"alley_props",
	"court_props",
	"court_cover",
]

var id: StringName = &"mixed"
## w07 VC-14: the faction whose turf this zone is (an id 01 names; &"" = nobody's).
var faction: StringName = &""
## Block-level shares (a seeded draw per block or tile, under the share = yes).
var plaza_share: float = 0.12
var big_share: float = 0.35
var landmark_share: float = 0.3
var long_share: float = 0.3
var empty_share: float = 0.45
## Roof sets (city_textures ids). landmark_roofs: the named district roofs; generic_roofs: the
## square plain roofs; big_roofs: the 2 x 2 plates; long_roofs: the two-tile roofs.
var landmark_roofs: Array[int] = [14, 15, 16, 17, 18, 19, 20, 21]
var generic_roofs: Array[int] = [65, 66, 67, 68, 69, 70, 71]
var big_roofs: Array[int] = [78, 79, 80]
var long_roofs: Array[int] = [22, 23, 81]
## Plaza dressing: one prop per slot under plaza_prop_share, picked from plaza_props.
var plaza_props: Array[int] = [28, 33, 26, 28, 32, 29, 33]
var plaza_prop_share: float = 0.6
## w07 VC-13 openings (CityOpenings; 0 / empty = none, the v35 city): alley_share of the blocks
## get an 8 m service alley through tile row 6; court_share of the blocks without the 2 x 2 big
## building get an open 3 x 3 court with one 8 m mouth south; dressed from alley_props /
## court_props (city_textures ids, solid props stamp their cells).
var alley_share: float = 0.0
var court_share: float = 0.0
var alley_props: Array[int] = []
var court_props: Array[int] = []
## A court's fixed cover (OpeningPainter.court_cover; empty = court_props in the corners): five
## ints a piece, [x0, y0, x1, y1, prop] in metres from the court's north-west corner (24 x 24,
## the mouth below 8-16); the rect blocks its cells, the prop is tiled along it.
var court_cover: Array[int] = []
## Spawn densities (0-255 per tile) before the 4 x 4-chunk district factor
## density_min + density_span * noise.
var ped_corner: float = 90.0
var ped_kerb: float = 140.0
var ped_plaza: float = 255.0
var car_lane: int = 200
var density_min: float = 0.45
var density_span: float = 0.55
## Keep every n-th north-south street line (1 = all). 2 merges each pair of blocks across the
## dropped line into one long block (the docks' warehouse rows).
var street_keep_x: int = 1
## Tiles of quay apron + water at the city's east edge (0 = none; the docks), and the water's
## ground art (city_textures ids, checkered by tile; 72, the plain asphalt box, until art lands).
var water_tiles: int = 0
var water_ground: Array[int] = [72]
## The quay edge art [straight, inner corner] (DockPainter.quay_case; empty = open water and the
## apron's bollard line, the v15 look).
var quay_ground: Array[int] = []
## Container-yard stacks (DockPainter.yard; empty = a yard paints as a plaza, the v15 look),
## one per DockPainter.YARD_SLOTS slot under yard_prop_share.
var yard_props: Array[int] = []
## Long roofs drawn with a south-eave feature (a hoist): never turned 180 deg (DockPainter).
var upright_roofs: Array[int] = []
## A plaza block's centrepiece on its middle tile (a city_textures id; -1 = none, slots only).
var plaza_centre: int = -1
## A plaza tile's ground (a city_textures id; -1 = the sidewalk paving 13 in quarter turns); a
## zone ground only turns 0 / 180 deg, so a bond pattern keeps its heading across tiles.
var plaza_ground: int = -1
## Plaza props that stand at most once a plaza block, each on a seeded tile
## (TilePainter.plaza_single).
var plaza_singles: Array[int] = []
## The docks quay apron's ground (-1 = the sidewalk paving 13), in quarter turns.
var apron_ground: int = -1
## A container-yard tile's ground (-1 = the sidewalk paving 13 in quarter turns): painted bays
## under DockPainter.YARD_SLOTS, so it never turns.
var yard_ground: int = -1
## At most one lettered landmark roof a block (BlockPainter.sign_tile; false = the v14 rule).
var one_sign: bool = false
var yard_prop_share: float = 0.0
## Quay apron dressing (DockPainter.apron_prop): one prop on the land side of an apron tile under
## apron_prop_share (empty = a bare apron, the v25 look).
var apron_props: Array[int] = []
## A zone's sidewalk furniture mix (KerbDresser.dress; empty = KerbDresser.KERB_PROPS, n14).
var kerb_props: Array[int] = []
## A zone's wall-side clutter mix (KerbDresser._wall_prop; empty = KerbDresser.WALL_PROPS, n14).
var wall_props: Array[int] = []
var apron_prop_share: float = 0.0
## A prop by the coping on the middle tile of each basin's west quay (-1 = none; DockPainter).
var quay_edge_prop: int = -1
## A boat drawn flat (no card) in a basin's open water by its west quay, bow north, on
## basin_boat_share of the basins (DockDresser.quay_edge; -1 = none).
var basin_boat: int = -1
var basin_boat_share: float = 0.0
## Dock 9's harbour office roof (DockDresser.shed_or_office; -1 = none): it replaces the shed
## at the quay end of the south row of the docks block nearest the quay's middle. office_tile
## caches that tile (UNRESOLVED until the first docks shed asks).
var office_roof: int = -1
var office_tile: Vector2i = UNRESOLVED
## The traffic car art a spawn in this zone picks from (empty = CitySpawner.CAR_ART). Not a
## generator input: the police lane's spawner reads it game side (VehicleProfile.
## archetype_of_variant: 3 taxi, 4 van, 5 pickup), so the docks run vans and pickups.
var car_art: Array[int] = []


static func from_row(row: Dictionary) -> CityZone:
	var z: CityZone = CityZone.new()
	z.id = StringName(str(row.get("id", "mixed")))
	z.faction = StringName(str(row.get("faction", "")))
	for key: String in FLOATS:
		if row.has(key):
			var f: float = row[key]
			z.set(key, f)
	for key: String in [
		"car_lane",
		"street_keep_x",
		"water_tiles",
		"plaza_centre",
		"plaza_ground",
		"apron_ground",
		"yard_ground",
		"quay_edge_prop",
		"office_roof",
		"basin_boat",
	]:
		if row.has(key):
			var f: float = row[key]
			z.set(key, int(f))
	var signs_one: bool = row.get("one_sign", false)
	z.one_sign = signs_one
	for key: String in LISTS:
		if row.has(key):
			var values: Array = row[key]
			z.set(key, ints(values))
	return z


static func ints(values: Array) -> Array[int]:
	var out: Array[int] = []
	for v: float in values:
		out.append(int(v))
	return out
