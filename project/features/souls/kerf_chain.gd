class_name KerfChain
extends RefCounted
## n39 ghosts: Kerf's drop cut carries on through the file. After the first cut he blinks
## through up to `cuts` more hostiles standing on the line from his wind-up spot through the
## first victim (ghost_n39.json kerf_chain), one every gap_ticks. Lining bodies up is the skill:
## a lone target is still one cut. Off (flag off) the queue stays empty and nothing changes.
## The stage comes from the deploy's dump (TonnageDump.stage_now, set each tick by GhostPilot).

var enabled: bool = SoulsN39.on()
var tuning: SoulsN39 = SoulsN39.shipped()
## The victims still to cut, nearest first.
var queue: Array[Fighter] = []
var ticks_left: int = -1
## The cut line's direction (unit) and where the last cut landed (m).
var line: Vector2 = Vector2.ZERO
var last: Vector2 = Vector2.ZERO
## View only: every spot the cut passed (wind-up spot, then each victim) and the cut ticks.
var path: PackedVector2Array = PackedVector2Array()
var cut_ticks: PackedInt32Array = PackedInt32Array()


func reset() -> void:
	queue.clear()
	ticks_left = -1
	line = Vector2.ZERO
	path = PackedVector2Array()
	cut_ticks = PackedInt32Array()


func pending() -> bool:
	return ticks_left > 0


## True when a chained cut (not the first) landed on `tick`: a release that is not a new cast.
func cut_at(tick: int) -> bool:
	return cut_ticks.size() > 1 and cut_ticks[cut_ticks.size() - 1] == tick


## The bodies a cut through `first` carries on to, nearest first (read-only: the preview, the
## bot and the cut tick share it). `from` is Kerf's wind-up spot.
func plan(ghost: GhostDeploy, from: Vector2, first: Fighter) -> Array[Fighter]:
	var found: Array[Fighter] = []
	if not enabled or first == null or from == first.pos or tuning.chain_cuts <= 0:
		return found
	var dir: Vector2 = from.direction_to(first.pos)
	var along: Dictionary[int, float] = {}
	for foe: Fighter in ghost.dump.stage_now.arena.hostiles:
		var ahead: float = (foe.pos - first.pos).dot(dir)
		if foe == first or ahead <= 0.0 or ahead > tuning.chain_reach_m:
			continue
		if not _takes(ghost, first.pos, dir, foe):
			continue
		along[foe.id] = ahead
		var at: int = found.size()
		while at > 0 and along[found[at - 1].id] > ahead:
			at -= 1
		@warning_ignore("return_value_discarded")
		found.insert(at, foe)
	if found.size() > tuning.chain_cuts:
		@warning_ignore("return_value_discarded")
		found.resize(tuning.chain_cuts)
	return found


## The drop's first cut just landed (TonnageDump._land): queue the file behind the victim.
func begin(ghost: GhostDeploy) -> void:
	var lock: KerfDrop = ghost.dump.kerf
	var cut: bool = lock.armed and lock.target != null and (lock.broke == &"" or lock.relocked)
	if not enabled or ghost.form != KerfStage.GHOST or not cut:
		return
	var first: Fighter = lock.target
	path = PackedVector2Array([ghost.origin, first.pos])
	cut_ticks = PackedInt32Array([ghost.dump.stage_now.tick])
	queue = plan(ghost, ghost.origin, first)
	if queue.is_empty():
		return
	line = ghost.origin.direction_to(first.pos)
	last = first.pos
	ticks_left = tuning.chain_gap_ticks


## Each tick while Kerf stands: count the gap down and cut the next body still standing.
func step(ghost: GhostDeploy, forms: GhostForms) -> void:
	if ticks_left <= 0:
		return
	var live: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == KerfStage.GHOST
	if not live or not ghost.dump.stage_now.arena.rivet.alive():
		queue.clear()
		ticks_left = -1
		return
	ticks_left -= 1
	if ticks_left > 0:
		return
	ticks_left = -1
	while not queue.is_empty():
		var foe: Fighter = queue.pop_front()
		var open: bool = GhostDeploySpot.clear(ghost.dump.stage_now, last, foe.pos)
		if foe.alive() and foe.exposed and open:
			_cut(ghost, forms, foe)
			if not queue.is_empty():
				ticks_left = tuning.chain_gap_ticks
			return


func write_state(out: StreamPeerBuffer) -> void:
	if not pending():
		return
	out.put_utf8_string("kerf_chain")
	out.put_32(ticks_left)
	for foe: Fighter in queue:
		out.put_32(foe.id)


## A live exposed body (no boss) whose body lies on the line, in sight of the first victim.
func _takes(ghost: GhostDeploy, from: Vector2, dir: Vector2, foe: Fighter) -> bool:
	if not foe.alive() or not foe.exposed or ghost.strike.is_boss(ghost.dump.stage_now, foe):
		return false
	if absf(dir.cross(foe.pos - from)) > tuning.chain_half_m + foe.radius_m:
		return false
	return GhostDeploySpot.clear(ghost.dump.stage_now, from, foe.pos)


func _cut(ghost: GhostDeploy, forms: GhostForms, foe: Fighter) -> void:
	var arena: CombatArena = ghost.dump.stage_now.arena
	var strike: GhostDeployStrike = ghost.strike
	var past: Vector2 = foe.pos + line * strike.attacks.num(KerfStage.GHOST, &"behind_m")
	ghost.spot = GhostDeploySpot.clip(ghost.dump.stage_now, foe.pos, past)
	ghost.facing = ghost.spot.direction_to(foe.pos) if ghost.spot != foe.pos else -line
	ghost.ticks_left = maxi(ghost.ticks_left, tuning.chain_hold_ticks)
	last = foe.pos
	@warning_ignore("return_value_discarded")
	path.append(foe.pos)
	@warning_ignore("return_value_discarded")
	cut_ticks.append(ghost.dump.stage_now.tick)
	var key: StringName = &"robot_damage" if foe.machine else &"human_damage"
	ghost.dump.dread.watch(arena)
	arena.hit_dir = ghost.facing
	arena.hit_at = foe.pos - ghost.facing * foe.radius_m
	arena.damage(
		foe,
		strike.attacks.num(KerfStage.GHOST, key),
		arena.rivet.id,
		&"deploy_kerf",
		KerfStage.KILL_KIND
	)
	strike.release_tick = ghost.dump.stage_now.tick
	strike.release_form = KerfStage.GHOST
	strike.release_kills = int(not foe.alive())
	strike.release_stuns = 0
	strike.release_boss_cuts = 0
	forms.bond.record(KerfStage.GHOST, strike.release_kills, 0)
	ghost.dump.dread.react(ghost, ghost.spot, queue)
