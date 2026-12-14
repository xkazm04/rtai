class_name RoamCops
extends RefCounted
## Night n40 roam: the city sim's police on foot, read for the fight pocket and given back to it.
## A sim cop's look (its art variant) names the squad archetype he fights as: the foot cop (art 7)
## a patrol cop, the heat-3 squad's riot look (6) a riot cop, its SWAT look (8) the SWAT rifle.

const RIOT_ART: int = 6
const SWAT_ART: int = 8
const BACK_MPS: float = 3.4


## The squad archetype for a sim cop of art `art`.
static func archetype(art: int) -> StringName:
	if art == RIOT_ART:
		return &"riot_cop"
	if art == SWAT_ART:
		return &"swat"
	return &"patrol_cop"


## The slot of the live (not dead) sim cop nearest `at` within `r`, else -1.
static func nearest(snap: PackedFloat64Array, at: Vector2, r: float) -> int:
	var best: int = -1
	var best_d: float = r
	var i: int = 0
	while i + SimConst.SNAP_STRIDE <= snap.size() and snap[i] < SimConst.SNAP_PROJ_BASE:
		if _cop(snap, i):
			var d: float = Vector2(snap[i + 4], snap[i + 5]).distance_to(at)
			if d <= best_d:
				best_d = d
				best = int(snap[i])
		i += SimConst.SNAP_STRIDE
	return best


## Every live sim cop within `r` of `at`, nearest first: (slot, art, x, y).
static func within(sim: CitySimBackend, at: Vector2, r: float) -> Array[Vector4]:
	var snap: PackedFloat64Array = sim.snapshot()
	var variants: PackedByteArray = sim.get_variants()
	var out: Array[Vector4] = []
	var i: int = 0
	while i + SimConst.SNAP_STRIDE <= snap.size() and snap[i] < SimConst.SNAP_PROJ_BASE:
		var p: Vector2 = Vector2(snap[i + 4], snap[i + 5])
		if _cop(snap, i) and p.distance_to(at) <= r:
			var slot: int = int(snap[i])
			var art: int = variants[slot] if slot < variants.size() else SimConst.ART_COP
			out.append(Vector4(slot, art, p.x, p.y))
		i += SimConst.SNAP_STRIDE
	var by_d: Callable = func(a: Vector4, b: Vector4) -> bool:
		var da: float = Vector2(a.z, a.w).distance_squared_to(at)
		var db: float = Vector2(b.z, b.w).distance_squared_to(at)
		return da < db or (da == db and a.x < b.x)
	out.sort_custom(by_d)
	return out


## Fighter `h` back in the sim as an engaged cop of art `art` where he stands, facing as he faced.
static func give_back(sim: CitySimBackend, h: Fighter, art: int) -> bool:
	var face: Vector2 = h.facing if h.facing != Vector2.ZERO else Vector2.RIGHT
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED
	var spec: Array = [
		SimConst.K_COP, h.pos.x, h.pos.y, face.x, face.y, art, fl, BACK_MPS, 0.0, 0.0
	]
	return sim.spawn(PackedFloat64Array(spec)) >= 0


static func _cop(snap: PackedFloat64Array, i: int) -> bool:
	return int(snap[i + 1]) == SimConst.K_COP and int(snap[i + 2]) != SimConst.M_DEAD
