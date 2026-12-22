class_name RouteLiveWave
extends GauntletLiveWave
## A route block's wave: the goal opens the door to each group, and closes it for good.

## Arrivals come in this far from Rivet, out of the picture, on the side with more road.
const ENTRY_M: float = 22.5
const ROW_M: float = 1.4
const KERB_M: float = 1.4
## The guns stand this far inside the far seam; the caller behind them.
const GUN_IN_M: float = 7.0
const GUN_SIDE_M: float = 2.6
const POST_IN_M: float = 1.8
## A caller stands this close behind the cover he hides in.
const HIDE_M: float = 0.9
## A caller stops about this far from Rivet: back from the fight, in the picture.
const REACH_M: float = 13.0
## Two of the first group stay with him, a step nearer the fight.
const GUARDS: int = 2
const GUARD_AT: Vector2 = Vector2(-2.0, 1.3)

var goal: RouteGoal
var _size: int
var _first: int
var _came: Array[StringName] = []


func _init(roster: Array[StringName], slots: int, p_goal: RouteGoal) -> void:
	super._init(roster, slots)
	goal = p_goal
	_size = roster.size()
	_first = goal.first_group(_size)
	if goal.block.goal.id == RouteGoal.CALLER:  # he comes in with the second group
		_first = mini(_first, _size - 1)
		var caller: StringName = _roster[0]
		_roster.remove_at(0)
		@warning_ignore("return_value_discarded")
		_roster.insert(_first, caller)


func spawn(
	stage: ArenaStage, block: GauntletSegment, slots: int, tick: int, run: GauntletRun
) -> int:
	var open: int = mini(slots, goal.release(self, tick))
	while goal.endless() and super.remaining() < open:
		_roster.append(_roster[_roster.size() % _size])
	var count: int = super.spawn(stage, block, open, tick, run) if open > 0 else 0
	if count > 0 and goal.block.goal.id == RouteGoal.CALLER and goal.marks_left() > 0:
		RouteOrders.of(stage.arena).call_out(goal.marked[0].pos)
	return count


## More are always on the way to a held block.
func remaining() -> int:
	return maxi(goal.block.goal.group, super.remaining()) if goal.endless() else super.remaining()


## A held block is never empty before its time.
func cleared() -> bool:
	return not goal.endless() and super.cleared()


## The goal is met: whoever is still on the way stays away, the living run.
func break_off(stage: ArenaStage, tick: int) -> void:
	_roster = _roster.slice(0, members.size())
	var orders: RouteOrders = RouteOrders.of(stage.arena)
	for foe: Fighter in members:
		if RouteOrders.can_run(stage.arena.squad_ai, foe):
			orders.break_off(foe, tick, stage.arena.rivet.pos.x, stage.arena.squad_ai.pit.bounds)


## Drops the members that have run off the street; they were never beaten and pay nothing.
func sweep(gone: Array[Fighter]) -> void:
	for foe: Fighter in gone:
		var at: int = members.find(foe)
		if at >= 0:
			members.remove_at(at)
			_roster.remove_at(at)
			goal.ran_off += 1


func _foe(stage: ArenaStage, block: GauntletSegment, i: int, at: Vector2) -> Fighter:
	if goal.block.boss:
		return super._foe(stage, block, i, at)
	if goal.block.goal.id == RouteGoal.CALLER and i >= _first and i <= _first + GUARDS:
		return _caller(stage, block, i)
	var post: Vector2 = _post(block, i)
	if post.is_finite():
		at = post
	elif i >= _first or (goal.block.crowd.both_ends and i % 2 == 1):
		at = _entry(stage, i)
	var foe: Fighter = super._foe(stage, block, i, at)
	if post.is_finite():
		foe.pos = stage.walls.push_out(post, foe.radius_m)
		_mark(stage, foe)
	elif at != block.spawns[i % block.spawns.size()]:
		_hurry(stage, foe)
	return foe


## The caller and his two walk in from out of the picture, to the end of the block they came by.
func _caller(stage: ArenaStage, block: GauntletSegment, i: int) -> Fighter:
	var n: int = i - _first
	var at: Vector2 = _entry(stage, 0)
	var east: bool = at.x > stage.arena.rivet.pos.x
	var rivet_x: float = stage.arena.rivet.pos.x
	var post: Vector2 = Vector2(maxf(block.start_x + POST_IN_M, rivet_x - REACH_M), 0.0)
	if east:
		post = _hideout(block, rivet_x)
	if n > 0:
		var side: float = 1.0 if n == 1 else -1.0
		post += GUARD_AT * Vector2(1.0 if east else -1.0, side)
	var foe: Fighter = super._foe(stage, block, i, at + Vector2(0.0, ROW_M * n))
	RouteOrders.of(stage.arena).posts[foe.id] = stage.walls.push_out(post, foe.radius_m)
	if n == 0:
		_mark(stage, foe)
	return foe


func _mark(stage: ArenaStage, foe: Fighter) -> void:
	goal.marked.append(foe)
	RouteOrders.of(stage.arena).wanted.append(foe.id)


func _post(block: GauntletSegment, i: int) -> Vector2:
	if i < goal.block.goal.guns:
		return Vector2(block.end_x() - GUN_IN_M, GUN_SIDE_M * (1.0 if i % 2 == 0 else -1.0))
	return Vector2.INF


## Behind the tall cover nearest to REACH_M past Rivet: near enough to be fetched, and a shot from
## where Rivet comes in does not find him. An open block leaves him standing that far off.
static func _hideout(block: GauntletSegment, rivet_x: float) -> Vector2:
	var want: float = clampf(
		rivet_x + REACH_M, block.start_x + POST_IN_M, block.end_x() - POST_IN_M
	)
	var out: Vector2 = Vector2(want, 0.0)
	var best: float = REACH_M * 0.6
	for prop: ArenaStation.Prop in block.station.props:
		var tall: bool = prop.kind == "cover_high" or prop.kind == "wall_high"
		var off: float = absf(prop.at.x - want)
		if not tall or prop.size.x >= block.length_m or off > best:
			continue
		best = off
		out = Vector2(prop.at.x + prop.size.x * 0.5 + HIDE_M, prop.at.y)
	return out


## Out of the picture along the two kerbs. The street behind Rivet is always long enough when
## the road ahead is not: the window keeps the block he came from.
func _entry(stage: ArenaStage, i: int) -> Vector2:
	var bounds: Rect2 = stage.arena.squad_ai.pit.bounds
	var x: float = stage.arena.rivet.pos.x
	var ahead: float = bounds.end.x - x
	var behind: float = x - bounds.position.x
	var east: bool = ahead > ENTRY_M and (i % 2 == 0 or behind < ENTRY_M)
	if not east and behind < ENTRY_M:
		east = ahead > behind
	@warning_ignore("integer_division")
	var back: float = ENTRY_M + ROW_M * (i / 2 % 3)
	var y: float = bounds.position.y + KERB_M if i % 4 < 2 else bounds.end.y - KERB_M
	var to: float = x + back if east else x - back
	return Vector2(clampf(to, bounds.position.x, bounds.end.x), y)


## A late arrival runs in like the squad's own flankers (SquadEntry) until it is close.
static func _hurry(stage: ArenaStage, foe: Fighter) -> void:
	foe.facing = foe.pos.direction_to(stage.arena.rivet.pos)
	var tactics: SquadTactics = stage.arena.squad_ai.pit.tactics
	if tactics != null:
		tactics.entry.inbound[foe.id] = true


func finish(stage: ArenaStage, pilot: GauntletPilot, tick: int, was_cleared: bool) -> void:
	super.finish(stage, pilot, tick, was_cleared)
	row["route"] = goal.to_row(start_tick)
