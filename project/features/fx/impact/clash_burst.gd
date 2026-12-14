class_name ClashBurst
extends RefCounted
## n39 impact: one earned contact on screen: its row, where (m), which way (unit) and when.
## Everything drawn is a fixed function of (row, key, age): no RNG, a film is repeatable.

## Every chip has landed by this age (ticks).
const CHIP_FLIGHT_TICKS: int = 24

var row: ImpactTable.Row
var at: Vector2
## The same contact on the ground (m): `at` is lifted to the chest by the row's lift_m.
var ground: Vector2
var dir: Vector2
var tick: int
var key: int
## The struck robot while the burst is seated on its drawn plate (HitSpray), else null.
var follow: Fighter = null
## The contact's shift to the far side of the struck body (m; the row's far_m along the way from
## the attacker): in the tilted view a body struck from the south stands behind Rivet's card.
var shift: Vector2 = Vector2.ZERO
## n40: the tick from which its flare is no longer drawn (-1 = its whole flash_ticks).
var cut_tick: int = -1
## n40: no ring (a boss answer: its ring and the soul's stroke read as a dial).
var ring_cut: bool = false
var _way: PackedVector2Array = PackedVector2Array()
var _speed: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()


static func make(p_row: ImpactTable.Row, p_at: Vector2, p_dir: Vector2, p_tick: int) -> ClashBurst:
	var b: ClashBurst = ClashBurst.new()
	b.row = p_row
	b.ground = p_at
	b.at = p_at - Vector2(0.0, p_row.lift_m)
	b.dir = p_dir.normalized() if p_dir != Vector2.ZERO else Vector2.RIGHT
	b.tick = p_tick
	b.key = p_tick * 31 + roundi(p_at.x * 97.0) + roundi(p_at.y * 57.0)
	b._cast_sparks()
	return b


## Moves the contact to `chest` (m): the plate as drawn this frame (the row's lift is in it).
func seat(chest: Vector2) -> void:
	at = chest + shift
	ground = at + Vector2(0.0, row.lift_m)


## A repeatable draw in 0..1 for piece `i` of this burst (`salt` picks the property).
func rnd(i: int, salt: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(key % 4096 + salt) * 78.233) * 43758.5453, 1.0)


## Spark `i`: its two ends in metres at `age` ticks (x,y = tail, z,w = head); INF when it is out.
func spark(i: int, age: int) -> Vector4:
	var t: float = age / _life[i]
	if t >= 1.0 or age < 0:
		return Vector4(INF, INF, INF, INF)
	var reach: float = row.spark_reach_m * _speed[i]
	var far: float = reach * (1.0 - pow(1.0 - t, 2.6))
	var length: float = reach * 0.5 * pow(1.0 - t, 1.2)
	var arc: Vector2 = Vector2(0.0, -sin(PI * t) * 0.3 * _speed[i])
	var head: Vector2 = at + _way[i] * far + arc
	var tail: Vector2 = at + _way[i] * maxf(far - length, 0.0) + arc * 0.8
	return Vector4(tail.x, tail.y, head.x, head.y)


## Each spark's way, speed and life, drawn once (a frame then only multiplies).
func _cast_sparks() -> void:
	for i: int in row.sparks:
		@warning_ignore_start("return_value_discarded")
		_way.append(Vector2.from_angle(dir.angle() + (rnd(i, 0) - 0.5) * row.spark_cone))
		_speed.append(0.3 + 0.7 * rnd(i, 1))
		_life.append(maxf(row.spark_ticks * (0.55 + 0.45 * rnd(i, 2)), 1.0))
		@warning_ignore_restore("return_value_discarded")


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


## True while its flare, sparks, ring or lines still draw (the layer must be redrawn).
func moving(age: int) -> bool:
	return age <= row.live_ticks()


## True while a chip is in the air or fading out (the ground node must be redrawn).
func chips_moving(age: int, fade: int) -> bool:
	if row.chips <= 0:
		return false
	return age <= CHIP_FLIGHT_TICKS or (age >= row.chip_stay_ticks - fade and not done(age))


func done(age: int) -> bool:
	return age > maxi(row.live_ticks(), row.chip_stay_ticks if row.chips > 0 else 0)


## More bursts than `keep`, or more chips on the ground than `chip_cap`: the oldest go first
## (never the newest, never a burst without chips for the chips' sake). True when chips left.
static func trim(bursts: Array[ClashBurst], keep: int, chip_cap: int) -> bool:
	while bursts.size() > keep:
		bursts.remove_at(0)
	var chips: int = 0
	var cut: bool = false
	for i: int in range(bursts.size() - 1, -1, -1):
		chips += bursts[i].row.chips
		if chips > chip_cap and bursts[i].row.chips > 0 and i < bursts.size() - 1:
			bursts.remove_at(i)
			cut = true
	return cut
