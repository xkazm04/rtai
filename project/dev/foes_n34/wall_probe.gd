extends "res://dev/gauntlet/gauntlet.gd"
## n34 foes F3: the gauntlet with a read-only riot-wall observer after every headless tick.
## --wall-out=<abs json> (gtai.foes-wall/1): in-slot share (within 1 m of the slot assigned this
## tick, swings and rounds excluded, as n33's count_wall), why the rest miss, ticks the whole rank
## is in slot, and stalls: a riot cop out of its slot that moved < 0.3 m over the last second.
## The run itself is unchanged (the observer reads only).

const OUT_FLAG: String = "--wall-out"
const STALL_WINDOW: int = 60
const STALL_MOVE_M: float = 0.3
const SLOT_M: float = 1.0

var _out: String = ""
var _eligible: int = 0
var _placed: int = 0
var _miss: Dictionary[String, int] = {"no_slot": 0, "blocked": 0, "near": 0, "far": 0}
var _rank_ticks: int = 0
var _intact_ticks: int = 0
var _err_sum: float = 0.0
var _trail: Dictionary[int, PackedVector2Array] = {}
var _stall: Dictionary[int, int] = {}
var _stall_max: int = 0
var _stall_over_3s: int = 0
var _stall_worst: Dictionary = {}


func _invalid_arg(args: ArenaArgs) -> String:
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag != OUT_FLAG:
			rest.values[flag] = args.values[flag]
	_out = args.text(OUT_FLAG)
	if not _out.is_absolute_path():
		return "%s=%s" % [OUT_FLAG, _out]
	return super._invalid_arg(rest)


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_count(session.stage.arena)
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			_result_path = ""
			break
	_write()
	var written: bool = _finish()
	get_tree().quit(0 if waves.done and written else 1)


func _count(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	var alive: Array[Fighter] = []
	for h: Fighter in arena.hostiles:
		if h.alive() and h.archetype == &"riot_cop" and squad.owns(h):
			alive.append(h)
	if alive.size() < 2:
		_trail.clear()
		_stall.clear()
		return
	var pit: EnemyPit = squad.pit
	var line: FoeSigWall.Line = (
		pit.get_meta(FoeSigWall.LINE) if pit.has_meta(FoeSigWall.LINE) else null
	)
	var counted: int = 0
	var in_slot: int = 0
	for h: Fighter in alive:
		var mind: SquadMind = squad.minds.get(h.id)
		if h.swing_left > 0 or (mind != null and mind.agent.state == EnemyAgent.State.FIRE):
			continue
		counted += 1
		var slot: Vector2 = Vector2.INF
		if line != null and line.tick == arena.tick and line.slots.has(h.id):
			slot = line.slots[h.id]
		var why: String = _why(h, slot, arena)
		if why.is_empty():
			in_slot += 1
		else:
			_miss[why] += 1
		_track(h, slot, why, arena.tick)
	_eligible += counted
	_placed += in_slot
	if counted >= 2:
		_rank_ticks += 1
		_intact_ticks += int(in_slot == counted)


func _why(h: Fighter, slot: Vector2, arena: CombatArena) -> String:
	if not slot.is_finite():
		return "no_slot"
	var d: float = h.pos.distance_to(slot)
	_err_sum += d
	if d <= SLOT_M:
		return ""
	if not arena.guard_map.clear_line(h.pos, slot):
		return "blocked"
	return "near" if d <= 3.0 else "far"


func _track(h: Fighter, slot: Vector2, why: String, tick: int) -> void:
	var trail: PackedVector2Array = _trail.get(h.id, PackedVector2Array())
	@warning_ignore("return_value_discarded")
	trail.push_back(h.pos)
	if trail.size() > STALL_WINDOW:
		trail.remove_at(0)
	_trail[h.id] = trail
	var stuck: bool = (
		slot.is_finite()
		and why != ""
		and trail.size() == STALL_WINDOW
		and trail[0].distance_to(h.pos) < STALL_MOVE_M
	)
	var run_ticks: int = _stall.get(h.id, 0) + 1 if stuck else 0
	_stall[h.id] = run_ticks
	if run_ticks == 180 - STALL_WINDOW:
		_stall_over_3s += 1
	if run_ticks > _stall_max:
		_stall_max = run_ticks
		_stall_worst = {"tick": tick, "id": h.id, "wave": run.wave, "x": h.pos.x, "y": h.pos.y}


func _write() -> void:
	var out: Dictionary = {
		"schema": "gtai.foes-wall/1",
		"seed": run.seed,
		"eligible": _eligible,
		"in_slot": _placed,
		"miss": _miss,
		"slot_err_sum_m": _err_sum,
		"rank_ticks": _rank_ticks,
		"intact_ticks": _intact_ticks,
		# A stall is counted after the 1 s window, so its length is run + window.
		"stall_max_ticks": _stall_max + (STALL_WINDOW if _stall_max > 0 else 0),
		"stalls_over_3s": _stall_over_3s,
		"stall_worst": _stall_worst,
	}
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(_out.get_base_dir())
	var file: FileAccess = FileAccess.open(_out, FileAccess.WRITE) if dir_error == OK else null
	if file == null or not file.store_string(JSON.stringify(out, "  ", true) + "\n"):
		Log.error("foes-wall", "cannot write %s" % _out)
		return
	file.close()
