class_name ServoFurrow
extends RefCounted
## n45 servo-slam (render only): the pads of Servo's spin scrape the floor. Each tick of a pad on it
## throws dust and a streak of grit out behind the pad to where the spin hits; here and there it
## digs in and leaves a short gouge (the first form tore furrows all the way: a closed circle on
## the floor). Under the fighters, from the first tick that bites on. Metres on the floor x `px`.

## The ticks the dust and grit are in the air behind a pad.
const WAKE_TICKS: int = 13
const STAY: int = 40
const GONE: int = 80
## The floor round him in parts, and the share of them a pad digs into.
const PARTS: int = 15
const DIGS: float = 0.36


## One tick of a spinning pad on the floor.
class Mark:
	extends RefCounted
	var from: Vector2  # his middle
	var at: Vector2
	var side: float
	var reach: float
	var tick: int


var marks: Array[Mark] = []
var _pal: PaletteTokens = PaletteTokens.shared()


func scrape(from: Vector2, at: Vector2, side: float, reach: float, tick: int) -> void:
	for i: int in range(maxi(marks.size() - 2, 0), marks.size()):
		if marks[i].tick == tick and marks[i].side == side:
			return  # the same tick drawn again (a hit holds the picture)
	var m: Mark = Mark.new()
	m.from = from
	m.at = at
	m.side = side
	m.reach = reach
	m.tick = tick
	marks.append(m)


func age(tick: int) -> void:
	while not marks.is_empty() and tick - marks[0].tick > GONE:
		marks.remove_at(0)


## `per_m`: what a metre of height is on the canvas (metres; zero straight down).
func draw(c: CanvasItem, px: float, per_m: Vector2, tick: int) -> void:
	for i: int in marks.size():
		_furrow(c, i, px, tick)
	for m: Mark in marks:
		_wake(c, m, px, per_m, tick - m.tick)


## A pad digs in on this bearing: gouges lie apart, each at its own distance.
static func digs(m: Mark) -> int:
	var part: int = int(fposmod(m.from.angle_to_point(m.at), TAU) / TAU * PARTS)
	return part if ServoBreak.odd(m.from, part + 900) < DIGS else -1


## The torn floor between this tick of a pad and its last.
func _furrow(c: CanvasItem, i: int, px: float, tick: int) -> void:
	var m: Mark = marks[i]
	var last: Mark = marks[i - 2] if i >= 2 else null
	if last == null or last.side != m.side or m.tick - last.tick > 2:
		return
	var part: int = digs(m)
	if part < 0 or digs(last) != part:
		return
	var fade: float = 1.0 - smoothstep(float(STAY), float(GONE), float(tick - m.tick))
	var ink: Color = Color(_pal.color(&"ink"), 0.75 * fade)
	for j: int in 2:
		var off: float = 0.9 * (ServoBreak.odd(m.from, part * 2 + j + 920) - 0.6)
		var a: Vector2 = last.at + m.from.direction_to(last.at) * off
		var b: Vector2 = m.at + m.from.direction_to(m.at) * off
		c.draw_line(a * px, b * px, ink, lerpf(5.0, 12.0, ServoBreak.odd(m.at, j + 8)))


## How far out of his middle the wake of a mark is thrown, `gone` ticks on (m).
static func wake_m(m: Mark, gone: int) -> float:
	var out: float = m.from.distance_to(m.at)
	var u: float = clampf(float(gone + 3) / float(WAKE_TICKS), 0.0, 1.0)
	return lerpf(out, m.reach * lerpf(0.92, 1.02, ServoBreak.odd(m.at, 12)), u)


func _wake(c: CanvasItem, m: Mark, px: float, per_m: Vector2, gone: int) -> void:
	if gone >= WAKE_TICKS:
		return
	var u: float = float(gone) / float(WAKE_TICKS)
	var way: Vector2 = m.from.direction_to(m.at)
	var far: float = wake_m(m, gone)
	var r: float = lerpf(0.22, 0.4, ServoBreak.odd(m.at, 14)) * (1.0 + 0.6 * u)
	var puff: Vector2 = m.from + way * (far - r) + per_m * (0.15 + 0.7 * u)
	c.draw_circle(puff * px, r * px, Color(_pal.color(&"paper"), 0.6 * (1.0 - u)))
	var tip: Vector2 = m.from + way * far + per_m * 0.5 * sin(PI * u)
	var tail: Vector2 = tip - way.rotated(0.7) * lerpf(0.3, 0.8, ServoBreak.odd(m.at, 16))
	c.draw_line(tail * px, tip * px, Color(_pal.color(&"ink"), 1.0 - u), 8.0)
	c.draw_line(tail * px, tip * px, Color(ServoBreak.EDGE, 1.0 - u), 4.0)
