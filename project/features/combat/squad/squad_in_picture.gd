class_name SquadInPicture
extends RefCounted
## n45 (part of --in-picture-n45): the squad's side of InPicture. A gunman's reach is a circle
## and the picture is not: north and south of Rivet he aimed from past its edge. Whoever stands
## outside is given no turn unless his arm is up already, and he walks in; whoever circles Rivet
## keeps to the part of his ring that is seen. Lives on EnemyPit, null = off, and in a street: its
## kerbs are inside the picture, and no gun reaches as far as its sides (0 of 1256 starts outside).
## The prologue's own squad is not given it: there his foes stand nearer by it, and he falls four
## times as often (n45 yes-three).

## Those who circle turn back this far (m) before the edge.
const EDGE_M: float = 0.6
## Over this much of the way (m) before it their step outward dies away.
const SOFT_M: float = 1.0

var picture: InPicture = InPicture.new()
var _inner: Rect2 = picture.foot.grow(-EDGE_M)
## Who was sent in, until he is well inside.
var _coming: Dictionary[int, bool] = {}


static func shipped() -> SquadInPicture:
	return SquadInPicture.new() if LaunchArgs.on(InPicture.FLAG) else null


## A squad of the free city or an arena: it has the rule when the flag is on.
static func squad(map: GuardRouteMap) -> ArenaSquad:
	var out: ArenaSquad = ArenaSquad.new(map)
	out.in_picture = shipped()
	return out


## True for a member who may not begin now: out of the picture, and nothing of his under way.
func waits(mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	return not picture.shows(h.pos, arena.rivet.pos) and not _begun(mind, h, arena)


static func _begun(mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	if h.swing_left > 0 or h.tell_left > 0:
		return true
	if not mind.agent.token:  # an old burst a stun or a lost turn cut short begins anew
		return false
	if h.burst_left > 0:
		return true
	if mind.turret != null and mind.turret.phase in [FoeTurret.Phase.TELL, FoeTurret.Phase.SWEEP]:
		return true
	var brain: NewFoeBrain = NewFoes.brain_of(mind)
	return (brain != null and brain.attacking()) or RangedTell.left(h, arena) > 0


## The walk of a member who circles Rivet: never out past the edge, and back in from beyond it.
func steer(mind: SquadMind, want: Vector2, pit: EnemyPit) -> Vector2:
	if not mind.strafing or not mind.agent.sees or mind.motion == EnemyAgent.State.PANIC:
		return want
	var off: Vector2 = mind.agent.pos - pit.rivet_pos
	var pace: float = mind.agent.arch.speed_mps
	return Vector2(
		_held(want.x, off.x, Vector2(_inner.position.x, _inner.end.x), pace),
		_held(want.y, off.y, Vector2(_inner.position.y, _inner.end.y), pace)
	)


## One axis of a walk held between `span`.
static func _held(v: float, at: float, span: Vector2, pace: float) -> float:
	var low: float = clampf((span.x - at) / SOFT_M, -1.0, 1.0) * pace
	var high: float = clampf((span.y - at) / SOFT_M, -1.0, 1.0) * pace
	return clampf(v, low, high)


## `at` is outside the picture: nobody takes cover there. False with the rule off.
static func hides(pit: EnemyPit, at: Vector2) -> bool:
	return pit.shown != null and not pit.shown.picture.shows(at, pit.rivet_pos)


## The spot of the picture nearest to `at` (a flank spot is as far from Rivet as the gun likes).
static func inward(pit: EnemyPit, at: Vector2) -> Vector2:
	if pit.shown == null:
		return at
	var inner: Rect2 = pit.shown._inner
	return pit.rivet_pos + (at - pit.rivet_pos).clamp(inner.position, inner.end)


## A kind that chooses its own ground (the rocket trooper, the war machine, the new foes, a gunner
## who plants himself) and stands outside with Rivet in sight: he walks in, and his weapon loads
## meanwhile. True while he does.
func comes(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> bool:
	var e: EnemyAgent = mind.agent
	if not _own_ground(mind) or not e.sees or _begun(mind, h, arena):
		return false
	var off: Vector2 = h.pos - arena.rivet.pos
	if picture.foot.has_point(off) and (_inner.has_point(off) or not _coming.has(e.id)):
		@warning_ignore("return_value_discarded")
		_coming.erase(e.id)
		return false
	_coming[e.id] = true
	h.cooldown = maxi(0, h.cooldown - 1)
	e.enter(EnemyAgent.State.ENGAGE)
	var pit: EnemyPit = arena.squad_ai.pit
	EnemyMotor.steer(e, mind.walk_to(pit.rivet_pos, map), pit.rivet_pos, pit)
	h.pos = e.pos
	h.facing = e.facing
	return true


static func _own_ground(mind: SquadMind) -> bool:
	var e: EnemyAgent = mind.agent
	if mind.walker != null:
		return e.state not in [EnemyAgent.State.WINDUP, EnemyAgent.State.RECOVER]
	return mind.rocket != null or mind.sig is FoeSigPlant or NewFoes.is_kind(e.arch.id)
