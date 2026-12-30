class_name NewFoeBrain
extends RefCounted
## What the n39 street kinds share: a phase with an absolute end tick (a stun that skips their
## steps still runs the clock), the pose the card draws, and the walk between attacks.

const WALK: StringName = &"walk"
const TELL_A: StringName = &"tell_a"
const STRIKE_A: StringName = &"strike_a"
const TELL_B: StringName = &"tell_b"
const STRIKE_B: StringName = &"strike_b"
const RECOVER: StringName = &"recover"
const STAGGER: StringName = &"stagger"
const P_STALK: int = 0  # the phases every kind has; a kind's own start at 10
const P_RECOVER: int = 1
const P_STAGGER: int = 2
const STRIKE_HOLD: int = 10  # ticks the strike drawing stays up after the blow

var row: NewFoeTable.Row
var phase: int = P_STALK
var pose: StringName = WALK
var began: int = 0
var until: int = 0
var aim: Vector2 = Vector2.RIGHT
var cooldown_until: int = 0
var struck_pose: StringName = &""  # strike drawing held into a recovery ("" = none)
var lands_at: int = -1  # the tick its first attack is due to reach Rivet (NewFoePace)
var lock_more: int = 0  # ticks its first attack's aim locks sooner than the row's lock_s (n44)
var attack_no: int = 0  # counts its wind-ups, so a watcher can tell two attacks apart
var close_since: int = -1  # the tick Rivet came inside its close range (NewFoePace.close_ready)
var now: int = -1  # the tick being stepped (resync writes it before every step)


func step(_mind: SquadMind, _h: Fighter, _arena: CombatArena, _map: GuardRouteMap) -> void:
	pass


## A step skipped (a stun, a broken stance) in the middle of an attack cancels the attack.
func resync(tick: int, h: Fighter, mind: SquadMind) -> void:
	var held: bool = now >= 0 and tick - now > 1
	now = tick
	if held and phase >= 10:
		interrupt(tick, h, mind)


func interrupt(tick: int, h: Fighter, mind: SquadMind) -> void:
	h.swing_left = 0
	mind.agent.token = false
	mind.agent.enter(EnemyAgent.State.ENGAGE)
	phase = P_STALK
	pose = WALK
	lands_at = -1
	cooldown_until = maxi(cooldown_until, tick + SimClock.TICK_RATE / 2)


## True (and booked) when a first attack arriving `eta` ticks from now keeps the new kinds'
## gap from each other's blows (NewFoePace).
func book(arena: CombatArena, h: Fighter, eta: int) -> bool:
	if not NewFoePace.clear(arena, h, arena.tick + eta):
		return false
	lands_at = arena.tick + eta
	return true


func attacking() -> bool:
	return phase >= 10


## 0..1 through the current phase.
func progress(tick: int) -> float:
	return clampf(float(tick - began) / maxf(float(until - began), 1.0), 0.0, 1.0)


func begin(next: int, tick: int, ticks: int) -> void:
	phase = next
	began = tick
	until = tick + ticks


## The wind-up every attack starts with: planted, the squad's WINDUP state, the tell announced.
func wind_up(next: int, ticks: int, mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	begin(next, arena.tick, ticks)
	attack_no += 1
	aim = h.pos.direction_to(SquadMemory.target(arena))
	mind.agent.vel = Vector2.ZERO
	mind.agent.enter(EnemyAgent.State.WINDUP, ticks)
	h.swing_tick = arena.tick
	h.swing_left = ticks
	h.facing = aim


## One tick of a wind-up: the tell's pose, the count the cards read, and an aim that follows Rivet
## until the last `lock` ticks. True while it is still winding.
func winding(
	pose_name: StringName, lock: int, mind: SquadMind, h: Fighter, arena: CombatArena
) -> bool:
	var left: int = until - arena.tick
	pose = pose_name
	h.swing_left = maxi(left, 0)
	mind.agent.state = EnemyAgent.State.WINDUP
	mind.agent.timer = left
	var at: Vector2 = SquadMemory.target(arena)
	if left > lock and h.pos.distance_to(at) > 0.01:
		aim = h.pos.direction_to(at)
	h.facing = aim
	mind.agent.facing = aim
	return left > 0


## Stand still and open until `ticks` from now: after a miss, a blow, or a parry (STAGGER).
func rest(next: int, pose_name: StringName, ticks: int, mind: SquadMind, h: Fighter) -> void:
	begin(next, now, ticks)
	close_since = -1
	pose = struck_pose if struck_pose != &"" and next == P_RECOVER else pose_name
	h.swing_left = 0
	mind.agent.vel = Vector2.ZERO
	mind.agent.token = false
	var state: EnemyAgent.State = EnemyAgent.State.RECOVER
	if next == P_STAGGER:
		state = EnemyAgent.State.STAGGER
	mind.agent.enter(state, ticks)


## P_RECOVER and P_STAGGER: wait the phase out, then walk again.
func wait_out(mind: SquadMind, tick: int) -> void:
	mind.agent.vel = Vector2.ZERO
	if phase == P_RECOVER:
		pose = struck_pose if struck_pose != &"" and tick - began < STRIKE_HOLD else RECOVER
	if tick >= until:
		struck_pose = &""
		phase = P_STALK
		pose = WALK
		mind.agent.enter(EnemyAgent.State.ENGAGE)


## Between attacks: hold `ring` metres off Rivet while he is in sight, else walk the route to him.
func roam(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap, ring: float) -> void:
	var pit: EnemyPit = arena.squad_ai.pit
	var e: EnemyAgent = mind.agent
	var want: Vector2
	if not e.sees:
		want = mind.walk_to(pit.rivet_pos, map)
	elif pit.tactics != null and NewFoes.takes_slot(e.arch.id):
		want = pit.tactics.strafe(e, pit, ring)  # n39 squad: its slot round Rivet
	else:
		want = EnemyBrain.strafe(e, pit.rivet_pos, ring)
	walk(mind, h, arena, map, FoeWay.past(mind, want))  # n45: not against a prop


## Between attacks, with nowhere to go: stands and faces Rivet.
func stand(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	pose = WALK
	mind.agent.vel = Vector2.ZERO
	mind.agent.state = EnemyAgent.State.ENGAGE
	h.facing = h.pos.direction_to(SquadMemory.target(arena))


## One tick of walking at velocity `want` (kept off its mates and out of the props).
func walk(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap, v: Vector2) -> void:
	var pit: EnemyPit = arena.squad_ai.pit
	var e: EnemyAgent = mind.agent
	var want: Vector2 = v
	pose = WALK
	e.state = EnemyAgent.State.ENGAGE
	want += EnemyMotor.separation(e, pit.agents, pit, EnemyMotor.SEPARATION_GAP_M, true)
	EnemyMotor.steer(e, want, pit.rivet_pos, pit)
	h.pos = keep_out(arena, slide(arena, map, h.pos, e.pos), h.radius_m)
	e.pos = h.pos
	h.facing = e.facing


## `p` pushed out of the stage's props, as the stage does for every body each tick.
static func keep_out(arena: CombatArena, p: Vector2, radius: float) -> Vector2:
	return arena.walls.push_out(p, radius) if arena.walls != null else p


## True when a prop or the arena's edge stands between `a` and `b`. The stage's own boxes decide
## where there are any: the route map's lines carry a margin, and a body standing inside that
## margin (where the stage's push leaves it) would find every step blocked and freeze.
static func blocked(arena: CombatArena, map: GuardRouteMap, a: Vector2, b: Vector2) -> bool:
	if not map.region().has_point(b):
		return true
	return arena.walls.blocks(a, b) if arena.walls != null else not map.clear_line(a, b)


## Where a step from `from` toward `to` ends: `to` when the way is clear, else along the prop's
## face (the freer axis at the step's full length), so a kind pressed on a box walks round it.
## With no clear way it steps anyway and the stage's push keeps it out of the prop.
static func slide(arena: CombatArena, map: GuardRouteMap, from: Vector2, to: Vector2) -> Vector2:
	if not blocked(arena, map, from, to):
		return to
	var d: Vector2 = to - from
	var along_y: Vector2 = Vector2(0.0, signf(d.y) if d.y != 0.0 else 1.0) * d.length()
	var along_x: Vector2 = Vector2(signf(d.x) if d.x != 0.0 else 1.0, 0.0) * d.length()
	var tries: Array[Vector2] = [along_y, along_x]
	if absf(d.x) < absf(d.y):
		tries.reverse()
	for hop: Vector2 in tries:
		if not blocked(arena, map, from, from + hop):
			return from + hop
	return to if map.region().has_point(to) else from
