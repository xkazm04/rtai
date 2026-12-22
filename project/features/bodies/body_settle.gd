class_name BodySettle
extends RefCounted
## --hunt-n43: where a pushed body comes to rest (found by tools/fuzz). Without it a body is moved
## first and taken out of the walls after, by the shortest way: a man run down against the yard
## wall, or thrown by a ghost, came out on its far side. Here the way from where he stood is walked
## in short steps, each taken out of the walls, so he stops at the near face. And a tackle's
## knockback, which the body table calls a slide, is slid over SLIDE_TICKS and not jumped in one.

const FLAG: String = "--hunt-n43"
## Shorter than a body's radius, so no step can put its centre past a wall's middle.
const STEP_M: float = 0.3
const SLIDE_TICKS: int = 10


class Slide:
	var left: Vector2
	var ticks: int


## Where every live hostile stood when the tick began, by id.
var _from: Dictionary[int, Vector2] = {}
var _slides: Dictionary[int, Slide] = {}


## null with the flag off: nothing is built, stepped or hashed.
static func make() -> BodySettle:
	return BodySettle.new() if LaunchArgs.on(FLAG) else null


func begin(hostiles: Array[Fighter]) -> void:
	_from.clear()
	for h: Fighter in hostiles:
		if h.alive():
			_from[h.id] = h.pos


## `h` out of the walls, on the side it came from. A boss keeps his own rules (he leaps).
func place(h: Fighter, walls: ArenaWalls) -> Vector2:
	var from: Vector2 = _from.get(h.id, h.pos)
	var steps: int = ceili(from.distance_to(h.pos) / STEP_M)
	if steps < 2 or h.brain_owned:
		return walls.push_out(h.pos, h.radius_m)
	var at: Vector2 = from
	var stride: Vector2 = (h.pos - from) / steps
	for i: int in steps:
		at = walls.push_out(at + stride, h.radius_m)
	return at


## A tackle throws `h` along `by`; a second tackle on the way starts the slide again.
func throw(h: Fighter, by: Vector2) -> void:
	var thrown: Slide = Slide.new()
	thrown.left = by
	thrown.ticks = SLIDE_TICKS
	_slides[h.id] = thrown


## One tick of every slide, fastest first and easing out.
func slide(hostiles: Array[Fighter]) -> void:
	if _slides.is_empty():
		return
	for h: Fighter in hostiles:
		var s: Slide = _slides.get(h.id)
		if s == null:
			continue
		var by: Vector2 = s.left * (2.0 / (s.ticks + 1))
		h.pos += by
		s.left -= by
		s.ticks -= 1
		if s.ticks == 0 or not h.alive():
			@warning_ignore("return_value_discarded")
			_slides.erase(h.id)


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _slides:
		out.put_32(id)
		out.put_32(_slides[id].ticks)
		out.put_float(_slides[id].left.x)
		out.put_float(_slides[id].left.y)
