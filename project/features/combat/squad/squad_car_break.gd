class_name SquadCarBreak
extends RefCounted
## A member with his hands on a car loses his footing when it goes. He keeps his
## ordinary speed, attack clock and turn rate. The empty hands are a pose only.

const FLAG: String = "--squad-n41"
const STEP_M: float = 2.8
const RUN_TICKS: int = 48
const CATCH_TICKS: int = 18
const TOUCH_M: float = 0.6
const FREE_M: float = 1.15


class Exit:
	extends RefCounted
	var tick: int
	var post: Rect2
	var paired: bool = false
	var retried: bool = false
	var side: Vector2
	var face: Vector2
	var goal: Vector2 = Vector2.INF
	## Both nearest posts can be at the same end. Save the actual direction
	## of the other officer's hands at release for the split-second glance.
	var release: Vector2
	var peer: Vector2

	func notice(other: Exit) -> void:
		var delta: Vector2 = other.release - release
		if not paired or delta.length_squared() < peer.length_squared():
			peer = delta
		paired = true


## All clocks are pit ticks. Keys are fighter ids, limited to current live members.
var braced: Dictionary[int, int] = {}
var exits: Dictionary[int, Exit] = {}
## A blocked officer can still reach for the roof while his normal orders resume.
var reactions: Dictionary[int, Exit] = {}
var losses: int = 0
var sent: int = 0
var blocked: int = 0


static func enabled() -> bool:
	return LaunchArgs.on(FLAG)


func prune(alive: Dictionary[int, bool], tick: int) -> void:
	for id: int in reactions.keys():
		if not alive.has(id) or tick - reactions[id].tick >= CATCH_TICKS:
			@warning_ignore("return_value_discarded")
			reactions.erase(id)
	for id: int in exits.keys():
		if not alive.has(id) or tick - exits[id].tick >= RUN_TICKS:
			cancel(id)


func cancel(id: int) -> void:
	@warning_ignore("return_value_discarded")
	exits.erase(id)
	@warning_ignore("return_value_discarded")
	reactions.erase(id)


func stand(id: int, tick: int) -> void:
	if not braced.has(id):
		cancel(id)
		braced[id] = tick


func up(id: int) -> void:
	@warning_ignore("return_value_discarded")
	braced.erase(id)


## Drop the route even for members still en route. Only those at the car stumble.
func gone(mind: SquadMind, spot: Vector2, box: Rect2, pit: EnemyPit) -> void:
	mind.forget_route()
	var e: EnemyAgent = mind.agent
	if not braced.has(e.id) or e.pos.distance_to(spot) > TOUCH_M:
		return
	var edge: Vector2 = spot - box.get_center()
	var x_long: bool = box.size.x >= box.size.y
	var side: Vector2 = Vector2.RIGHT if x_long else Vector2.DOWN
	var escape: Exit = Exit.new()
	escape.face = e.pos.direction_to(e.pos.clamp(box.position, box.end))
	escape.side = side if side.dot(edge) >= 0.0 else -side
	escape.tick = pit.tick
	escape.post = box
	escape.release = e.pos
	for mate: Exit in reactions.values():
		if mate.tick == pit.tick and mate.post == box:
			escape.notice(mate)
			mate.notice(escape)
	reactions[e.id] = escape
	exits[e.id] = escape
	losses += 1


## An exit may close before the officer reaches it. Try one clear alternative under
## the original deadline, then return control to the ordinary brain.
func order(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var escape: Exit = exits.get(e.id)
	if escape == null:
		return Vector2.INF
	if not escape.goal.is_finite():
		escape.goal = _open(escape, mind, pit, map)
		if escape.goal.is_finite():
			sent += 1
		else:
			blocked += 1
	elif mind.decision != null and _closed(escape, mind, pit, map):
		mind.decision.note(SquadDecision.Why.BLOCKED, pit.tick, escape.goal)
		escape.goal = Vector2.INF if escape.retried else _open(escape, mind, pit, map)
		escape.retried = true
		blocked += int(not escape.goal.is_finite())
	if (
		not escape.goal.is_finite()
		or e.pos.distance_to(escape.goal) < 0.3
		or not pit.bounds.has_point(escape.goal)
		or not map.clear_line(e.pos, escape.goal)
	):
		if mind.decision != null and not escape.goal.is_finite():
			mind.decision.note(SquadDecision.Why.NO_EXIT, pit.tick, e.pos)
		@warning_ignore("return_value_discarded")
		exits.erase(e.id)
		return Vector2.INF
	if mind.decision != null:
		mind.decision.note(SquadDecision.Why.EXIT, pit.tick, escape.goal)
	mind.motion = EnemyAgent.State.FLANK
	e.state = mind.motion
	e.goal = escape.goal
	return EnemyMotor.arrive(e, escape.goal, e.arch.speed_mps)


func _closed(out: Exit, m: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> bool:
	return (
		m.agent.pos.distance_to(out.goal) >= 0.3
		and (
			not pit.bounds.has_point(out.goal)
			or not map.clear_line(m.agent.pos, out.goal)
			or SquadPosts.occupied(m, pit, out.goal)
		)
	)


## The two long-side spots lead to opposite ends. If a kerb, prop or mate
## occupies the first choice, fan away from the car instead. Never cross it.
func _open(escape: Exit, m: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = m.agent
	var side: Vector2 = escape.side
	var away: Vector2 = -escape.face
	var along: Vector2 = side.orthogonal()
	for dir: Vector2 in [side, side + away, away, side + along, side - along]:
		if dir.dot(escape.face) > 0.0:
			continue
		var goal: Vector2 = e.pos + dir.normalized() * STEP_M
		if not pit.bounds.has_point(goal) or not map.clear_line(e.pos, goal):
			continue
		if goal.distance_to(pit.rivet_pos) >= SquadCars.PAST_M and _free(e.id, goal, pit):
			if not SquadPosts.occupied(m, pit, goal):
				return goal
	return Vector2.INF


func _free(id: int, goal: Vector2, pit: EnemyPit) -> bool:
	for out: Exit in exits.values():
		if out.goal.is_finite() and out.goal.distance_to(goal) < FREE_M:
			return false
	for mate: EnemyAgent in pit.agents:
		if mate.id != id and mate.pos.distance_to(goal) < FREE_M:
			return false
	return true
