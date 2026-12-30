class_name StreetRoofs
extends RefCounted
## Whether a building hides what is drawn over somebody in the city (n45 umbrellas): the rule
## CityOcclusion patches a rig by, asked for his umbrella. Render only.

var _near: CityOccluders = null


## Null when nothing is lifted over the street, so nobody is ever hidden.
static func of(view: CityView, city: CitySystem) -> StreetRoofs:
	var lift: ChunkLift = view.chunks.lift
	if lift == null or not lift.occlude or not ViewMode.shared().occlude:
		return null
	var roofs: StreetRoofs = StreetRoofs.new()
	roofs._near = CityOccluders.new(lift, city.residency)
	return roofs


## Whether `point` over somebody with his feet at `feet` (both px) is on a building before him.
func hides(feet: Vector2, point: Vector2) -> bool:
	var box: Rect2 = Rect2(point - Vector2.ONE, Vector2.ONE * 2.0)
	for b: CityOccluders.Bld in _near.near(feet / SimConst.PX_PER_M, box):
		if feet.y < b.r.position.y + CityOcclusion.NORTH_TOL_PX and b.area.has_point(point):
			return true
	return false
