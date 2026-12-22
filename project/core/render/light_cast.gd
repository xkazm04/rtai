class_name LightCast
extends RefCounted
## n43 light: which of the light model's lights a body's shadow falls away from
## (data/tables/lamp_shadows.json, gtai.lamp_shadows/1). Every body has ONE light, the strongest at
## its feet. Pure arithmetic on LightPool's slots: no nodes, no RNG, no sim state.

const TABLE: String = "res://data/tables/lamp_shadows.json"
const SCHEMA: String = "gtai.lamp_shadows/1"
## Under this distance (m) a lamp is straight overhead: the shadow fades instead of spinning.
const OVERHEAD_M: Vector2 = Vector2(0.15, 0.7)
## The share of a light's reach over which its shadows keep full ink.
const FULL_SHARE: float = 0.55


## One light that throws, this tick.
class Lamp:
	extends RefCounted
	var at: Vector2 = Vector2.ZERO
	var heading: float = 0.0
	## Half the cone (rad); 0 = all round.
	var cone: float = 0.0
	var reach: float = 0.0
	var height: float = 1.0
	var gain: float = 1.0
	## A shot or a blast: its shadow snaps in.
	var timed: bool = false
	## The same light keeps its key from tick to tick.
	var key: int = -1

	## How strongly this light throws a shadow from `p` (m): 0..1.
	func strength(p: Vector2) -> float:
		var d: Vector2 = p - at
		var r: float = d.length()
		if r >= reach:
			return 0.0
		var k: float = gain * (1.0 - smoothstep(reach * FULL_SHARE, reach, r))
		k *= smoothstep(OVERHEAD_M.x, OVERHEAD_M.y, r)
		if cone > 0.0:
			var off: float = absf(angle_difference(d.angle(), heading))
			k *= 1.0 - smoothstep(cone * 0.85, cone * 1.1, off)
		return k


var max_bodies: int = 0
var len_min: float = 0.0
var len_max: float = 0.0
var keep_k: float = 1.0
var ease_ticks: int = 1
## kind -> (height m, reach m, gain)
var throws: Dictionary[StringName, Vector3] = {}


static func shipped() -> LightCast:
	var out: LightCast = LightCast.new()
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	out.max_bodies = roundi(t.num(t.raw, "max_bodies"))
	out.len_min = t.num(t.raw, "len_min")
	out.len_max = t.num(t.raw, "len_max")
	out.keep_k = t.num(t.raw, "keep_k")
	out.ease_ticks = maxi(roundi(t.num(t.raw, "ease_ticks")), 1)
	for row: Dictionary in t.array(t.raw, "kinds"):
		var v: Vector3 = Vector3(t.num(row, "h_m"), t.num(row, "reach_m"), t.num(row, "gain"))
		out.throws[StringName(t.text(row, "id"))] = v
	return out


## The live lights of `pool` that throw a shadow at `tick`.
func lamps(pool: LightPool, kinds: Dictionary[StringName, Dictionary], tick: int) -> Array[Lamp]:
	var out: Array[Lamp] = []
	for i: int in pool.used.size():
		if pool.used[i] == 0 or not throws.has(pool.kind[i]):
			continue
		if pool.life[i] > 0 and tick - pool.born[i] >= pool.life[i]:
			continue
		var row: Vector3 = throws[pool.kind[i]]
		var l: Lamp = Lamp.new()
		l.at = pool.xf[i].origin / LightPool.PX_PER_M
		l.heading = pool.xf[i].get_rotation()
		var cone: float = kinds[pool.kind[i]].get("cone_deg", 0.0)
		l.cone = deg_to_rad(cone)
		l.height = row.x
		l.reach = row.y
		l.gain = row.z
		l.timed = pool.life[i] > 0
		l.key = i if not l.timed else i + (pool.born[i] + 1) * pool.used.size()
		out.append(l)
	return out


## The lamp whose shadow a body at `p` throws: the strongest, but the one it already has (`key`)
## until another is keep_k times stronger. Null when none reaches it.
func pick(all: Array[Lamp], p: Vector2, key: int) -> Lamp:
	var best: Lamp = null
	var top: float = 0.02
	for l: Lamp in all:
		var k: float = l.strength(p) * (keep_k if l.key == key else 1.0)
		if k > top:
			top = k
			best = l
	return best


## A shadow's length in body heights for a body `d` metres from a lamp hanging `height` m up.
func length_k(d: float, height: float) -> float:
	return clampf(d / maxf(height, 0.1), len_min, len_max)
