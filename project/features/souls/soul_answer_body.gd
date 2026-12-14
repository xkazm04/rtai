class_name SoulAnswerBody
extends Node2D
## n39 ghosts: the answering soul itself, for a moment. On a soul answer the soul's own deploy
## body (GhostDeployBody, the real rig in its strike pose) stands where the answer lands: Kerf
## past the body he cut, Dent at the end of his shove, Ohm beside Rivet with his arm out,
## Tonnage in front of him. A puppet GhostDeploy carries the pose; the sim never sees it.
## View only; a child of SoulAnswerView.

const SOUL_TICKS: int = 26
const KERF_PAST_M: float = 0.9
const DENT_SHORT_M: float = 0.5
const OHM_SIDE_M: float = 1.0
const TONNAGE_AHEAD_M: float = 1.4
## The body is solid until its last FADE_TICKS, whatever the soul's own life is.
const FADE_TICKS: int = 10

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _body: GhostDeployBody = GhostDeployBody.new()
var _puppet: GhostDeploy = null
var _tick: int = -1
var _seen: int = -1


func _ready() -> void:
	_body.stage = host.stage
	add_child(_body)


func _process(_delta: float) -> void:
	var now: int = host.stage.tick
	if now == _seen:
		return
	var steps: int = clampi(now - _seen, 1, 4)
	_seen = now
	var answer: SoulAnswer = host.stage.pilot.ghosts.answer
	if answer.answer_tick != _tick and answer.answer_tick >= 0:
		_tick = answer.answer_tick
		_puppet = _pose(answer)
	if _puppet == null or now - _tick >= SOUL_TICKS:
		_puppet = null
		_body.dismiss()
		return
	_puppet.ticks_left = hold_ticks(_puppet, SOUL_TICKS - (now - _tick))
	_body.calm = host.reduced_motion
	_body.z_index = RenderLayers.z(&"actors") + GhostFormView.Z_OVER_RIGS
	_body.show_strike(_puppet, now - _puppet.start_tick, steps)


## The puppet's `ticks_left` that makes GhostDeployBody fade it only over the last FADE_TICKS
## (the body fades over a third of the soul's own drop life).
static func hold_ticks(puppet: GhostDeploy, left: int) -> int:
	var life: int = puppet.strike.attacks.deploy[puppet.form].life_ticks
	var fade: int = maxi(2, ceili(life / 3.0))
	return ceili(fade * minf(1.0, float(left) / FADE_TICKS))


## Where the soul stands (m) for an answer from `from` on the body at `to`.
static func stand(form: StringName, from: Vector2, to: Vector2) -> Vector2:
	var dir: Vector2 = from.direction_to(to) if to != from else Vector2.RIGHT
	match form:
		KerfStage.GHOST:
			return to + dir * KERF_PAST_M
		DentStage.GHOST:
			return to - dir * DENT_SHORT_M
		OhmStage.GHOST:
			return from + dir.orthogonal() * OHM_SIDE_M
	if SoulsN40.on() and TonnageAnswerReach.remote(from, to, SoulsN39.shipped().answer_ring_m):
		return to - dir * TONNAGE_AHEAD_M  # n40: his stamp went to the attacker; he stands there
	return from + dir * TONNAGE_AHEAD_M


## The puppet deploy: active, already past its wind-up, struck on the answer's tick.
func _pose(answer: SoulAnswer) -> GhostDeploy:
	var ghosts: GhostPilot = host.stage.pilot.ghosts
	var form: StringName = answer.answer_form
	var row: GhostAttacks.DeployRow = ghosts.deploy.strike.attacks.deploy.get(form)
	if row == null or answer.answer_to.is_empty():
		return null
	var from: Vector2 = answer.answer_from
	var to: Vector2 = answer.answer_to[0]
	var puppet: GhostDeploy = GhostDeploy.new(ghosts.deploy.strike.attacks, ghosts.hauler.form)
	puppet.phase = GhostDeploy.Phase.ACTIVE
	puppet.form = form
	puppet.spot = stand(form, from, to)
	puppet.origin = from
	puppet.facing = puppet.spot.direction_to(to) if puppet.spot != to else from.direction_to(to)
	puppet.start_tick = answer.answer_tick - row.charge_ticks
	puppet.strike.release_tick = answer.answer_tick
	puppet.strike.release_form = form
	return puppet
