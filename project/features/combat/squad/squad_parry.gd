class_name SquadParry
extends RefCounted
## n39 squad: the answer to a parry. The tick Rivet's raised guard turns a round or a blow, every
## member inside the guard's arc stops feeding it for HOLD_TICKS: a gunman holds its fire and
## steps for the arc's nearer edge, a baton does not start the same swing again and circles out.
## Members outside the arc carry on, so the shield has to turn or come down. (Before: after a
## deflect the wave kept firing into the guard; nobody changed anything.)

const HOLD_TICKS: int = 48
const EDGE_PAD_RAD: float = 0.15

var _until: int = -1
var _turned: int = 0
var _half: float = 0.0
var _facing: Vector2 = Vector2.ZERO


## Once per tick: a new deflect or block opens the hold; it lasts while the guard stays up.
func note(arena: CombatArena) -> void:
	var g: PlayerGuard = arena.guard
	_facing = Vector2.ZERO
	if g == null:
		return
	var turned: int = parries(arena)
	if turned > _turned:
		_until = arena.tick + HOLD_TICKS
		_half = deg_to_rad(g.tuning.arc_deg * 0.5) + EDGE_PAD_RAD
	_turned = turned
	if arena.tick < _until and g.up():
		_facing = arena.rivet.facing


## The ONE place this layer reads "Rivet parried": how many rounds and blows his guard has
## turned so far. (n39: the rivet lane owns the single definition of a perfect parry; to answer
## only those, re-point this function.)
static func parries(arena: CombatArena) -> int:
	var g: PlayerGuard = arena.guard
	return g.turned() if g != null else 0  # n39 rivet: every turned contact, a timed parry too


func holding() -> bool:
	return _facing != Vector2.ZERO


## True for a member that stands where the guard that just parried still points.
func wary(e: EnemyAgent, pit: EnemyPit) -> bool:
	if _facing == Vector2.ZERO:
		return false
	var out: Vector2 = e.pos - pit.rivet_pos
	return out.is_zero_approx() or absf(_facing.angle_to(out)) <= _half


## Out of the arc round Rivet at walking speed: toward `toward` (the member's slot bearing) when
## it has one, else by the arc's nearer edge.
func sidestep(e: EnemyAgent, pit: EnemyPit, toward: float = NAN) -> Vector2:
	if not wary(e, pit):
		return Vector2.ZERO
	var out: Vector2 = e.pos - pit.rivet_pos
	var side: float = (
		_facing.angle_to(out) if is_nan(toward) else angle_difference(out.angle(), toward)
	)
	var turn: float = e.strafe_sign if is_zero_approx(side) else signf(side)
	var here: float = out.angle()
	return Vector2(-sin(here), cos(here)) * turn * e.arch.speed_mps


## A wary member's strafe: hold `ring` metres and walk out of the arc.
func leave(e: EnemyAgent, pit: EnemyPit, ring: float, toward: float = NAN) -> Vector2:
	var to: Vector2 = pit.rivet_pos - e.pos
	var dist: float = maxf(to.length(), 0.001)
	var hold: Vector2 = to / dist * clampf(dist - ring, -1.0, 1.0) * e.arch.speed_mps
	return hold + sidestep(e, pit, toward)
