class_name YieldHands
extends InputSource
## n45 car-manners (dev): the stick of yield_probe. `stand`: on his mark in the lane, back to it
## when a car threw him off; `cross`: over the road from kerb to kerb and back at a walk, PAUSE_S
## at each; `run`: a sprint up and down the lane; `fight`: `stand` until the police are on him,
## then the gauntlet's average test player has the stick.

const PAUSE_S: float = 1.5
const SIDE_M: float = 6.5
const RUN_M: float = 24.0
const NEAR_M: float = 0.6

var take: String = "stand"
var mark: Vector2
var _stage: RoamStage
var _fight: RoamTakeInput
var _goal: int = 0
var _hold: int = 0


func _init(p_stage: RoamStage, p_mark: Vector2, p_take: String) -> void:
	_stage = p_stage
	mark = p_mark
	take = p_take
	_fight = RoamTakeInput.new(_stage, _stage.pilot.actions, &"average", false)
	_fight.take = "none"


func sample(tick: int) -> TickInput:
	if take == "fight" and _stage.pocket.open:
		return _fight.sample(tick)
	var goal: Vector2 = mark
	if take == "cross":
		var kerb: float = mark.y - CitySimState.LANE_OFF[0]  # the road's middle line
		goal = Vector2(mark.x, kerb + (SIDE_M if _goal == 0 else -SIDE_M))
	elif take == "run":
		goal = mark + Vector2(RUN_M if _goal == 0 else -RUN_M, 0.0)
	var way: Vector2 = goal - _stage.arena.rivet.pos
	if way.length() < NEAR_M:
		_hold += 1
		if take == "run" or _hold >= roundi(PAUSE_S * SimClock.TICK_RATE):
			_goal = 1 - _goal
			_hold = 0
		return TickInput.new()
	var stick: Vector2 = way.normalized() * TickInput.AXIS_MAX
	var held: int = 1 << _stage.pilot.actions.bit(&"sprint") if take == "run" else 0
	return TickInput.new(held, roundi(stick.x), roundi(stick.y))
