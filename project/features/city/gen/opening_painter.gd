class_name OpeningPainter
extends RefCounted
## Paints an alley or court tile (w07 VC-13, CityOpenings): the ground (alley: the plain asphalt
## 72; court: the zone's plaza ground), C_WALK cells, a thin crowd, and the dressing from the
## zone's alley_props / court_props through KerbDresser.prop (solid props stamp their cells).
## An alley tile takes one prop flush to its north or south wall (alternating by column, so the
## lane between stays 5 m open); a court tile takes up to two in its corners; the court's mouth
## stays clear.

const T_ASPHALT: int = 72
const ALLEY_SHARE: float = 0.7
const COURT_SLOTS: Array[Vector2] = [Vector2(2.0, 2.0), Vector2(6.0, 6.0)]
const COURT_SHARE: float = 0.6
const PED_K: float = 0.3


static func paint(g: CityGen, b: ChunkBuild, kerb: KerbDresser, t: Vector2i, kind: int) -> int:
	var o: Vector2 = TilePainter.origin(t)
	var zone: CityZone = g.zones.of_tile(t)
	var ground: int = T_ASPHALT
	if kind == CityOpenings.COURT:
		ground = zone.plaza_ground if zone.plaza_ground >= 0 else 13
	b.add(ChunkBuild.L_GROUND, ground, o + Vector2(4.0, 4.0), 0.0)
	b.stamp(Rect2(o, Vector2(8, 8)), SimConst.C_WALK)
	b.chunk.dens_ped[TilePainter.local_index(t)] = int(zone.ped_plaza * PED_K * b.district)
	if kind == CityOpenings.ALLEY:
		_alley_prop(g, b, kerb, zone, t)
	elif Vector2i(posmod(t.x, CityGen.PERIOD), posmod(t.y, CityGen.PERIOD)) != CityOpenings.MOUTH:
		_court_props(g, b, kerb, zone, t)
	return SimConst.T_PLAZA


static func _alley_prop(
	g: CityGen, b: ChunkBuild, kerb: KerbDresser, zone: CityZone, t: Vector2i
) -> void:
	var props: Array[int] = zone.alley_props
	if props.is_empty() or g.rnd(t.x, t.y, 0, 93) >= ALLEY_SHARE:
		return
	var tex: int = props[int(g.rnd(t.x, t.y, 0, 94) * props.size())]
	var half: float = g.sizes[tex].y * 0.5
	var north: bool = posmod(t.x, 2) == 0
	var y: float = half + 0.1 if north else 8.0 - half - 0.1
	kerb.prop(g, b, tex, TilePainter.origin(t) + Vector2(4.0, y), 0.0)


static func _court_props(
	g: CityGen, b: ChunkBuild, kerb: KerbDresser, zone: CityZone, t: Vector2i
) -> void:
	var props: Array[int] = zone.court_props
	if props.is_empty():
		return
	for k: int in COURT_SLOTS.size():
		if g.rnd(t.x, t.y, k, 95) < COURT_SHARE:
			var tex: int = props[int(g.rnd(t.x, t.y, k, 96) * props.size())]
			var rot: float = deg_to_rad(90.0 * int(g.rnd(t.x, t.y, k, 97) * 2.0))
			kerb.prop(g, b, tex, TilePainter.origin(t) + COURT_SLOTS[k], rot)
