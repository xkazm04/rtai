class_name SquadEntry
extends RefCounted
## n39 squad, round 2: where a street wave comes from. The gauntlet spawns a whole wave at the
## far end of the block, so for half of the fight it is one clump walking down one end of the
## street (the cause of the thin ring, by the round-1 gauge: no slot can put a man behind Rivet
## before the wave has walked past him). Under --squad-tactics a part of the wave's gunmen comes
## up the street BEHIND him instead: one in SHARE of the kinds that take a slot, MAX at most,
## from BACK_M behind him (out of view) along the two kerbs. They come in at a run with the gun
## low (RUN_K of their speed, the squad's FLANK run) until they are CLOSE_M behind him, then
## they are members like any other: a slot, their own range, their own tell. Never in the
## first block (no street behind him yet) and never a wave under MIN_WAVE.
## GauntletWaves calls `flank` after every spawn batch; the count rides on the wave.

const SHARE: int = 3
const MAX: int = 3
const MIN_WAVE: int = 4
const BACK_M: float = 22.0
const KERB_IN_M: float = 1.3
const CLOSE_M: float = 9.0
const RUN_K: float = 1.4
const ROW_M: float = 1.4
## n45 spread-in: a kind no faster than this starts in front and is never sent the long way round.
const SLOW_MPS: float = 2.8
const SEEN: StringName = &"squad_entry_seen"
const SENT: StringName = &"squad_entry_sent"
const TAKERS: StringName = &"squad_entry_takers"

## The flankers still running in (SquadTactics.entry).
var inbound: Dictionary[int, bool] = {}
## n45 walk-in: the runners who stop elsewhere than CLOSE_M from him, and where.
var close: Dictionary[int, float] = {}
## n45 spread-in: the runners who keep their own line of the street on the way in, and which.
var lines: Dictionary[int, float] = {}
## n45 walk-in: those still past the block's seam (a window wider than the block), and the seam.
var beyond: Dictionary[int, bool] = {}
var seam_x: float = INF
## Flankers sent so far (a run's count).
var total: int = 0


## n45 walk-in: `foe` runs in from out of the picture until he is `stop_m` from Rivet. A kind that
## moves by its own step comes at its own pace.
func send(foe: Fighter, stop_m: float, squad: ArenaSquad) -> void:
	var pit: EnemyPit = squad.pit
	if _runs_in(squad.mind_for(foe)):
		inbound[foe.id] = true
		close[foe.id] = maxf(CLOSE_M, stop_m)
		if SquadApproach.street(pit):
			lines[foe.id] = foe.pos.y
	# The first man out there has moved the bounds: the next is measured against the seam itself.
	if foe.pos.x > minf(pit.bounds.end.x, seam_x) or beyond.has(foe.id):
		if beyond.is_empty():
			seam_x = pit.bounds.end.x
		beyond[foe.id] = true
		pit.bounds.end.x = maxf(pit.bounds.end.x, foe.pos.x)


static func _runs_in(mind: SquadMind) -> bool:
	var own: bool = mind.walker != null or mind.turret != null
	own = own or mind.rocket != null or mind.shield != null
	return not own and not NewFoes.is_kind(mind.agent.arch.id) and mind.agent.arch.speed_mps > 0.0


## n45 spread-in: a kind that may come up the far end of the street: a gunman on quick feet. Fists,
## ranks of shields, carriers and rooted guns come the way their block has them.
static func goes_round(mind: SquadMind) -> bool:
	var e: EnemyAgent = mind.agent
	return _runs_in(mind) and not e.melee() and e.arch.speed_mps > SLOW_MPS


## True while `foe` is on his way to the block from past its seam: the street does not hold him.
static func past_seam(arena: CombatArena, foe: Fighter) -> bool:
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	return tactics != null and tactics.entry.beyond.has(foe.id)


## The way over the seam for a man past it, before anything else he may want: Rivet cannot follow
## him there, so he neither stops at gun reach nor takes cover. He makes for Rivet himself: any
## other spot could lie in a prop, and no way leads there.
func over_seam(mind: SquadMind, pit: EnemyPit, map: GuardRouteMap) -> Vector2:
	return mind.walk_to(pit.rivet_pos, map)


## Who has crossed the seam (or died) is held by the street again, and so is the squad after him.
func _cross(pit: EnemyPit) -> void:
	var still: Dictionary[int, bool] = {}
	for e: EnemyAgent in pit.agents:
		if beyond.has(e.id) and e.alive() and e.pos.x > seam_x:
			still[e.id] = true
	beyond = still
	if beyond.is_empty():
		pit.bounds.end.x = minf(pit.bounds.end.x, seam_x)
		seam_x = INF


## Once per tick: a flanker that has closed (or died) is inbound no more.
func note(pit: EnemyPit) -> void:
	if not beyond.is_empty():
		_cross(pit)
	if inbound.is_empty():
		return
	var still: Dictionary[int, bool] = {}
	for e: EnemyAgent in pit.agents:
		if not inbound.has(e.id):
			continue
		var far: bool = e.pos.distance_to(pit.rivet_pos) > close.get(e.id, CLOSE_M)
		if far or beyond.has(e.id):
			still[e.id] = true
			e.run_k = RUN_K
		else:
			e.run_k = 1.0
			@warning_ignore_start("return_value_discarded")
			close.erase(e.id)
			lines.erase(e.id)
			@warning_ignore_restore("return_value_discarded")
	inbound = still


## An inbound flanker's wanted velocity: its run is RUN_K of the walk the brain asked for.
## Everyone else's, and everyone's with the flag off, is `wanted`.
static func paced(pit: EnemyPit, e: EnemyAgent, wanted: Vector2) -> Vector2:
	if pit.tactics == null or not pit.tactics.entry.inbound.has(e.id):
		return wanted
	return wanted * RUN_K


## Where an inbound flanker runs: the spot CLOSE_M behind Rivet on its own bearing. A man with a
## line of his own (n45) runs down it: straight at Rivet, all of them would meet on the way.
func waypoint(e: EnemyAgent, pit: EnemyPit) -> Vector2:
	if lines.has(e.id):
		var near: float = close.get(e.id, CLOSE_M) - 1.0
		var across: float = clampf(lines[e.id] - pit.rivet_pos.y, -near, near)
		var ahead: float = sqrt(near * near - across * across)
		var from: float = 1.0 if e.pos.x >= pit.rivet_pos.x else -1.0
		return pit.rivet_pos + Vector2(from * ahead, across)
	return pit.rivet_pos + pit.rivet_pos.direction_to(e.pos) * (CLOSE_M - 1.0)


## The members of `wave` spawned since the last call: every SHARE-th slot taker goes behind.
static func flank(wave: GauntletLiveWave, arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or squad.pit.tactics == null or wave.kinds().size() < MIN_WAVE:
		return
	if wave.spawn_point.is_valid() or not SquadApproach.street(squad.pit):
		return  # a mode with its own spawn ring (survival), an arena: no street behind him
	if wave.walk_in != null:
		return  # n45: SquadWalkInBerths sends them round
	var seen: int = wave.get_meta(SEEN, 0)
	var sent: int = wave.get_meta(SENT, 0)
	var takers: int = wave.get_meta(TAKERS, 0)
	var went: int = 0
	for i: int in range(seen, wave.members.size()):
		var foe: Fighter = wave.members[i]
		if not squad.owns(foe) or not _takes(squad, foe):
			continue
		takers += 1
		if takers % SHARE != 0 or sent + went >= MAX:
			continue
		var at: Vector2 = spot(squad.pit, arena.rivet.pos, sent + went)
		if not at.is_finite():
			continue
		foe.pos = arena.walls.push_out(at, foe.radius_m) if arena.walls != null else at
		foe.facing = foe.pos.direction_to(arena.rivet.pos)
		squad.pit.tactics.entry.inbound[foe.id] = true
		squad.pit.tactics.entry.total += 1
		went += 1
	if went > 0:
		Log.info("squad", "entry: %d of %d come up behind" % [went, wave.members.size()])
	wave.set_meta(SEEN, wave.members.size())
	wave.set_meta(SENT, sent + went)
	wave.set_meta(TAKERS, takers)


## How many of `wave` came up behind him so far.
static func count(wave: GauntletLiveWave) -> int:
	return wave.get_meta(SENT, 0)


## Where the k-th flanker enters: `back` m behind Rivet, the kerbs in turn, a row further back
## for every second pair. INF when the street does not reach that far behind him.
static func spot(pit: EnemyPit, rivet: Vector2, k: int, back: float = BACK_M) -> Vector2:
	var bounds: Rect2 = pit.bounds
	@warning_ignore("integer_division")
	var x: float = rivet.x - back - ROW_M * (k / 2)
	if x < bounds.position.x + KERB_IN_M:
		return Vector2.INF
	var y: float = bounds.position.y + KERB_IN_M if k % 2 == 0 else bounds.end.y - KERB_IN_M
	return Vector2(x, y)


## A kind that carries a gun and goes where its slot is (SquadSlots.steers).
static func _takes(squad: ArenaSquad, foe: Fighter) -> bool:
	var a: EnemyRoster.Archetype = squad.pit.roster.archetype(foe.archetype)
	return not a.weapon.melee and SquadSlots.steers(a, squad.pit.roster)
