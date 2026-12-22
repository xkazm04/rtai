class_name SquadMemory
extends RefCounted
## n43 hunters (`--hunters-n43`, also under `--n43=on`; null when off): the squad knows only what
## it saw or heard. Every squad brain reads Rivet through `EnemyPit.rivet_pos`; this object is the
## one gate in front of it. `begin` keeps his true position to itself and shows the squad's
## orders what the squad knows; `show` does the same for one member's step; `restore` puts the
## truth back for the views and the next tick. So a member without a line cannot read where he
## is, whichever file its brain lives in (tests/unit/test_squad_memory.gd moves an unseen Rivet
## and compares every body).
##   A member that sees him     his true position (SquadEyes: the props as they are)
##   A mate sees him            the mate's last radio report (RADIO_TICKS apart)
##   Nobody sees him            the spot this member searches (SquadSearch), round the last place
##                              he was seen or heard (SquadEars)

enum How { NONE, SEEN, HEARD, GUESS }

const FLAG: String = "--hunters-n43"
## A radio report's age at most: a mate's call, not a camera.
const RADIO_TICKS: int = 30
## Nobody saw him for this long: the squad has lost him and spreads out to search.
const LOST_TICKS: int = 45
## The pace the squad assumes while it cannot see him (leads and the ring's stand-still read it).
const GUESS_MPS: float = 2.0

var eyes: SquadEyes = SquadEyes.new()
var ears: SquadEars = SquadEars.new()
var search: SquadSearch = SquadSearch.new()
var shout: SquadShout = SquadShout.new()
## The last place he was seen or heard, how the squad knows it, and the tick it learned that.
var spot: Vector2 = Vector2.INF
var how: How = How.NONE
var learned: int = -1
var heading: Vector2 = Vector2.ZERO
## Ticks since any member had a line to him.
var blind: int = 0
## Counts for the gauge and a report: times lost, times heard while lost, times found.
var losses: int = 0
var heard: int = 0
var finds: int = 0
## The tick he was last found again after a loss, and who found him (views and sound).
var found_tick: int = -1000
var finder: int = -1
var _radio: Vector2 = Vector2.INF
var _radio_tick: int = -1000
var _truth: Vector2 = Vector2.INF
var _truth_vel: Vector2 = Vector2.ZERO


static func shipped() -> SquadMemory:
	return SquadMemory.new() if LaunchArgs.on(FLAG) else null


## The memory of `pit`'s squad, or null (flag off, no tactics layer).
static func of(pit: EnemyPit) -> SquadMemory:
	return pit.tactics.memory if pit.tactics != null else null


## Where Rivet is for a brain that used to read `arena.rivet.pos` itself: the member's own view
## during its step, his true position with the flag off.
static func target(arena: CombatArena) -> Vector2:
	var pit: EnemyPit = arena.squad_ai.pit if arena.squad_ai != null else null
	return pit.rivet_pos if pit != null and of(pit) != null else arena.rivet.pos


## ArenaSquad.assign's two hooks: nothing with the flag off.
static func begin_for(arena: CombatArena, map: GuardRouteMap) -> void:
	if arena.squad_ai.pit.tactics != null:
		arena.squad_ai.pit.tactics.aside.note(arena.squad_ai.pit)
	var knows: SquadMemory = of(arena.squad_ai.pit)
	if knows != null:
		knows.begin(arena, arena.squad_ai.pit, map)


static func end_for(pit: EnemyPit) -> void:
	if of(pit) != null:
		of(pit).restore(pit)


## Once per tick after RivetTrack.feed: learn from the members' eyes (their last step) and ears,
## then show the squad's orders what it knows.
func begin(arena: CombatArena, pit: EnemyPit, map: GuardRouteMap) -> void:
	_truth = pit.rivet_pos
	_truth_vel = pit.rivet_vel
	eyes.look(arena.walls, map)
	if pit.agents.is_empty():
		forget()
		return
	if not spot.is_finite():
		_learn(_truth, How.NONE, pit.tick)  # the dispatcher sent them to where he was
		_radio = _truth
	var witness: EnemyAgent = _witness(pit)
	var noise: SquadEars.Report = ears.listen(arena, pit, _truth, blind)
	if witness != null:
		_saw(witness, pit)
	else:
		_missed(noise, pit, map)
	_view(pit, spot if witness == null else _truth, witness != null)


## What member `e` knows, for its own step.
func show(e: EnemyAgent, pit: EnemyPit) -> void:
	if eyes.notices(e, _truth):
		_view(pit, _truth, true)
	elif blind == 0:
		_view(pit, _radio, false)
	else:
		_view(pit, search.spot_of(e, spot, heading) if lost() else spot, false)


func restore(pit: EnemyPit) -> void:
	pit.rivet_pos = _truth
	pit.rivet_vel = _truth_vel


func lost() -> bool:
	return blind > LOST_TICKS


func _view(pit: EnemyPit, at: Vector2, true_pace: bool) -> void:
	pit.rivet_pos = at
	pit.rivet_vel = _truth_vel if true_pace else heading * GUESS_MPS


## Everything it knew is stale: it starts again as with a new squad.
func forget() -> void:
	spot = Vector2.INF
	how = How.NONE
	blind = 0
	heading = Vector2.ZERO
	search.clear()


## The nearest member with a line (its eyes give the report), or null.
func _witness(pit: EnemyPit) -> EnemyAgent:
	var best: EnemyAgent = null
	for e: EnemyAgent in pit.agents:
		if not e.alive() or not eyes.notices(e, _truth):
			continue
		if best == null or e.pos.distance_to(_truth) < best.pos.distance_to(_truth):
			best = e
	return best


func _saw(witness: EnemyAgent, pit: EnemyPit) -> void:
	if lost():
		finds += 1
		finder = witness.id
		found_tick = pit.tick
	if blind > 0:
		search.clear()
		_radio_tick = -1000
	blind = 0
	if not _truth.is_equal_approx(spot):
		heading = spot.direction_to(_truth)
	_learn(_truth, How.SEEN, pit.tick)
	search.eye = witness.pos
	if pit.tick - _radio_tick >= RADIO_TICKS:
		_radio = _truth
		_radio_tick = pit.tick


func _missed(noise: SquadEars.Report, pit: EnemyPit, map: GuardRouteMap) -> void:
	blind += 1
	if noise != null:
		if lost():
			heard += 1
		if noise.at.distance_to(spot) > SquadSearch.CLEAR_M:
			heading = spot.direction_to(noise.at)
		_learn(noise.at, How.GUESS if noise.guess else How.HEARD, pit.tick)
		search.clear()
	losses += int(blind == LOST_TICKS + 1)
	if lost():
		search.plan(pit, map, spot, heading)


func _learn(at: Vector2, source: How, tick: int) -> void:
	spot = at
	how = source
	learned = tick


## The arena's replay state: nothing with the flag off.
static func write(arena: CombatArena, out: StreamPeerBuffer) -> void:
	var knows: SquadMemory = of(arena.squad_ai.pit) if arena.squad_ai != null else null
	if knows != null:
		knows.write_state(out)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(blind)
	out.put_32(how)
	if spot.is_finite():
		out.put_float(spot.x)
		out.put_float(spot.y)
	search.write_state(out)
