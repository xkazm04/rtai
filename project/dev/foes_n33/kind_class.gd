extends RefCounted
## n33 foes: ONE behaviour class per living foe per tick, read after the tick stepped. Priority
## flee > tell > fire > cover > flank > close > back > hold. flee, tell, fire, cover and flank read
## the sim's own state (SquadMind.motion, EnemyAgent.state/shot_tick, Fighter swing/tell/burst,
## FoeTurret.phase, FoeShield.lunge_left); "at the cover spot" is the distance to the agent's goal;
## close / back / hold come from motion (the foe's own step, projected on the line to Rivet).

const CLASSES: PackedStringArray = [
	"flee", "tell", "fire", "cover", "flank", "close", "back", "hold"
]
## Below this the foe is standing (m/s, from its own step this tick).
const MOVE_MPS: float = 0.25
## A COVER plan within this distance of its spot is settled on it (m).
const COVER_AT_M: float = 0.75
## A step whose radial share is under this is sideways (the extra `side` count, not a class).
const SIDE_SHARE: float = 0.38


## True when a shot or strike leaves the foe this tick. A plain melee strike sets no shot_tick:
## its FIRE state is new this tick (FoeAttacks.swing).
static func released(mind: SquadMind, h: Fighter, tick: int, before: EnemyAgent.State) -> bool:
	var e: EnemyAgent = mind.agent
	if e.shot_tick == tick:
		return true
	return (
		_plain(mind)
		and e.melee()
		and e.state == EnemyAgent.State.FIRE
		and before != EnemyAgent.State.FIRE
		and h.alive()
	)


static func flees(mind: SquadMind) -> bool:
	return mind.motion == EnemyAgent.State.PANIC or mind.agent.state == EnemyAgent.State.PANIC


static func tells(mind: SquadMind, h: Fighter) -> bool:
	var e: EnemyAgent = mind.agent
	if mind.turret != null:
		return mind.turret.phase == FoeTurret.Phase.TELL
	if mind.rocket != null:
		return h.tell_left > 0
	if mind.walker != null:
		return e.state == EnemyAgent.State.WINDUP
	if mind.shield != null:
		return h.swing_left > 0
	return h.swing_left > 0 or e.state == EnemyAgent.State.WINDUP


static func fires(mind: SquadMind, h: Fighter, rel: bool) -> bool:
	if rel:
		return true
	if mind.turret != null:
		return mind.turret.phase == FoeTurret.Phase.SWEEP
	if mind.shield != null:
		return mind.shield.lunge_left > 0
	if mind.walker != null or mind.rocket != null:
		return false
	return (
		h.burst_left > 0 or (not mind.agent.melee() and mind.agent.state == EnemyAgent.State.FIRE)
	)


static func covered(mind: SquadMind) -> bool:
	var e: EnemyAgent = mind.agent
	return mind.motion == EnemyAgent.State.COVER and e.pos.distance_to(e.goal) <= COVER_AT_M


## The class of one living, unstunned foe this tick; `step` is its own move since last tick.
static func classify(
	mind: SquadMind, h: Fighter, rel: bool, step: Vector2, rivet: Vector2
) -> String:
	if flees(mind):
		return "flee"
	if tells(mind, h):
		return "tell"
	if fires(mind, h, rel):
		return "fire"
	if covered(mind):
		return "cover"
	if step.length() / SimClock.TICK_DT <= MOVE_MPS:
		return "hold"
	if mind.motion == EnemyAgent.State.FLANK:
		return "flank"
	return "close" if step.dot(h.pos.direction_to(rivet)) > 0.0 else "back"


static func sideways(step: Vector2, h: Fighter, rivet: Vector2) -> bool:
	var length: float = step.length()
	if length / SimClock.TICK_DT <= MOVE_MPS:
		return false
	return absf(step.dot(h.pos.direction_to(rivet))) < SIDE_SHARE * length


static func _plain(mind: SquadMind) -> bool:
	return (
		mind.walker == null and mind.turret == null and mind.rocket == null and mind.shield == null
	)
