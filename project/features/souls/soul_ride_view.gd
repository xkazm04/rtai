class_name SoulRideView
extends Node2D
## n39 ghosts, round 2: the soul that rides with Rivet, seen without a HUD icon. While a soul
## would answer a perfect defence (one rides, and the answer's gap has run out) a small teal
## mote with a short tail circles him at shoulder height; the tick a defence is paid it is
## spent (it flies out along the answer) and it is gone for the gap, then drifts back in over
## BACK_TICKS. So "the souls are listening" is on the body, and its absence says "not yet".
## Teal only. View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)
const ORBIT_M: float = 0.85
const TURN_TICKS: int = 96
const BACK_TICKS: int = 24
const TAIL: int = 7

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _ready_since: int = -1


func _process(_delta: float) -> void:
	var ghosts: GhostPilot = host.stage.pilot.ghosts
	var on: bool = ghosts.answer.enabled and ghosts.answer.listening(ghosts)
	on = on and host.stage.arena.rivet.alive() and ghosts.forms.current() == GhostForms.BASE
	if on and _ready_since < 0:
		_ready_since = host.stage.tick
	elif not on:
		_ready_since = -1
	visible = on
	if on:
		queue_redraw()


## How solid the mote is `since` ticks after the answer became ready again.
static func back_k(since: int) -> float:
	return clampf(float(since) / BACK_TICKS, 0.0, 1.0)


## Where the mote is on `tick` (metres off Rivet's centre): a flat ellipse, seen from above.
static func orbit(tick: int) -> Vector2:
	var a: float = TAU * float(tick % TURN_TICKS) / TURN_TICKS
	return Vector2(cos(a), sin(a) * 0.6) * ORBIT_M


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var tick: int = host.stage.tick
	var k: float = back_k(tick - _ready_since)
	var c: Vector2 = host.stage.arena.rivet.pos * ppm
	var still: bool = host.reduced_motion
	var discs: PackedVector3Array = PackedVector3Array()
	var inks: PackedColorArray = PackedColorArray()
	@warning_ignore_start("return_value_discarded")
	for i: int in TAIL:
		var at: Vector2 = c + orbit(0 if still else tick - i * 2) * ppm * (2.0 - k)
		discs.append(Vector3(at.x, at.y, 4.0 - i * 0.4))
		inks.append(Color(TEAL, 0.8 * k * (1.0 - float(i) / TAIL)))
		if still:
			break
	var head: Vector2 = c + orbit(0 if still else tick) * ppm * (2.0 - k)
	for r: float in [6.5, 4.5, 2.0]:
		discs.append(Vector3(head.x, head.y, r))
	inks.append_array([Color(INK, 0.5 * k), Color(TEAL, k), Color(1.0, 1.0, 1.0, 0.9 * k)])
	@warning_ignore_restore("return_value_discarded")
	FlatDiscs.draw(self, discs, inks)
