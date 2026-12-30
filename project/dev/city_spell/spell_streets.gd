class_name SpellStreets
extends RefCounted
## n45 city-spell (dev): where the walks begin: MannersStreets' ten (0 to 9), five more that the
## mend was not made on (10 to 14), five busy spots to stand at (20 to 24, by a junction).

const NEW: Array[Vector2] = [
	Vector2(560, 620),
	Vector2(1180, 760),
	Vector2(1480, 1380),
	Vector2(620, 1320),
	Vector2(1820, 860),
]
const BUSY: Array[Vector2] = [
	Vector2(1000, 1034),
	Vector2(338, 1606),
	Vector2(800, 300),
	Vector2(1300, 350),
	Vector2(1650, 1050),
]
const PAVEMENT_M: float = 4.5  # from the road's middle to where Rivet stands: 8 m


## Rivet's place on the pavement of street `k`; the city's bubble is there after it.
static func start(city: CitySystem, k: int) -> Vector2:
	if k < 10:
		return MannersStreets.spot(city, k) + Vector2(0.0, 6.0)
	var want: Vector2 = NEW[k - 10] if k < 20 else BUSY[k - 20]
	city.focus = want
	city.target = want
	city.residency.update(want)
	return _pavement(city, want, k >= 20)


static func _pavement(city: CitySystem, want: Vector2, corner: bool) -> Vector2:
	for ring: int in 60:
		for dy: int in range(-ring, ring + 1):
			for dx: int in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dy)) != ring:
					continue
				var at: Vector2 = want.floor() + Vector2(dx + 0.5, dy + 0.5)
				if _good(city.sim, at, corner):
					return at
	return want


## Two metres in from the kerb; `corner`: with a junction 9 m off both ways.
static func _good(sim: CitySimBackend, at: Vector2, corner: bool) -> bool:
	if sim.cell_at(at.x, at.y) != SimConst.C_WALK:
		return false
	if corner:
		return sim.tile_at(at.x + 9.0, at.y + 9.0) == SimConst.T_INTER
	var road: bool = sim.tile_at(at.x, at.y - 6.0) == SimConst.T_ROAD_H
	return road and sim.cell_at(at.x, at.y - 2.0) == SimConst.C_WALK
