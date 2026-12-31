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
	var mode: int = int(snap[i + 2])  # n45: one getting out of his car is not in the fight yet
	return int(snap[i + 1]) == SimConst.K_COP and mode not in [SimConst.M_DEAD, SimConst.M_OUT]


## The squad's route map for a pocket: a square of `half_m` round `at` over the city's walk cells,
## installed as the arena's guard map and the squad's (made on first use). Returns its build time
## (us; probe only, never hashed).
static func route_map(stage: ArenaStage, at: Vector2, half_m: float) -> int:
	var t0: int = Time.get_ticks_usec()
	var half: Vector2 = Vector2.ONE * half_m
	var map: GuardRouteMap = GuardRouteMap.new(
		Rect2(at - half, half * 2.0), [], stage.cells, stage.arena.tuning.human["radius_m"]
	)
	stage.arena.guard_map = map
	if stage.arena.squad_ai == null:
		stage.arena.squad_ai = SquadInPicture.squad(map)
	else:
		stage.arena.squad_ai.set_route_map(map)
	return Time.get_ticks_usec() - t0
