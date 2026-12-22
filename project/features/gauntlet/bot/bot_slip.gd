class_name BotSlip
extends RefCounted
## n43 hunters: the player who breaks the line. FIGHT_TICKS as the brawler, then for SLIP_TICKS he
## holds his fire and walks (a sprint is heard) to a spot none of them can see, waits a moment and
## walks on to the next such spot, away from the one they lost him at. It is what a player does
## with a squad that can be fooled, and the measure of whether it can be.

const FIGHT_TICKS: int = 270
const SLIP_TICKS: int = 420
const REACH_M: float = 12.0
const SKIN_M: float = 0.45
const THERE_M: float = 0.5
const WAIT_TICKS: int = 45
## A new spot lies at least this far from the last one.
const ON_M: float = 3.5

var slips: int = 0
var _clock: int = 0
var _goal: Vector2 = Vector2.INF
var _last: Vector2 = Vector2.INF
var _held: int = 0


func steer(intent: GauntletBot.Intent, view: BotView) -> void:
	_clock = (_clock + 1) % (FIGHT_TICKS + SLIP_TICKS)
	if _clock < FIGHT_TICKS:
		_goal = Vector2.INF
		_last = Vector2.INF
		return
	slips += int(_clock == FIGHT_TICKS)
	var at: Vector2 = view.player().pos
	if _goal.is_finite() and at.distance_to(_goal) <= THERE_M:
		_held += 1
		if _held > WAIT_TICKS:
			_last = _goal
			_goal = Vector2.INF
	if not _goal.is_finite() or (_clock % 30 == 0 and _seen(view, _goal) > _seen(view, at)):
		_goal = _pick(view, at)
		_held = 0
	intent.attack = &""
	intent.slot = &""
	intent.sprint = false
	intent.move = _step(view, at)


func _step(view: BotView, at: Vector2) -> Vector2:
	if not _goal.is_finite() or at.distance_to(_goal) <= THERE_M:
		return Vector2.ZERO
	var bend: Vector2 = _bend(view, at, _goal)
	return at.direction_to(bend) if bend.is_finite() else Vector2.ZERO


## The reachable spot beside a prop that the fewest of them see; of those the nearest.
func _pick(view: BotView, at: Vector2) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_cost: float = INF
	for box: Rect2 in view.solid_props():
		if box.grow(REACH_M).has_point(at):
			for p: Vector2 in _round(box.grow(view.player().radius + SKIN_M)):
				var far: bool = not _last.is_finite() or p.distance_to(_last) >= ON_M
				if not far or p.distance_to(at) > REACH_M or not _bend(view, at, p).is_finite():
					continue
				var cost: float = _seen(view, p) * 100.0 + p.distance_to(at)
				if cost < best_cost:
					best = p
					best_cost = cost
	return best


static func _round(b: Rect2) -> PackedVector2Array:
	var c: Vector2 = b.get_center()
	return PackedVector2Array(
		[
			Vector2(b.position.x, c.y),
			Vector2(b.end.x, c.y),
			Vector2(c.x, b.position.y),
			Vector2(c.x, b.end.y),
			b.position,
			b.end,
			Vector2(b.end.x, b.position.y),
			Vector2(b.position.x, b.end.y)
		]
	)


static func _seen(view: BotView, p: Vector2) -> int:
	var n: int = 0
	for h: BotView.Hostile in view.hostiles():
		n += int(h.alive and view.clear_line(h.pos, p))
	return n


## Where to walk now for `goal`: straight, or round one prop's corner. INF: no such way.
static func _bend(view: BotView, at: Vector2, goal: Vector2) -> Vector2:
	if view.walk_clear(at, goal):
		return goal
	var best: Vector2 = Vector2.INF
	var best_m: float = INF
	for box: Rect2 in view.solid_props():
		if not BotView.crosses(box, at, goal):
			continue
		var b: Rect2 = box.grow(view.player().radius + SKIN_M)
		for c: Vector2 in [
			b.position, b.end, Vector2(b.end.x, b.position.y), Vector2(b.position.x, b.end.y)
		]:
			var m: float = at.distance_to(c) + c.distance_to(goal)
			if m < best_m and view.walk_clear(at, c) and view.walk_clear(c, goal):
				best = c
				best_m = m
	return best
