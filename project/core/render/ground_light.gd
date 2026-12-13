class_name GroundLight
extends RefCounted
## n39 gfx round 2 (--look-n39): light lies ON the ground. LightLayer's quads are additive over
## the whole page, so a cop inside a lamp pool or beside a muzzle flash printed pale and washed
## out: the light flattened the bodies it should have shown. Under the look the same lights (the
## same pool, budget, ticks and flicker) are handed to the street wear pass instead, which prints
## them into the world frame in metres, under the actors: a drawn patch of paper on the road and
## the walls, with every body on it still in full ink. Render only.

## The wear shader's array size (lights.json max_lights is 40).
const MAX: int = 40


## The live lights of `pool` at `tick` as the wear shader's three rows per light:
## a = (x m, y m, radius m, strength), b = (heading rad, cone half-angle rad or 0, steps, rim),
## c = (r, g, b, packed alt ink). Expired timed lights are left out.
static func rows(
	pool: LightPool, kinds: Dictionary[StringName, Dictionary], tick: int
) -> Array[PackedVector4Array]:
	var a: PackedVector4Array = PackedVector4Array()
	var b: PackedVector4Array = PackedVector4Array()
	var c: PackedVector4Array = PackedVector4Array()
	for i: int in pool.used.size():
		if a.size() >= MAX:
			break
		if pool.used[i] == 0 or (pool.life[i] > 0 and tick - pool.born[i] >= pool.life[i]):
			continue
		var k: Dictionary = kinds[pool.kind[i]]
		var ink: Color = pool.ink_at(i, k, tick)
		var at: Vector2 = pool.xf[i].origin / LightPool.PX_PER_M
		var radius: float = k["radius_m"]
		var data: Color = LightPool.custom_data(k)
		@warning_ignore("return_value_discarded")
		a.append(Vector4(at.x, at.y, radius, ink.a))
		@warning_ignore("return_value_discarded")
		b.append(Vector4(pool.xf[i].get_rotation(), data.g, data.r, data.b))
		@warning_ignore("return_value_discarded")
		c.append(Vector4(ink.r, ink.g, ink.b, data.a))
	return [a, b, c]


## `rows` padded to MAX entries each (a uniform array is always written whole).
static func padded(rows_in: Array[PackedVector4Array]) -> Array[PackedVector4Array]:
	var out: Array[PackedVector4Array] = []
	for r: PackedVector4Array in rows_in:
		var full: PackedVector4Array = r.duplicate()
		@warning_ignore("return_value_discarded")
		full.resize(MAX)
		out.append(full)
	return out
