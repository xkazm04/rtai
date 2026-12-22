extends RefCounted
## n43 conductor: the attack log behind BeatGauge. One row per attack that ended: tell start, the
## arrival it promised at first, the tick it ended, whether it arrived or was broken off, the
## bearing round Rivet and whether he stood in it. Reads the same fields the views and bots read.

const NEAR_M: float = 14.0
const ROUND_NEAR_M: float = 1.6  # a round that ends this close to Rivet reached him
const SPARE_M: float = 0.6
const SALVO: int = 20


class Attack:
	extends RefCounted
	var kind: StringName
	var start: int
	var promised: int
	var due: int
	var reach: float
	var parryable: bool = true


var _open: Dictionary[int, Attack] = {}
var _rounds: Dictionary[Shot, Vector2] = {}
var _attacks: Array[Array] = []
var _shots: Array[Array] = []
var _parries: Array[int] = []
var _blocks: Array[int] = []
var _hits: Array[Array] = []
var _fight: Array[Array] = []  # runs of ticks with a foe in sight inside NEAR_M: [from, to]
var _launches: int = 0
var _arena: CombatArena
var _blocked: int = 0
var _wave: int = 0
var _phases: Array[int] = [0, 0, 0, 0, 0]  # ticks of fight in each SquadConductor.Phase
## Why nothing is told: "<phase>/<part>/<kind>/<why>" -> ticks, for every attacker near Rivet.
var _stalls: Dictionary[String, int] = {}
## n44 turns: salvos fired per weapon (rounds of one shooter less than SALVO ticks apart are one),
## the ticks an enemy was hurt, and what the hook throwers did: throws and catches.
var _salvos: Dictionary[String, int] = {}
var _last_round: Dictionary[int, int] = {}
var _foe_hits: Array[int] = []
var _hooks: Dictionary[String, int] = {"thrown": 0, "caught": 0}
var _winch: Dictionary[int, int] = {}
var _rests: Array[Array] = []
var _phrases: int = 0


func watch(arena: CombatArena) -> void:
	_arena = arena
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_damaged)
	if arena.duel != null:
		@warning_ignore("return_value_discarded")
		arena.duel.parried.connect(
			func(_at: Vector2, _back: Vector2) -> void: _parries.append(arena.tick)
		)


func _damaged(victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	if victim == _arena.rivet:
		_hits.append([_arena.tick, String(weapon), snappedf(amount, 0.1)])
	elif amount > 0.0 and (_foe_hits.is_empty() or _foe_hits[-1] != _arena.tick):
		_foe_hits.append(_arena.tick)


func observe(stage: ArenaStage, wave: int) -> void:
	var arena: CombatArena = stage.arena
	_wave = wave
	_note_fight(arena)
	_note_guard(arena)
	var live: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		live[h.id] = true
		_note_foe(arena, h)
		_note_winch(arena, h)
	for id: int in _open.keys():
		if not live.has(id):
			@warning_ignore("return_value_discarded")
			_open.erase(id)
	_note_rounds(arena)


func _note_fight(arena: CombatArena) -> void:
	var on: bool = false
	for e: EnemyAgent in arena.squad_ai.pit.agents:
		on = on or (e.alive() and e.sees and e.pos.distance_to(arena.rivet.pos) <= NEAR_M)
	if not on:
		return
	var c: SquadConductor = arena.squad_ai.pit.conductor
	if c != null:
		_phases[c.phase] += 1
		_note_rest(c)
		_note_stalls(arena, c)
	if not _fight.is_empty() and _fight[-1][1] == arena.tick - 1:
		_fight[-1][1] = arena.tick
	else:
		_fight.append([arena.tick, arena.tick])


## The rest each phrase promised: from its last blow to the first one that may follow.
func _note_rest(c: SquadConductor) -> void:
	if c.phase != SquadConductor.Phase.REST:
		return
	if c.phrases != _phrases:
		_rests.append([c.free_from - c.rules.rest, c.free_from])
	_phrases = c.phrases
	_rests[-1] = [c.free_from - c.rules.rest, c.free_from]


func _note_stalls(arena: CombatArena, c: SquadConductor) -> void:
	for e: EnemyAgent in arena.squad_ai.pit.agents:
		var d: float = e.pos.distance_to(arena.rivet.pos)
		if not e.alive() or not SquadConductor.commits(e) or d > NEAR_M or _open.has(e.id):
			continue
		var why: String = "far" if d > e.arch.attack_m + c.rules.ready_m else "ring"
		why = "blind" if not e.sees else ("in" if d <= e.arch.attack_m else why)
		if why == "in" and not e.token:
			why = "tokenless"
		var part: String = "wait" if c.part_of(e) == SquadConductor.Part.WAIT else "cast"
		var key: String = "%d/%s/%s/%s" % [c.phase, part, e.arch.id, why]
		_stalls[key] = _stalls.get(key, 0) + 1


func _note_guard(arena: CombatArena) -> void:
	var blocks: int = arena.guard.melee_blocks if arena.guard != null else 0
	if blocks > _blocked:
		_blocks.append(arena.tick)
	_blocked = blocks


## The attack `h` is in, if any: its due tick follows the body while it winds up.
func _note_foe(arena: CombatArena, h: Fighter) -> void:
	var now: Attack = _read(arena, h)
	var was: Attack = _open.get(h.id, null)
	if now != null:
		if was == null or was.kind != now.kind:
			now.start = arena.tick
			now.promised = now.due
			_open[h.id] = now
		else:
			was.due = now.due
		return
	if was == null:
		return
	@warning_ignore("return_value_discarded")
	_open.erase(h.id)
	var out: Vector2 = h.pos - arena.rivet.pos
	var arrived: bool = was.due <= arena.tick + 1 and h.alive()
	_attacks.append(
		[
			String(was.kind),
			h.id,
			was.start,
			was.promised,
			arena.tick,
			int(arrived),
			int(out.length() <= was.reach + arena.rivet.radius_m + SPARE_M),
			roundi(rad_to_deg(out.angle())),
			int(was.parryable),
			_wave
		]
	)


func _read(arena: CombatArena, h: Fighter) -> Attack:
	if not h.alive():
		return null
	var a: Attack = Attack.new()
	var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
	if brain != null:
		if brain.phase < 10:
			return null
		var mind: SquadMind = arena.squad_ai.minds[h.id]
		var first: bool = brain.lands_at >= arena.tick
		var w: EnemyWeapon = mind.agent.arch.weapon if first else mind.agent.arch.alt_weapon
		a.kind = w.id
		a.due = brain.lands_at if first else arena.tick + h.swing_left
		a.reach = w.reach_m if not first else 2.0
		return a if first or h.swing_left > 0 else null
	var tell: StanceTell = StanceTell.of(arena, h)
	if tell == null:
		return null
	a.kind = tell.weapon
	a.due = arena.tick + tell.left
	a.reach = tell.reach_m
	a.parryable = tell.parryable
	return a


func _note_rounds(arena: CombatArena) -> void:
	var live: Dictionary[Shot, Vector2] = {}
	for s: Shot in arena.shots:
		if s.from_rivet:
			continue
		live[s] = s.pos
		if not _rounds.has(s):
			_launches += 1
			_note_salvo(s, arena.tick)
	for s: Shot in _rounds:
		if live.has(s):
			continue
		var gap: float = (
			Geometry2D
			. get_closest_point_to_segment(arena.rivet.pos, _rounds[s], s.pos)
			. distance_to(arena.rivet.pos)
		)
		if gap <= ROUND_NEAR_M:
			var back: Vector2 = -s.vel
			var big: bool = s.size != Shot.SMALL or EnemyRounds.is_blast(s)
			_shots.append(
				[arena.tick, String(s.weapon), roundi(rad_to_deg(back.angle())), int(big)]
			)
	_rounds = live


func _note_salvo(s: Shot, tick: int) -> void:
	if tick - _last_round.get(s.shooter_id, -SALVO) >= SALVO:
		_salvos[String(s.weapon)] = _salvos.get(String(s.weapon), 0) + 1
	_last_round[s.shooter_id] = tick


func _note_winch(arena: CombatArena, h: Fighter) -> void:
	var brain: WinchBrain = NewFoes.brain_for(arena, h) as WinchBrain
	if brain == null:
		return
	var was: int = _winch.get(h.id, NewFoeBrain.P_STALK)
	_winch[h.id] = brain.phase
	if brain.phase == was:
		return
	_hooks["thrown"] += int(brain.phase == WinchBrain.P_THROW)
	_hooks["caught"] += int(brain.phase == WinchBrain.P_REEL)


func to_dict() -> Dictionary:
	return {
		"schema": "gtai.n43-beats/1",
		"attacks": _attacks,
		"rounds": _shots,
		"launched": _launches,
		"parries": _parries,
		"blocks": _blocks,
		"hits": _hits,
		"fight": _fight,
		"phases": _phases,
		"stalls": _stalls,
		"salvos": _salvos,
		"foe_hits": _foe_hits,
		"hooks": _hooks,
		"rests": _rests,
	}
