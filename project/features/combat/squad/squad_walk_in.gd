class_name SquadWalkIn
extends RefCounted
## n45 (--walk-in-n45): nobody of a wave is suddenly there. A spot a mode picks for an arrival is
## kept when it lies outside the picture; otherwise he comes from the nearest spot of the ground
## that does: up or down the street, any edge of a yard. He makes up the way at SquadEntry's run,
## until he stands as near as he would have appeared (or his gun reaches, whichever is nearer).
##
## The sim never asks the window. `picture` is an input of the run: WalkInPicture reports a window
## wider than 16:9 through the ChoiceTape, so a tape replays with the picture it was played in.

const FLAG: String = "--walk-in-n45"
const CHOICE: StringName = &"picture"
## Half the picture in metres at 32 px/m: the 1280 x 800 canvas expands to 1422 x 800 in a 16:9
## window (22.2 m), and a boss tilts the camera to 55 degrees (15.3 m of ground up the screen).
const PICTURE_M: Vector2 = Vector2(22.5, 15.5)
## A body's width, and its height drawn up the screen.
const MARGIN_M: Vector2 = Vector2(0.9, 1.3)
## A prop at the chosen spot can push him back into the picture: this many steps farther out.
const TRIES: int = 6
const STEP_M: float = 0.7
## A spot is set this much past the edge, so that rounding never leaves it inside.
const SLACK_M: float = 0.01

var picture: Vector2 = PICTURE_M
## Where the drawn street ends past the block's seam (INF: nothing there). Only a window too wide
## for the block needs it.
var far_x: float = INF
var berths: SquadWalkInBerths = SquadWalkInBerths.new()


## null with the flag off: every hook is `if walk_in != null`.
static func shipped() -> SquadWalkIn:
	return SquadWalkIn.new() if LaunchArgs.on(FLAG) else null


## A picture's half size as one recorded number (half metres; never under the 16:9 one).
static func packed(half_m: Vector2) -> int:
	var half: Vector2 = half_m.max(PICTURE_M)
	return ceili(half.x * 2.0) * 1000 + ceili(half.y * 2.0)


## The ChoiceTape's handler; false (not recorded) when it says nothing new.
func set_picture(value: int) -> bool:
	@warning_ignore("integer_division")
	var half: Vector2 = Vector2(value / 1000, value % 1000) * 0.5
	if value <= 0 or half == picture:
		return false
	picture = half
	return true


## How far from Rivet, across and up the screen, nothing of a man is in the picture.
func reach() -> Vector2:
	return picture + MARGIN_M


func outside(at: Vector2, rivet: Vector2) -> bool:
	var off: Vector2 = (at - rivet).abs()
	return off.x >= reach().x or off.y >= reach().y


## `at`, or the nearest spot to it outside the picture and inside `ground`. Ground that has none
## (a window longer than the yard) gives the spot farthest from Rivet.
func spot(at: Vector2, rivet: Vector2, ground: Rect2) -> Vector2:
	if outside(at, rivet):
		return at
	var best: Vector2 = Vector2.INF
	var edge: Vector2 = reach() + Vector2.ONE * SLACK_M
	for to: Vector2 in [
		Vector2(rivet.x + edge.x, at.y),
		Vector2(rivet.x - edge.x, at.y),
		Vector2(at.x, rivet.y + edge.y),
		Vector2(at.x, rivet.y - edge.y),
	]:
		if to != to.clamp(ground.position, ground.end):
			continue
		if not best.is_finite() or at.distance_to(to) < at.distance_to(best) - 0.001:
			best = to
	if best.is_finite():
		return best
	var low: bool = rivet.x - ground.position.x < ground.end.x - rivet.x
	return Vector2(ground.end.x if low else ground.position.x, at.y)


## Puts a man who has just joined where he comes from. `free` finds the open ground at a spot
## (Vector2 -> Vector2); `asked` is the spot his mode picked, nothing pushed yet. `of_block`: it is
## one of the few points every man of a block shares, so he may as well come from the other end.
func enter(
	foe: Fighter, asked: Vector2, arena: CombatArena, free: Callable, of_block: bool = false
) -> void:
	var pit: EnemyPit = arena.squad_ai.pit
	var rivet: Vector2 = arena.rivet.pos
	var alone: bool = SquadWalkInBerths.alone(foe.pos, foe, arena)
	if not of_block and alone and outside(foe.pos, rivet):
		return
	var ground: Rect2 = pit.bounds
	var out: Vector2 = _way(foe, asked, arena, of_block)
	var found: Vector2 = _berth(foe, out, arena, ground, free)
	if not found.is_finite() and is_finite(far_x) and pit.tactics != null:
		ground.end.x = maxf(ground.end.x, far_x - foe.radius_m)
		found = _berth(foe, out, arena, ground, free)
	if not found.is_finite():
		found = _anywhere(foe, rivet, ground, free)
	foe.pos = found
	foe.facing = foe.pos.direction_to(rivet)
	if pit.tactics != null:
		var stop: float = minf(asked.distance_to(rivet), _gun_m(arena, foe))
		pit.tactics.entry.send(foe, stop, arena.squad_ai)


## The side of the picture he comes in over: the nearest to the spot his mode picked, or, for a
## street wave, the other end of the street in turn.
func _way(foe: Fighter, asked: Vector2, arena: CombatArena, of_block: bool) -> Vector2:
	var pit: EnemyPit = arena.squad_ai.pit
	var rivet: Vector2 = arena.rivet.pos
	berths.back_m = 0.0
	var off: Vector2 = spot(foe.pos, rivet, pit.bounds) - rivet
	if SquadApproach.street(pit):
		off = Vector2(asked.x - rivet.x if of_block else off.x, 0.0)
	var share: Vector2 = off / reach()
	var across: bool = absf(share.x) >= absf(share.y)
	var out: Vector2 = Vector2(signf(off.x), 0) if across else Vector2(0, signf(off.y))
	if out == Vector2.ZERO:
		out = Vector2.RIGHT
	if not of_block or not SquadApproach.street(pit):
		return out
	var behind: Vector2 = rivet - out * (reach().x + SquadWalkInBerths.ROW_M)
	var open: bool = pit.bounds.has_point(Vector2(behind.x, pit.bounds.get_center().y))
	return berths.way(out, foe, arena.squad_ai, open)


## The first place on that side with nobody near it; INF when there is none.
func _berth(
	foe: Fighter, out: Vector2, arena: CombatArena, ground: Rect2, free: Callable
) -> Vector2:
	var rivet: Vector2 = arena.rivet.pos
	var edge: Vector2 = reach() + Vector2.ONE * SLACK_M
	for back: float in [berths.back_m, 0.0]:
		var from: Vector2 = edge + Vector2.ONE * back
		for at: Vector2 in SquadWalkInBerths.places(out, from, foe.pos, rivet, ground):
			# A place he is pushed out of is a prop's: the gap beside it may have no way out.
			var found: Vector2 = free.call(at)
			if found.distance_to(at) < SLACK_M and SquadWalkInBerths.alone(at, foe, arena):
				return at
	return Vector2.INF


## The nearest ground outside the picture, mates or not.
func _anywhere(foe: Fighter, rivet: Vector2, ground: Rect2, free: Callable) -> Vector2:
	var at: Vector2 = spot(foe.pos, rivet, ground)
	var out: Vector2 = foe.pos.direction_to(at)  # along one axis: `spot` moves him on his own line
	var found: Vector2 = free.call(at)
	for k: int in TRIES:
		if outside(found, rivet):
			break
		at = (at + out * STEP_M).clamp(ground.position, ground.end)
		found = free.call(at)
	return found


static func _gun_m(arena: CombatArena, foe: Fighter) -> float:
	return arena.squad_ai.pit.roster.archetype(foe.archetype).attack_m
