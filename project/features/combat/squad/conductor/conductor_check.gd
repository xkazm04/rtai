class_name ConductorCheck
extends RefCounted
## What a parry does to the bodies of the attackers it did not touch: a wind-up still going is
## let down (the raised arm drops, a folded pouncer stands up), and the ring gives ground.

## The range of each new kind's attack in new_foes.json ("leap" = leap_min_m to leap_max_m).
const SPAN: Dictionary[StringName, String] = {
	&"pouncer": "leap", &"winch": "throw", &"lobber": "lob", &"snapper": "lunge"
}
## The waiting ring: how deep it is, and how briskly a member steps back onto it.
const BAND_M: float = 0.4
const GIVE: float = 0.7


## The members of `ready` that could start an attack now, so a part never goes to one that is
## reloading, moving its launcher or standing too close to leap.
static func able(arena: CombatArena, ready: Array[EnemyAgent]) -> Array[EnemyAgent]:
	var loading: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		loading[h.id] = h.cooldown > 0
	var out: Array[EnemyAgent] = []
	for e: EnemyAgent in ready:
		var mind: SquadMind = arena.squad_ai.minds[e.id]
		var brain: NewFoeBrain = NewFoes.brain_of(mind)
		if brain != null:
			if brain.attacking() or arena.tick < brain.cooldown_until:
				continue
			if not _spans(brain, e, SquadMemory.target(arena)):
				continue
		elif SquadConductor.commits(e) and not e.melee():
			if loading.get(e.id, false) or not SquadTactics.lane_open(e, arena.squad_ai.pit):
				continue
			if not ConductorShells.reaches(e, SquadMemory.target(arena)):
				continue
			if (
				mind.rocket != null
				and mind.rocket.needs_relocation(e, SquadMemory.target(arena), e.sees)
			):
				continue
		out.append(e)
	return out


## Rivet stands inside the range of the kind's own attack.
static func _spans(brain: NewFoeBrain, e: EnemyAgent, target: Vector2) -> bool:
	var named: String = SPAN.get(e.arch.id, "")
	if named.is_empty():
		return true
	var d: float = e.pos.distance_to(target)
	return d >= brain.row.num(named + "_min_m") and d <= brain.row.num(named + "_max_m")


## Calls off the attack `h` is winding up. False when it has already left the body (a leap in the
## air, a hook or a rocket on its way): that one still arrives.
static func off(arena: CombatArena, h: Fighter) -> bool:
	var mind: SquadMind = arena.squad_ai.minds.get(h.id, null)
	if mind == null:
		return false
	if h.swing_left <= 0 and h.tell_left <= 0:
		return ConductorShells.cut(mind.agent, h)
	var brain: NewFoeBrain = NewFoes.brain_of(mind)
	if brain != null:
		brain.interrupt(arena.tick, h, mind)
		return true
	h.swing_left = 0
	h.tell_left = 0
	mind.agent.token = false
	mind.agent.enter(EnemyAgent.State.ENGAGE)
	return true


## The timed parries so far; without --stance there is no timing, so a blocked blow counts.
static func parried(arena: CombatArena) -> int:
	if arena.guard == null:
		return 0
	return arena.guard.perfect.timed if DuelParry.on(arena) else arena.guard.melee_blocks


## A member's walk this tick, `want` with no conductor. After his parry the ring near Rivet goes
## straight back, still facing him. An attacker whose turn it is not waits `wait_m` outside its own
## reach, and the one on its cue walks straight in: whoever leaves the ring is the one to watch.
## Nobody stands on him: `body_m` of ground stays free in front of the next to strike, who waits
## there for its beat, and whoever has struck steps back out past it.
static func steer(e: EnemyAgent, pit: EnemyPit, want: Vector2) -> Vector2:
	var c: SquadConductor = pit.conductor
	var out: Vector2 = e.pos - pit.rivet_pos
	if c == null or out.is_zero_approx():
		return want
	var dist: float = out.length()
	out /= dist
	if c.earned(pit.tick, c.rules.recoil) and dist <= c.rules.recoil_m:
		return out * e.arch.speed_mps
	if not e.sees or not SquadConductor.commits(e) or c.calendar.has(e.id):
		return want
	if ConductorShells.takes_turn(e):  # n44: he keeps his own range, not the claws' ring
		return want
	if dist < _room(e, pit):
		return out * e.arch.speed_mps
	var held: Vector2 = want - out * minf(want.dot(out), 0.0)
	if not c.holds_back(e):  # its cue: straight in, out of the line or the ring it stood in
		return held if dist <= e.arch.attack_m else -out * e.arch.speed_mps
	var short: float = e.arch.attack_m + c.rules.wait_m - dist
	if short < -BAND_M:
		return want
	var pace: float = e.arch.speed_mps * (1.0 if dist < e.arch.attack_m else GIVE)
	return held + out * clampf(short, 0.0, 1.0) * pace + _aside(e, pit, out)


## A blow begun on top of him: the body draws back while the arm goes up, so both can be read. Its
## aim stays, and it still reaches him from there.
static func draw_back(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	var out: Vector2 = e.pos - pit.rivet_pos
	if pit.conductor == null or out.length() >= _room(e, pit):
		return Vector2.ZERO
	return out.normalized() * e.arch.speed_mps


## How far from Rivet's centre `e` keeps its own while it does not strike.
static func _room(e: EnemyAgent, pit: EnemyPit) -> float:
	return minf(e.radius() + pit.rivet_radius + pit.conductor.rules.body_m, e.arch.attack_m)


## Who waits also keeps `body_m` off the one striking, round Rivet or outward, never towards him.
static func _aside(e: EnemyAgent, pit: EnemyPit, out: Vector2) -> Vector2:
	var push: Vector2 = Vector2.ZERO
	for o: EnemyAgent in pit.agents:
		if o.id == e.id or not o.melee() or not pit.conductor.calendar.has(o.id):
			continue
		var keep: float = e.radius() + o.radius() + pit.conductor.rules.body_m
		push += EnemyMotor.repel(e.pos, o.pos, keep, 1.0) * EnemyMotor.SEPARATION_GAIN
	return push - out * minf(push.dot(out), 0.0)
