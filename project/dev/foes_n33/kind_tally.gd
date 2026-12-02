extends RefCounted
## n33 foes: reads every living gauntlet squad member after each tick and gives it ONE behaviour
## class (kind_class.gd), tallied per archetype (kind_row.gd). Read-only: no RNG, no sim writes,
## no counted queries (not sight_line, not boxes_near); signals are only listened to.

const Classes = preload("res://dev/foes_n33/kind_class.gd")
const Row = preload("res://dev/foes_n33/kind_row.gd")
const Damage = preload("res://dev/foes_n33/kind_damage.gd")
const Tracks = preload("res://dev/foes_n33/kind_tracks.gd")
const Rush = preload("res://dev/foes_n33/kind_rush.gd")
const SCHEMA: String = "gtai.foes-kinds/1"


class Foe:
	extends RefCounted
	var uid: int = 0
	var kind: StringName = &""
	var melee: bool = false
	var spawn: int = 0
	var death: int = -1
	var first_rel: int = -1
	var last_pos: Vector2 = Vector2.ZERO
	var before: EnemyAgent.State = EnemyAgent.State.ENGAGE
	var done: bool = false
	var fx: int = 0
	var samples: Array = []


var damage: Damage = Damage.new()
var rush: Rush = Rush.new()
var tracks: Tracks = null
var _run: GauntletRun
var _ghost: ReactTable = ReactTable.shipped()
var _rivet_id: int = -1
var _foes: Dictionary[int, Foe] = {}
var _rows: Dictionary[StringName, Row] = {}
var _killer: Dictionary[int, int] = {}
var _kill_weapon: Dictionary[int, StringName] = {}
var _ticks: int = 0


func _init(run: GauntletRun, with_tracks: bool) -> void:
	_run = run
	tracks = Tracks.new() if with_tracks else null


func on_killed(killer_id: int, victim_id: int, _kind: StringName) -> void:
	_killer[victim_id] = killer_id


func on_kill_landed(
	victim: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	_kill_weapon[victim.id] = weapon


func on_struck(victim: Fighter, _dir: Vector2, _lethal: bool, weapon: StringName) -> void:
	if victim.id == _rivet_id:
		damage.note_struck(weapon)


func observe(stage: ArenaStage) -> void:
	var arena: CombatArena = stage.arena
	var squad: ArenaSquad = arena.squad_ai
	_rivet_id = arena.rivet.id
	if tracks != null:
		tracks.observe(stage)
	if squad == null:
		return
	_ticks += 1
	rush.tick = arena.tick
	var seen: Dictionary[int, bool] = {}
	var alive: Dictionary[StringName, bool] = {}
	var strikers: Array[StringName] = []
	for h: Fighter in arena.hostiles:
		if not squad.owns(h) or not squad.minds.has(h.id):
			continue
		var mind: SquadMind = squad.minds[h.id]
		var foe: Foe = _foes.get(h.id, null)
		if foe == null:
			foe = _enroll(h, mind, arena)
		seen[h.id] = true
		if foe.done:
			continue
		if not h.alive():
			_retire(foe, arena, true)
			continue
		alive[foe.kind] = true
		if _sample(foe, mind, h, arena) and foe.melee:
			strikers.append(foe.kind)
	for foe: Foe in _foes.values():
		if not foe.done and not seen.has(foe.uid):
			_retire(foe, arena, _kill_weapon.has(foe.uid))
	rush.settle(damage.settle(arena.rivet.hp, strikers, alive, _rows))


## Tallies one living member's tick; true when it released a shot or strike.
func _sample(foe: Foe, mind: SquadMind, h: Fighter, arena: CombatArena) -> bool:
	var row: Row = _rows[foe.kind]
	var tick: int = arena.tick
	var rivet: Vector2 = arena.rivet.pos
	var step: Vector2 = h.pos - foe.last_pos
	foe.last_pos = h.pos
	var stunned: bool = tick < mind.stun_until
	var rel: bool = not stunned and Classes.released(mind, h, tick, foe.before)
	foe.before = mind.agent.state
	var cls: String = "hold" if stunned else Classes.classify(mind, h, rel, step, rivet)
	row.alive_ticks += 1
	row.stun_ticks += int(stunned)
	row.side_ticks += int(cls in ["close", "back", "flank"] and Classes.sideways(step, h, rivet))
	row.counts[cls] += 1
	row.note_distance(h.pos.distance_to(rivet))
	rush.sample(row, mind.agent.arch, h, rivet, rel)
	row.close_strikes += int(arena.squad_ai.gaits.close.blow_tick(h.id) == tick)
	if rel:
		row.releases += 1
		foe.fx = 1
		if foe.first_rel < 0:
			foe.first_rel = tick
			row.first_s.append(snappedf((tick - foe.spawn) * SimClock.TICK_DT, 0.01))
	if tracks != null and tick % Tracks.STEP == 0:
		foe.samples.append([tick, snappedf(h.pos.x, 0.01), snappedf(h.pos.y, 0.01), cls, foe.fx])
		foe.fx = 0
	return rel


func _enroll(h: Fighter, mind: SquadMind, arena: CombatArena) -> Foe:
	var foe: Foe = Foe.new()
	var arch: EnemyRoster.Archetype = mind.agent.arch
	foe.uid = h.id
	foe.kind = arch.id
	foe.melee = arch.weapon.melee or arch.alt_weapon != null
	foe.spawn = arena.tick
	foe.last_pos = h.pos
	foe.before = mind.agent.state
	if not _rows.has(foe.kind):
		_rows[foe.kind] = Row.new()
	_rows[foe.kind].n += 1
	damage.learn(arch, h)
	_foes[h.id] = foe
	return foe


func _retire(foe: Foe, arena: CombatArena, dead: bool) -> void:
	foe.done = true
	rush.retire(foe.uid, dead)
	var row: Row = _rows[foe.kind]
	row.never_released += int(foe.first_rel < 0)
	if not dead:
		row.removed += 1
		foe.death = arena.tick
		return
	foe.death = arena.tick
	row.life_s.append(snappedf((foe.death - foe.spawn) * SimClock.TICK_DT, 0.01))
	var cause: String = _cause(foe.uid)
	row.causes[cause] = row.causes.get(cause, 0) + 1
	row.death_m.append(snappedf(foe.last_pos.distance_to(arena.rivet.pos), 0.01))


func _cause(uid: int) -> String:
	var weapon: StringName = _kill_weapon.get(uid, &"")
	if weapon == &"" or _killer.get(uid, _rivet_id) != _rivet_id:
		return "other"
	return "ghost" if _ghost.ghost_wound(weapon) != &"" else String(weapon)


func to_dict() -> Dictionary:
	var kinds: Dictionary = {}
	for foe: Foe in _foes.values():
		if not foe.done:
			_rows[foe.kind].survived += 1
			_rows[foe.kind].never_released += int(foe.first_rel < 0)
	for k: StringName in _rows:
		kinds[String(k)] = _rows[k].to_dict()
	return {
		"schema": SCHEMA,
		"seed": _run.seed,
		"profile": String(_run.profile),
		"controls": String(_run.controls),
		"wave_reached": _run.wave,
		"alive": _run.alive,
		"death_wave": -1 if _run.alive else _run.death_wave,
		"ticks": _ticks,
		"tick_hz": SimClock.TICK_RATE,
		"unattributed_damage": snappedf(damage.unattributed, 0.001),
		"kinds": kinds,
	}


func track_foes() -> Array:
	var out: Array = []
	for foe: Foe in _foes.values():
		var one: Dictionary = {"uid": foe.uid, "kind": String(foe.kind), "spawn": foe.spawn}
		one.merge({"death": foe.death, "s": foe.samples})
		out.append(one)
	return out
