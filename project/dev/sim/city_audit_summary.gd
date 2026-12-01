class_name CityAuditSummary
extends RefCounted
## Per-zone totals of the arena audit's windows (w07 VC-12): walkable m2 by kind, cover pieces per
## 100 m2 walkable and per 10 m of sidewalk, parked cars per 100 m of kerb, the sight-line spread
## (the median over windows of each window's p50 and p95, and the zone max), and the enclosed
## spaces by kind with entrance counts, dead ends and the court bar numbers (the fewest cover
## pieces and the longest sight line of any one space).


class Acc:
	extends RefCounted
	var windows: int = 0
	var walk: Dictionary[String, int] = {}
	var cover: int = 0
	var parked: int = 0
	var kerb_m: int = 0
	var sight_max: int = 0
	var p50s: Array[int] = []
	var p95s: Array[int] = []
	var spaces: Dictionary[String, SpaceAcc] = {}

	func _init() -> void:
		for k: String in CityAuditCore.KINDS:
			walk[k] = 0


class SpaceAcc:
	extends RefCounted
	var n: int = 0
	var m2: int = 0
	var dead_ends: int = 0
	var entrances: Dictionary[String, int] = {}
	var cover_min: int = -1
	var sight_max: int = 0

	func to_dict() -> Dictionary:
		return {
			"n": n,
			"m2": m2,
			"dead_ends": dead_ends,
			"entrances": entrances,
			"cover_min": cover_min,
			"sight_max": sight_max,
		}


static func zones(blocks: Array[Dictionary]) -> Dictionary:
	var acc: Dictionary[String, Acc] = {}
	for d: Dictionary in blocks:
		var z: String = d["zone"]
		if not acc.has(z):
			acc[z] = Acc.new()
		_add(acc[z], d)
	var out: Dictionary = {}
	for z: String in acc:
		out[z] = _finish(acc[z])
	return out


static func _add(a: Acc, d: Dictionary) -> void:
	a.windows += 1
	var walk: Dictionary = d["walk_m2"]
	for k: String in walk:
		var n: int = walk[k]
		a.walk[k] += n
	var cover: int = d["cover"]
	var parked: int = d["parked"]
	var kerb: int = d["kerb_m"]
	a.cover += cover
	a.parked += parked
	a.kerb_m += kerb
	var sight: Dictionary = d["sight"]
	var smax: int = sight["max"]
	a.sight_max = maxi(a.sight_max, smax)
	a.p50s.append(sight["p50"])
	a.p95s.append(sight["p95"])
	var spaces: Array = d["spaces"]
	for sp: Dictionary in spaces:
		_add_space(a, sp)


static func _add_space(a: Acc, sp: Dictionary) -> void:
	var kind: String = sp["kind"]
	if not a.spaces.has(kind):
		a.spaces[kind] = SpaceAcc.new()
	var s: SpaceAcc = a.spaces[kind]
	var m2: int = sp["m2"]
	var doors: int = sp["entrances"]
	var cover: int = sp["cover"]
	var sight: int = sp["sight_max"]
	s.n += 1
	s.m2 += m2
	s.entrances[str(doors)] = s.entrances.get(str(doors), 0) + 1
	s.dead_ends += 1 if doors == 1 else 0
	s.cover_min = cover if s.cover_min < 0 else mini(s.cover_min, cover)
	s.sight_max = maxi(s.sight_max, sight)


static func _finish(a: Acc) -> Dictionary:
	var total: int = 0
	for k: String in a.walk:
		total += a.walk[k]
	var sidewalk_m: float = a.walk["sidewalk"] / CityGen.WALK_M
	return {
		"windows": a.windows,
		"walk_m2": a.walk,
		"walk_total_m2": total,
		"cover_pieces": a.cover,
		"cover_per_100m2": snappedf(a.cover * 100.0 / maxf(total, 1.0), 0.001),
		"cover_per_10m_sidewalk": snappedf(a.cover * 10.0 / maxf(sidewalk_m, 1.0), 0.001),
		"parked": a.parked,
		"parked_per_100m_kerb": snappedf(a.parked * 100.0 / maxf(a.kerb_m, 1.0), 0.001),
		"sight_window_p50_median": _median(a.p50s),
		"sight_window_p95_median": _median(a.p95s),
		"sight_max": a.sight_max,
		"spaces": _spaces(a),
	}


static func _spaces(a: Acc) -> Dictionary:
	var out: Dictionary = {}
	for k: String in a.spaces:
		out[k] = a.spaces[k].to_dict()
	return out


static func _median(v: Array[int]) -> int:
	if v.is_empty():
		return 0
	var s: Array[int] = v.duplicate()
	s.sort()
	return s[floori((s.size() - 1) / 2.0)]
