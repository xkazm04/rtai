class_name DodgePilot
extends GauntletTestPlayer
## n33 foes (--dodge): Rivet walks at the followed enemy to STAND_M and stands. When its melee
## wind-up is live (Fighter.swing_left > 0, the field the kind cards read) and at most
## REACT_TICKS are left before the strike, Rivet walks perpendicular to its aim for DODGE_TICKS
## at walk speed, then walks back in. No button is ever pressed. Without a target the bot plays.

const STAND_M: float = 1.6
const REACT_TICKS: int = 24
const DODGE_TICKS: int = 30

var target: Vector2 = Vector2.INF
var aim: Vector2 = Vector2.RIGHT
var swing_left: int = 0
var dodges: int = 0
var swings: SwingLog = SwingLog.new()
var dodge_tick: int = -1
var _tick: int = 0
var _dodge_left: int = 0
var _side: Vector2 = Vector2.ZERO


func sample(tick: int) -> TickInput:
	var bot_input: TickInput = super.sample(tick)
	if not target.is_finite() or not _stage.arena.rivet.alive():
		return bot_input if not target.is_finite() else TickInput.new()
	var move: Vector2 = plan(_stage.arena.rivet.pos) * TickInput.AXIS_MAX
	return TickInput.new(0, roundi(move.x), roundi(move.y))


## The unit move for this tick, from Rivet's position and the followed enemy's fields.
func plan(me: Vector2) -> Vector2:
	if _dodge_left == 0 and swing_left > 0 and swing_left <= REACT_TICKS:
		_dodge_left = DODGE_TICKS
		_side = aim.orthogonal().normalized()
		dodges += 1
		dodge_tick = _tick
	if _dodge_left > 0:
		_dodge_left -= 1
		return _side
	var to: Vector2 = target - me
	return to.normalized() if to.length() > STAND_M else Vector2.ZERO


## Called once a tick by the take with the followed enemy (null when none is alive).
func feed(arena: CombatArena, foe: Fighter) -> void:
	target = foe.pos if foe != null else Vector2.INF
	swing_left = foe.swing_left if foe != null else 0
	_tick = arena.tick
	if foe != null:
		var row: String = swings.step(_tick, foe, arena.rivet, dodge_tick)
		if row != "":
			Log.info("swing", row)
	var squad: ArenaSquad = arena.squad_ai
	if foe != null and squad != null and squad.minds.has(foe.id):
		aim = squad.minds[foe.id].agent.aim
