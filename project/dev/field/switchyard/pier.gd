class_name YardPier
extends RefCounted
## Each pier describes its outgoing obstacle. Coordinates use the foot contact
## on the upper surface, and +Y points down, as in the camera.

enum Link { HOP, SWING, SPRING, FORK, FINISH }
enum Drive { SOLID, LIFT, GLIDE, PRESS, DRUM }

var id: int
var origin: Vector2
var width: float
var gap: float
var link: Link
var drive: Drive
var to_y: float


func moving() -> bool:
	return drive in [Drive.LIFT, Drive.GLIDE]


func place(tick: int) -> Vector2:
	var beat := tick * .026 + id * 1.63
	match drive:
		Drive.LIFT:
			return origin + Vector2.DOWN * 56. * sin(beat)
		Drive.GLIDE:
			return origin + Vector2.RIGHT * 34. * sin(beat)
	return origin


func has_hook() -> bool:
	return link == Link.SWING or link == Link.FORK


func pin(tick: int) -> Vector2:
	if id == 0:
		return Vector2(663., 248.)
	var travel := 0. if id == 0 else sin(tick * .022 + id * 2.7) * 44.
	return Vector2(origin.x + width + gap * .537 + travel, minf(193., to_y - 211.))


func takeoff() -> float:
	return origin.x + width - 88.


func drum() -> float:
	return origin.x + width - 231.


func pier_arm(tick: int) -> float:
	var stage := phase(tick)
	return smoothstep(44., 54., stage) * (1. - smoothstep(127., 147., stage))


func press() -> float:
	return origin.x + 268.


func lower() -> Vector2:
	return Vector2(origin.x + width + gap * .531, 602.)


func pad() -> Vector2:
	return Vector2(takeoff(), origin.y - (113. if drive == Drive.DRUM else 47.))


## The rotating crates scoop the shoes up to the cap, then back down.
## Past the cap a second landing can still use the ordinary deck.
func surface(tick: int, x: float) -> float:
	var y := place(tick).y
	if drive != Drive.DRUM:
		return y
	var center := origin.x + width - 145.
	var rise := smoothstep(-155., -36., x - center)
	var fall := smoothstep(56., 136., x - center)
	return y - 113. * rise * (1. - fall)


func catcher(f: YardRunner) -> Vector2:
	var hub := lower()
	if f.pogo > 0 and absf(f.last_pad.x - hub.x) < 70.:
		hub.x = lerpf(hub.x, f.last_pad.x, smoothstep(0., 18., f.pogo))
	elif f.latest == id and not f.line.enabled and f.line.block != id and f.floor_id < 0:
		var y := maxf(hub.y - f.p.y, 0.)
		var t := (sqrt(f.v.y * f.v.y + 2. * f.GRAVITY * y) - f.v.y) / f.GRAVITY
		var dx := clampf(f.p.x + t * f.v.x - hub.x, -64., 64.)
		hub.x += dx * smoothstep(-266., -125., f.p.x - hub.x)
	return hub


func phase(tick: int) -> float:
	return fposmod(tick + id * 39., 161.)
