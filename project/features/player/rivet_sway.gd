class_name RivetSway
extends RefCounted
## n39 rivet: his own weight in motion, read from where the sim put him (RivetBeatsView steps
## it; render only). His acceleration leans the figure (RivetBeats.drift), and his boots answer
## the ground (RivetDust): a run that stops hard or reverses skids, a start out of standing
## kicks a puff behind him.

## A step longer than this in one tick is a respawn or a warp, not motion (m).
const WARP_M: float = 1.0
## The skid: he was sprinting (m/s; his walk is 6.75, his sprint 9.3) LOOK ticks ago and has since
## shed BRAKE_MPS of that speed, or goes the other way. The start: from standing to START_MPS
## inside LOOK ticks. Round 3 measured the sim (a staged sprint in the hub): a dead stop sheds
## 0.6 m/s a tick (9.3 to 0 in 15 ticks), a reversal and a sprint start 0.4 a tick, so round
## 2's "all but 35 % in 6 ticks" and "3 m/s in 6" never fired outside the tests. Letting go of
## sprint with the stick held drops 2.55 (to the walk): no skid.
const RUN_MPS: float = 8.0
const BRAKE_MPS: float = 3.0
const START_MPS: float = 2.0
const LOOK: int = 8
const TOP_MPS: float = 9.0
## The dust of a roll's push-off and of its landing (RivetDust strength, 0..1).
const ROLL_OFF: float = 0.5
const ROLL_LAND: float = 0.85

var pos: Vector2 = Vector2.ZERO
var dust: RivetDust = null
## Skids and starts kicked (telemetry and tests).
var skids: int = 0
var starts: int = 0
var _step: Vector2 = Vector2.ZERO
var _past: Array[Vector2] = []
var _kicked: bool = false


## Starts at his spot, with the dust under the figures of `layer`.
func bind(layer: Node, arena: CombatArena, z: int) -> void:
	pos = arena.rivet.pos
	dust = RivetDust.attach(layer, arena, z)


func step(feel: RivetBeats, rivet: Fighter, ticks: int) -> void:
	var step_m: Vector2 = (rivet.pos - pos) / float(ticks)
	pos = rivet.pos
	if step_m.length() > WARP_M:
		step_m = Vector2.ZERO
		_step = Vector2.ZERO
		_past.clear()
	var acc: Vector2 = (step_m - _step) / (SimClock.TICK_DT * SimClock.TICK_DT)
	_step = step_m
	var k: float = ViewMode.shared().ground_k()
	for i: int in ticks:
		feel.drift(Vector2(acc.x, acc.y * k))
		boots(step_m / SimClock.TICK_DT)


## His roll began (a puff behind him) or ended (he lands: dust thrown on along the roll).
func rolled(began: bool, along: Vector2) -> void:
	if dust != null:
		dust.kick(pos, -along if began else along, ROLL_OFF if began else ROLL_LAND)


## One tick of his ground velocity (m/s): a skid or a start kicks dust once.
func boots(vel: Vector2) -> void:
	_past.append(vel)
	if _past.size() <= LOOK:
		return
	var then: Vector2 = _past.pop_front()
	var was: float = then.length()
	var now: float = vel.length()
	var skid: bool = was >= RUN_MPS and (was - now >= BRAKE_MPS or vel.dot(then) < 0.0)
	var start: bool = was <= 0.5 and now >= START_MPS
	if (skid or start) and not _kicked:
		skids += int(skid)
		starts += int(start and not skid)
		if dust != null:
			var strength: float = clampf(was / TOP_MPS, 0.4, 1.0) if skid else 0.6
			dust.kick(pos, then if skid else -vel, strength)
	_kicked = skid or start
