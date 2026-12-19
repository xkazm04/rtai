class_name SquadApproach
extends RefCounted
## n39 squad, round 2: how a street wave walks in. Before, every gunman walked straight at Rivet
## from the block's far end, so the wave arrived as one clump on the centre line and a Rivet
## who ran into it had all of it in front of him. Now a gunman that takes a slot comes down the
## KERB on its side of the street until it is inside the slots' range: the wave arrives as two
## files with the middle open (the riot wall and the shield walk there, with clear lines past
## them), and a Rivet who runs in has cops on both sides the moment he arrives.
## Only in a street (a corridor at least STREET_K times as long as wide): an arena has no kerbs.

const ON: bool = true
const STREET_K: float = 2.5
const KERB_IN_M: float = 1.4
## The files head for the kerb spots this far up the street from Rivet (on their own side of him).
const GATE_M: float = 6.0
const LEAD_M: float = 3.0


static func street(pit: EnemyPit) -> bool:
	return ON and pit.bounds.size.x >= STREET_K * pit.bounds.size.y


## The walk of a far member `e` (no slot yet) that sees Rivet: to its kerb first (the line is
## reached within LEAD_M of walking), then down it to its gate.
static func velocity(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var to: Vector2 = gate(e, pit)
	if absf(to.x - e.pos.x) > LEAD_M:
		to.x = e.pos.x + signf(to.x - e.pos.x) * LEAD_M
	return e.pos.direction_to(to) * e.arch.speed_mps


## The kerb spot `e` walks to: its side of the street (by where it stands; the centre line by
## id), GATE_M short of Rivet on the side it comes from.
static func gate(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var mid: float = pit.bounds.get_center().y
	var side: float = signf(e.pos.y - mid)
	if absf(e.pos.y - mid) < 0.5:
		side = 1.0 if e.id % 2 == 0 else -1.0
	var from: float = 1.0 if e.pos.x >= pit.rivet_pos.x else -1.0
	var y: float = mid + side * (pit.bounds.size.y * 0.5 - KERB_IN_M)
	return Vector2(pit.rivet_pos.x + from * GATE_M, y)


## The member's normal orbit once it sees Rivet.
static func orbit(e: EnemyAgent, pit: EnemyPit, press: float) -> Vector2:
	var ring: float = (
		e.arch.preferred_m * (1.0 if e.melee() else 1.0 - press)
		if e.token
		else lerpf(e.arch.attack_m, e.arch.preferred_m, minf(e.arch.aggression + press, 1.0))
	)
	if pit.tactics != null:  # n39 --squad-tactics: to its slot, off a mate's line
		return pit.tactics.strafe(e, pit, ring)
	return EnemyBrain.strafe(e, pit.rivet_pos, ring)
