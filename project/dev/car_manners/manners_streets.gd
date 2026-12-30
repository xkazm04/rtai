class_name MannersStreets
extends RefCounted
## n45 car-manners (dev): ten streets of the city, the same for every probe: the longest straight
## east-west piece of road (LONG to SHORT tiles) near each of ten points spread over the map. The
## parked car or Rivet stands in the middle of its east-bound lane.

const TILE_M: float = 8.0
const LONG: int = 12
const SHORT: int = 7
const REACH: int = 20
const NEAR: Array[Vector2] = [
	Vector2(268, 270),
	Vector2(800, 300),
	Vector2(1300, 350),
	Vector2(1750, 450),
	Vector2(350, 950),
	Vector2(1000, 1034),
	Vector2(1650, 1050),
	Vector2(338, 1606),
	Vector2(1000, 1600),
	Vector2(1650, 1650),
]


## The spot in the middle of the lane of street `k`; the city's bubble is there after it. INF when
## no road is near.
static func spot(city: CitySystem, k: int) -> Vector2:
	city.focus = NEAR[k]
	city.target = NEAR[k]
	city.residency.update(NEAR[k])
	var from: Vector2 = (NEAR[k] / TILE_M).floor() * TILE_M + Vector2.ONE * TILE_M * 0.5
	for tiles: int in range(LONG, SHORT - 1, -1):
		for ring: int in REACH:
			for dy: int in [ring, -ring]:
				for dx: int in range(-REACH, REACH - tiles):
					var at: Vector2 = from + Vector2(dx, dy) * TILE_M
					if _straight(city.sim, at, tiles):
						var mid: float = floorf(tiles * 0.5) * TILE_M
						return at + Vector2(mid, CitySimState.LANE_OFF[0])
	return Vector2.INF


static func _straight(sim: CitySimBackend, at: Vector2, tiles: int) -> bool:
	for k: int in tiles:
		if sim.tile_at(at.x + k * TILE_M, at.y) != SimConst.T_ROAD_H:
			return false
	return true
