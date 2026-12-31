class_name SurvivalWalkIn
extends SquadWalkIn
## n45 survival-look: the picture that stops at the yard's edge (SurvivalCamera) shows ground that
## a picture with Rivet in its middle did not, so an arrival is put outside of this one as well:
## above or below it, and he walks in from there. The sim reckons with its own `picture`, never
## with the window: a smaller window shows a part of the same ground.

const PPM: float = 32.0

var _yard: Rect2
var _camera: SurvivalCamera = SurvivalCamera.new()


func _init(yard: Rect2) -> void:
	_yard = yard


## Where the camera looks (m) for this run's picture while Rivet stands at `rivet`.
func eye(rivet: Vector2) -> Vector2:
	return _camera.centre(rivet, _yard, picture * 2.0 * PPM, PPM, 1.0)


func enter(
	foe: Fighter, asked: Vector2, arena: CombatArena, free: Callable, of_block: bool = false
) -> void:
	super.enter(foe, asked, arena, free, of_block)
	var from: Vector2 = eye(arena.rivet.pos)
	if outside(foe.pos, from):
		return
	foe.pos = _beyond(foe, from, arena, free)
	foe.facing = foe.pos.direction_to(arena.rivet.pos)


## The nearest free place outside the picture; the nearest spot at all when a mate stands on each.
func _beyond(foe: Fighter, from: Vector2, arena: CombatArena, free: Callable) -> Vector2:
	var ground: Rect2 = arena.squad_ai.pit.bounds
	var nearest: Vector2 = spot(foe.pos, from, ground)
	var out: Vector2 = foe.pos.direction_to(nearest)  # along one axis, as SquadWalkIn.spot goes
	var edge: Vector2 = reach() + Vector2.ONE * SLACK_M
	for at: Vector2 in SquadWalkInBerths.places(out, edge, foe.pos, from, ground):
		var found: Vector2 = free.call(at)
		if found.distance_to(at) < SLACK_M and SquadWalkInBerths.alone(at, foe, arena):
			return at
	return free.call(nearest)
