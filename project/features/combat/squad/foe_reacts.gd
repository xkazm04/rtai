class_name FoeReacts
extends RefCounted
## `--squad-reads=on` (default off): rank-and-file foes answer what Rivet's hands do, the tick they
## see it (RivetRead, fed by StagePilot), not on the 12-tick plan. Three reactions, each a row of
## the archetype's enemies.json `reacts`, each with its own cooldown and a chance drawn from the
## foe's own seeded stream (drawn only when a trigger fires, so a quiet fight draws nothing):
##   punish  Rivet's swing ended without a hit, foe in range -> it may attack now (token and
##           cooldown granted for a short window; the attack keeps its own tell);
##   evade   Rivet winds up at a foe in range -> it side-steps, or a shield carrier braces;
##   push    Rivet is reloading, foe in range -> it closes (mind.press tightens its ring).
## A stunned foe never gets here (ArenaSquad.step returns first); one already telegraphing does
## not evade. Off = no row is read and the squad is untouched.

const FLAG: String = "--squad-reads"
const STEP_TICKS: int = 12
const FACING_COS: float = 0.5
const BRACE_TICKS: int = 24


class Mem:
	extends RefCounted
	var draws: int = 0
	var punish_until: int = 0
	var punish_ok: int = 0
	var evade_ok: int = 0
	var dodge_left: int = 0
	var dodge_vel: Vector2 = Vector2.ZERO
	var brace: bool = false
	var was_winding: bool = false
	var was_pushed: bool = false
	## This tick (set by step): the foe's distance to Rivet and the arena tick.
	var dist: float = 0.0
	var tick: int = 0
	## mind.press as the lab left it, and what this class last wrote (see _push).
	var base: float = 0.0
	var last: float = 0.0


var enabled: bool = false
## Reactions that fired, by id (punish, evade, push): the measurement's first number.
var fired: Dictionary[StringName, int] = {}

## archetype id -> its reacts row (tests tune it).
var rows: Dictionary[StringName, FoeReactRow] = {}
var _mem: Dictionary[int, Mem] = {}


## How many times `id` fired.
func count_of(id: StringName) -> int:
	return fired.get(id, 0)


static func shipped() -> FoeReacts:
	return from_table(LaunchArgs.value(FLAG) == "on")


static func from_table(on: bool) -> FoeReacts:
	var r: FoeReacts = FoeReacts.new()
	r.enabled = on
	if not on:
		return r
	var t: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	for raw: Variant in t.array(t.raw, "archetypes"):
		var row: Dictionary = raw if raw is Dictionary else {}
		if row.has("reacts"):
			r.rows[StringName(t.text(row, "id"))] = FoeReactRow.from_row(t, t.object(row, "reacts"))
	return r


## True when the foe spends this tick in a reaction (a sidestep or a brace): the caller skips the
## rest of its step.
func step(
	mind: SquadMind, h: Fighter, arena: CombatArena, pit: EnemyPit, map: GuardRouteMap
) -> bool:
	var row: FoeReactRow = (
		rows.get(mind.agent.arch.id) if enabled and arena.tick >= mind.fallen_until else null
	)
	var read: RivetRead = RivetRead.of(arena) if row != null else null
	if read == null:
		return false
	var e: EnemyAgent = mind.agent
	var m: Mem = _memory(h.id)
	m.dist = e.pos.distance_to(pit.rivet_pos)
	m.tick = arena.tick
	_push(mind, row, read, m)
	_punish(mind, h, row, read, m)
	var start: bool = read.winding and not m.was_winding
	m.was_winding = read.winding
	if start and _wants_evade(row, m, h, arena):
		_begin_evade(row, m, e, pit, map)
	return _evade(m, mind, h, pit, map)


## Reload push: while Rivet reloads with the foe in range its ring tightens by `press`, added to
## mind.press without losing a lab's own value (the lab rewrites mind.press each tick).
func _push(mind: SquadMind, row: FoeReactRow, read: RivetRead, m: Mem) -> void:
	if not is_equal_approx(mind.press, m.last):
		m.base = mind.press
	var on: bool = read.reloading and row.push_m > 0.0 and m.dist <= row.push_m
	m.last = m.base + (row.push_press if on else 0.0)
	mind.press = m.last
	if on and not m.was_pushed:
		_count(&"push")
	m.was_pushed = on


func _memory(id: int) -> Mem:
	if not _mem.has(id):
		_mem[id] = Mem.new()
		_mem[id].draws = id * 7919
	return _mem[id]


func _count(id: StringName, yes: bool = true) -> void:
	if yes:
		fired[id] = count_of(id) + 1


func _punish(mind: SquadMind, h: Fighter, row: FoeReactRow, read: RivetRead, m: Mem) -> void:
	var e: EnemyAgent = mind.agent
	if row.punish_m <= 0.0:
		return
	if m.tick < m.punish_until and (h.swing_left > 0 or h.burst_left > 0):
		m.punish_until = 0
	if read.began(RivetRead.WHIFF) and m.tick >= m.punish_ok and e.sees and m.dist <= row.punish_m:
		m.punish_ok = m.tick + row.punish_cooldown
		if _draw(m) < row.punish_chance:
			m.punish_until = m.tick + row.punish_window
			e.cooldown = 0
			h.cooldown = 0
			_count(&"punish")
	if m.tick < m.punish_until and mind.motion != EnemyAgent.State.PANIC:
		e.token = true


func _wants_evade(row: FoeReactRow, m: Mem, h: Fighter, arena: CombatArena) -> bool:
	if row.evade_mode == &"" or m.dist > row.evade_m or m.tick < m.evade_ok:
		return false
	if h.swing_left > 0 or h.burst_left > 0 or m.dodge_left > 0:
		return false
	if arena.rivet.facing.dot((h.pos - arena.rivet.pos).normalized()) < FACING_COS:
		return false
	m.evade_ok = m.tick + row.evade_cooldown
	return _draw(m) < row.evade_chance


## A repeatable 0..1 draw from the foe's own counter (no global RNG; same fight, same draws).
func _draw(m: Mem) -> float:
	m.draws += 1
	return float(hash(Vector2i(m.draws, m.tick)) & 0xffff) / 65536.0


func _begin_evade(
	row: FoeReactRow, m: Mem, e: EnemyAgent, pit: EnemyPit, map: GuardRouteMap
) -> void:
	var away: Vector2 = (e.pos - pit.rivet_pos).normalized()
	m.brace = row.evade_mode == FoeReactRow.BRACE
	m.dodge_left = BRACE_TICKS if m.brace else STEP_TICKS
	m.dodge_vel = Vector2.ZERO
	if not m.brace:
		var side: Vector2 = away.orthogonal() * (1.0 if _draw(m) < 0.5 else -1.0)
		var speed: float = row.evade_step_m / (STEP_TICKS * SimClock.TICK_DT)
		if not map.clear_line(e.pos, e.pos + side * row.evade_step_m):
			side = -side
		m.dodge_vel = side * speed
	_count(&"evade")


func _evade(m: Mem, mind: SquadMind, h: Fighter, pit: EnemyPit, map: GuardRouteMap) -> bool:
	if m.dodge_left <= 0:
		return false
	m.dodge_left -= 1
	var e: EnemyAgent = mind.agent
	var to: Vector2 = pit.rivet_pos - e.pos
	if m.brace:
		e.vel = Vector2.ZERO
		if to.length() > 0.001:
			e.facing = to.normalized()
	else:
		var next: Vector2 = e.pos + m.dodge_vel * SimClock.TICK_DT
		if map.region().has_point(next) and map.clear_line(e.pos, next):
			EnemyMotor.dash(e, m.dodge_vel, pit)
		EnemyMotor.turn_toward(e, to)
	h.pos = e.pos
	h.facing = e.facing
	return true
