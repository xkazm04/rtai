class_name ClashBurst
extends RefCounted
## n39 impact: one earned contact on screen: its row, where (m), which way (unit) and when.
## Everything drawn is a fixed function of (row, key, age): no RNG, a film is repeatable.

var row: ImpactTable.Row
var at: Vector2
## The same contact on the ground (m): `at` is lifted to the chest by the row's lift_m.
var ground: Vector2
var dir: Vector2
var tick: int
var key: int
## The struck robot while the burst is seated on its drawn plate (HitSpray), else null.
var follow: Fighter = null


static func make(p_row: ImpactTable.Row, p_at: Vector2, p_dir: Vector2, p_tick: int) -> ClashBurst:
	var b: ClashBurst = ClashBurst.new()
	b.row = p_row
	b.ground = p_at
	b.at = p_at - Vector2(0.0, p_row.lift_m)
	b.dir = p_dir.normalized() if p_dir != Vector2.ZERO else Vector2.RIGHT
	b.tick = p_tick
	b.key = p_tick * 31 + roundi(p_at.x * 97.0) + roundi(p_at.y * 57.0)
	return b


## Moves the contact to `chest` (m): the plate as drawn this frame (the row's lift is in it).
func seat(chest: Vector2) -> void:
	at = chest
	ground = chest + Vector2(0.0, row.lift_m)


## A repeatable draw in 0..1 for piece `i` of this burst (`salt` picks the property).
func rnd(i: int, salt: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(key % 4096 + salt) * 78.233) * 43758.5453, 1.0)


## Spark `i`: its two ends in metres at `age` ticks (x,y = tail, z,w = head); INF when it is out.
func spark(i: int, age: int) -> Vector4:
	var life: float = row.spark_ticks * (0.55 + 0.45 * rnd(i, 2))
	var t: float = age / maxf(life, 1.0)
	if t >= 1.0 or age < 0:
		return Vector4(INF, INF, INF, INF)
	var u: Vector2 = Vector2.from_angle(dir.angle() + (rnd(i, 0) - 0.5) * row.spark_cone)
	var speed: float = 0.3 + 0.7 * rnd(i, 1)
	var far: float = row.spark_reach_m * speed * (1.0 - pow(1.0 - t, 2.6))
	var length: float = row.spark_reach_m * speed * 0.5 * pow(1.0 - t, 1.2)
	var arc: Vector2 = Vector2(0.0, -sin(PI * t) * 0.3 * speed)
	var head: Vector2 = at + u * far + arc
	var tail: Vector2 = at + u * maxf(far - length, 0.0) + arc * 0.8
	return Vector4(tail.x, tail.y, head.x, head.y)


## Chip `i`: where it is (x, y, m), how high it hops (z, m) and its turn (w, rad) at `age`.
func chip(i: int, age: int) -> Vector4:
	var flight: float = 12.0 + 10.0 * rnd(i, 5)
	var t: float = clampf(age / flight, 0.0, 1.0)
	var u: Vector2 = Vector2.from_angle(dir.angle() + (rnd(i, 3) - 0.5) * row.spark_cone * 0.8)
	var reach: float = row.chip_reach_m * (0.3 + 0.7 * rnd(i, 4))
	var lands: Vector2 = ground + u * reach * (1.0 - pow(1.0 - t, 2.0))
	var hop: float = sin(PI * t) * (0.35 + 0.5 * rnd(i, 6)) + row.lift_m * (1.0 - t)
	return Vector4(lands.x, lands.y, hop, (2.0 + 5.0 * rnd(i, 7)) * t * TAU)


## 1 while the chips lie, falling to 0 over the last FADE ticks of their stay.
func chip_alpha(age: int, fade: int) -> float:
	return clampf(float(row.chip_stay_ticks - age) / float(maxi(fade, 1)), 0.0, 1.0)


## True while something of it still moves (the frame must be redrawn).
func moving(age: int, fade: int) -> bool:
	if age <= maxi(row.live_ticks(), 24 if row.chips > 0 else 0):
		return true
	return row.chips > 0 and age >= row.chip_stay_ticks - fade and age <= row.chip_stay_ticks


func done(age: int) -> bool:
	return age > maxi(row.live_ticks(), row.chip_stay_ticks if row.chips > 0 else 0)
