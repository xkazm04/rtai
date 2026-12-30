class_name FoeSigWall
extends FoeSig
## All members steer toward one line computed before the first of them moves this tick.

const LINE: StringName = &"foe_sig_wall_line"


class Line:
	extends RefCounted
	var tick: int = -1
	var slots: Dictionary[int, Vector2] = {}
	var kept: Array[int] = []
	## n34 F3: the paced rank (centre, facing), empty when it must be re-formed.
	var rank: Array[Vector2] = []
	var march: FoeSigWallMarch = FoeSigWallMarch.shipped()  # n45: null = off

	func update(pit: EnemyPit, arch: EnemyRoster.Archetype, map: GuardRouteMap = null) -> void:
		if pit.tick != tick + 1:
			rank = []
		tick = pit.tick
		slots.clear()
		var members: Array[EnemyAgent] = []
		var centre: Vector2 = Vector2.ZERO
		var farthest: float = 0.0
		for e: EnemyAgent in pit.agents:
			if e.arch.id == arch.id and e.alive():
				members.append(e)
				centre += e.pos
				farthest = maxf(farthest, e.pos.distance_to(pit.rivet_pos))
		if march != null:
			slots = march.places(members, pit, arch)
			for id: int in slots:
				slots[id] = FoeSigWallHold.nudge(slots[id], pit.rivet_pos, map)
			return
		if members.size() < 2:
			rank = []
			return
		centre /= members.size()
		var forward: Vector2 = centre.direction_to(pit.rivet_pos)
		if forward == Vector2.ZERO:
			return
		# Aim one walking step ahead. A single physics tick is shorter than the extra
		# distance from Rivet to an outer slot and can send a formed rank backwards.
		var step_m: float = arch.speed_mps * arch.reaction_ticks * SimClock.TICK_DT
		var reach: float = SquadKinds.reach_of(pit, maxf(0.0, farthest - step_m))  # n39: waits
		var mid: Vector2 = pit.rivet_pos - forward * reach
		var hold: bool = FoeSigWallHold.on(arch.sig)
		if hold:
			var paced: Array[Vector2] = FoeSigWallHold.pace(rank, [mid, forward], arch.speed_mps)
			mid = paced[0]
			forward = paced[1]
			rank = paced
		var lateral: Vector2 = forward.orthogonal()
		members.sort_custom(
			func(a: EnemyAgent, b: EnemyAgent) -> bool:
				var x: float = a.pos.dot(lateral)
				var y: float = b.pos.dot(lateral)
				return a.id < b.id if x == y else x < y
		)
		var n: int = members.size()
		var slot_at: Callable = func(i: int) -> Vector2:
			return mid + lateral * ((i - (n - 1) * 0.5) * arch.sig.wall_gap_m)
		if hold:
			members = FoeSigWallHold.order(members, kept, slot_at)
		kept.clear()
		for i: int in n:
			var slot: Vector2 = slot_at.call(i)
			slots[members[i].id] = FoeSigWallHold.nudge(slot, pit.rivet_pos, map) if hold else slot
			kept.append(members[i].id)


var _in_line: bool = false


func velocity(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	var e: EnemyAgent = mind.agent
	var line: Line = pit.get_meta(LINE) if pit.has_meta(LINE) else null
	if line == null:
		line = Line.new()
		pit.set_meta(LINE, line)
	if line.tick != pit.tick:
		line.update(pit, e.arch, map)
	var to: Vector2 = pit.rivet_pos - e.pos
	if not line.slots.has(e.id):
		return _release(mind)
	if e.facing.dot(to) < 0.0 or to.length() <= e.arch.danger_m:
		# A fresh swing locks the fighter's facing immediately. Reacquire sight next tick.
		if e.token and to.length() <= e.arch.weapon.reach_m + pit.rivet_radius:
			e.sees = false
		return _release(mind)
	_in_line = true
	mind.strafing = false
	mind.motion = EnemyAgent.State.ENGAGE
	e.state = mind.motion
	e.goal = line.slots[e.id]
	if e.token and e.sees and e.cooldown <= 1 and to.length() <= e.arch.attack_m:
		if to.length() <= e.arch.weapon.reach_m + pit.rivet_radius:
			return Vector2.ZERO
		return to.normalized() * e.arch.speed_mps
	if map != null and not map.clear_line(e.pos, e.goal):
		# A slot can lie inside the prop hiding Rivet. Route around it to regain sight.
		return mind.walk_to(e.goal if e.sees else pit.rivet_pos, map)
	return ((e.goal - e.pos) * SimClock.TICK_RATE).limit_length(e.arch.speed_mps)


func _release(mind: SquadMind) -> Vector2:
	if _in_line:
		mind.forget_route()
		_in_line = false
	return Vector2.INF
