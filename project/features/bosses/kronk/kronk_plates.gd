class_name KronkPlates
extends RefCounted
## Rivet's hits show on the giant (render only): each time Kronk has lost another LINES-th of
## his health a plate is knocked off his trunk. It flies away from Rivet in an arc, spins, lands
## and lies on the yard. No RNG: a plate's path comes from its index. Positions in metres,
## ages in sim ticks.

## A plate comes off for every 1/LINES of his health.
const LINES: int = 12
const FLIGHT_TICKS: int = 34
## A plate on the yard is debris, not a halo chunk (those float and stop shots): it goes flat
## and takes the floor's dust over SETTLE_TICKS, and is gone after LIE_TICKS, so the yard stays
## readable.
const LIE_TICKS: int = 540
const SETTLE_TICKS: int = 30
const KEEP: int = 6
const DUST: Color = Color(0.5, 0.46, 0.43)
## A lying plate is drawn this flat (its height over its width, against the flying one's).
const FLAT: float = 0.55
## Where on the trunk a plate comes off (m above his feet), how far it flies, how high.
const FROM_H_M: float = 3.9
const FAR_M: float = 5.5
const ARC_M: float = 2.4

## The plates shed so far (lines crossed).
var shed: int = 0
## Each plate: x, y = where it came off (m); z = the tick; w = its direction (radians).
var _plates: Array[Vector4] = []


## One view frame: `hp_frac` is his health now, `from_rivet` the unit vector Rivet -> him.
func watch(hp_frac: float, at: Vector2, from_rivet: Vector2, tick: int) -> int:
	var lines: int = clampi(floori((1.0 - hp_frac) * float(LINES)), 0, LINES)
	var fresh: int = 0
	while shed < lines:
		shed += 1
		fresh += 1
		var spread: float = (float(shed * 7 % 5) - 2.0) * 0.32
		_plates.append(Vector4(at.x, at.y, tick, from_rivet.angle() + spread))
		if _plates.size() > KEEP:
			_plates.remove_at(0)
	return fresh


func count() -> int:
	return _plates.size()


## Where plate `i` is at `tick`: x, y on the floor (m) and its height (m).
func where(i: int, tick: int) -> Vector3:
	var p: Vector4 = _plates[i]
	var k: float = clampf(float(tick - int(p.z)) / float(FLIGHT_TICKS), 0.0, 1.0)
	var far: float = FAR_M * (0.7 + 0.15 * float(i % 3))
	var at: Vector2 = Vector2(p.x, p.y) + Vector2.from_angle(p.w) * far * k
	var h: float = FROM_H_M * (1.0 - k) + ARC_M * 4.0 * k * (1.0 - k)
	return Vector3(at.x, at.y, h)


## Draws the plates in the air (`flying`) or the ones lying on the yard: the view calls it
## once over the body and once under it.
func draw(ci: CanvasItem, tick: int, px_per_m: float, flying: bool) -> void:
	var ink: Color = Color(0.09, 0.075, 0.106)
	for i: int in _plates.size():
		var age: int = tick - int(_plates[i].z)
		if age < 0 or age > LIE_TICKS or (age < FLIGHT_TICKS) != flying:
			continue
		var w: Vector3 = where(i, tick)
		var ground: Vector2 = Vector2(w.x, w.y) * px_per_m
		var spin: float = float(mini(age, FLIGHT_TICKS)) * 0.35 + float(i)
		var kind: int = 3 if i % 2 == 0 else 0
		var art: Texture2D = KronkArt.tex(StringName("scrap_%d" % kind))
		if flying or art == null:
			ci.draw_circle(ground, 0.5 * px_per_m, Color(ink, 0.22 * tint(age).a))
			var at: Vector2 = ground + Vector2(0.0, -w.z * px_per_m)
			KronkScrap.piece(ci, at, 0.62 * px_per_m, spin, kind, Color(ink, tint(age).a))
			continue
		var width: float = 0.62 * px_per_m * 2.6
		var size: Vector2 = Vector2(width, width * art.get_size().y / art.get_size().x)
		var flat: Transform2D = Transform2D(0.0, Vector2(1.0, FLAT), 0.0, ground)
		ci.draw_set_transform_matrix(flat * Transform2D(spin, Vector2.ZERO))
		ci.draw_texture_rect(art, Rect2(-size * 0.5, size), false, tint(age))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The colour a plate `age` ticks old is drawn in: as painted in flight, then flat in the floor's
## dust once it lies, fading out over the last fifth of LIE_TICKS.
static func tint(age: int) -> Color:
	var settle: float = clampf(float(age - FLIGHT_TICKS) / float(SETTLE_TICKS), 0.0, 1.0)
	var c: Color = Color.WHITE.lerp(DUST, settle)
	c.a = 1.0 - smoothstep(0.8, 1.0, float(age) / float(LIE_TICKS))
	return c
