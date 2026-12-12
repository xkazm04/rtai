class_name BossBotDetour
extends RefCounted
## When both of the usual sidesteps hit cover, try rounding it the other way.
## Shared by the three defence measurements. Leaves the buttons and aim alone.

const PIN_TICKS: int = 30
const TURN_TICKS: int = 60
const PROGRESS_M: float = 0.1
const FORWARD: float = 0.25

var _anchor: Vector2 = Vector2.INF
var _still: int = 0
var _left: int = 0
var _side: float = 0.0


func steer(cmd: TickInput, stage: ArenaStage, f: BossFight, style: BossBotStyle) -> void:
	if style.duel == null and style.id != BossBotStyle.PRESS:
		return
	var me: Fighter = stage.arena.rivet
	if not me.alive() or stage.walls == null or not stage.walls.blocks(me.pos, f.body.pos):
		clear()
		return
	round_cover(cmd, me.pos, f.body.pos)


func clear() -> void:
	_anchor = Vector2.INF
	_left = 0
	_still = 0


func round_cover(cmd: TickInput, me: Vector2, target: Vector2) -> void:
	var toward: Vector2 = me.direction_to(target)
	var across: Vector2 = toward.orthogonal()
	if _anchor.distance_to(me) > PROGRESS_M:
		_anchor = me
		_still = 0
	_still += 1
	if _still >= PIN_TICKS:
		_still = 0
		var trying: Vector2 = Vector2(cmd.move_x, cmd.move_y)
		_side = -1.0 if trying.dot(across) >= 0.0 else 1.0
		_left = TURN_TICKS
	if _left <= 0:
		return
	_left -= 1
	var stick: Vector2 = (across * _side + toward * FORWARD).normalized() * TickInput.AXIS_MAX
	cmd.move_x = roundi(stick.x)
	cmd.move_y = roundi(stick.y)
