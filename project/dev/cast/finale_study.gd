extends "res://dev/cast/cast_lineup.gd"
## Staged lethal contacts at full scale. Use live roster, selectors, reactions, death and decay.
## Each mark gets a real fighter, a short approach, a committed tell or an interrupted tell.
## The source is injected at the arena damage boundary, not a projectile or a playthrough.
const HIT: int = 36
const DIRECTIONS: Array[Vector2] = [
	Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2.RIGHT, Vector2.LEFT
]

var _host: ArenaRigs
var _cast: Array[Fighter] = []
var _rows: Array[Dictionary] = []
var _readout: FinaleReadout = FinaleReadout.new()
var _frame: int = -1
var _length: int
var _hook: BrutalityHook


func _ready() -> void:
	_board.free()
	_out = OS.get_environment("GTAI_STUDY")
	if not _out.is_absolute_path():
		_fail("GTAI_STUDY must be an absolute path")
		return
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_out + ".json"))
	var rows: Array = spec.rows
	_rows.assign(rows)
	_pitch = str(spec.pitch).to_int()
	_length = str(spec.length).to_int()
	var isolate: bool = spec.get("body_only", false)
	_ppm = 32
	var opened: bool = _readout.open(_out + ".jsonl", HIT, isolate)
	if not opened or _pitch not in [55, 70] or _rows.size() != 13:
		_fail("bad pitch, cast or output")
		return
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	ViewMode.select("combo")
	ViewMode.shared().set_pitch(float(_pitch))
	ViewMode.shared().art = "p%d" % _pitch
	_host = _open_wave()
	if _host == null or _session.kills_hook == null:
		_fail("need arena cast and kill feed")
		return
	_prepare()
	process_priority = RigTickOrder.WORLD_FIRST
	_readout.bind(_session, _host, _cast)


func _prepare() -> void:
	_session.street.rest = GauntletRest.new(Rect2(MARK - Vector2(30, 30), Vector2(60, 60)), [])
	_hook = _session.kills_hook
	_hook.kills.push_out = Callable()
	for node: Node in _view.print_stage.actor_layer().get_children():
		if node is ColorRect and (node as ColorRect).z_index == -4096:
			(node as ColorRect).color = Color("#45484a")
	for other: Fighter in _arena.hostiles:
		other.pos = PARK
	var stage: GauntletCombat = _arena as GauntletCombat
	stage.run.begin_wave({})
	stage.wave_live = true
	_arena.rivet.pos = MARK + Vector2(0, 16)
	if _host.ghost_view != null:
		_host.ghost_view.hud.hide()
	_view.hud_view.visible = false
	for i: int in _rows.size():
		var row: Dictionary = _rows[i]
		var h: Fighter = _arena.squad_ai.spawn_member(
			_arena, _mark(i), StringName(str(row.actor_kind))
		)
		@warning_ignore("return_value_discarded")
		_arena.squad_ai.mind_for(h)
		_cast.append(h)
		_readout.cases[h.id] = row


func _mark(i: int) -> Vector2:
	if i < 4:
		return MARK + Vector2((i - 1.5) * 7.5, -5.4)
	if i < 9:
		return MARK + Vector2((i - 6) * 7.5, 0)
	return MARK + Vector2((i - 10.5) * 7.5, 5.4)


func _process(_delta: float) -> void:
	_frame += 1
	_readout.frame = _frame
	if _frame >= _length:
		set_process(false)
		get_tree().quit()
		return
	_clock.complete_tick()
	_arena.tick = _clock.tick()
	_session.stage.tick = _arena.tick
	_hook.step(_session.stage, _arena.tick)
	for i: int in _cast.size():
		var h: Fighter = _cast[i]
		if h.alive() and _frame < HIT:
			_direct(h, i)
		if _frame == HIT:
			_land(h, StringName(str(_rows[i].proposed_action)), i)


func _direct(h: Fighter, i: int) -> void:
	var start: String = _rows[i].start
	h.facing = DIRECTIONS[str(_rows[i].sector).to_int()].normalized()
	var stationary: bool = h.archetype == &"sentry_turret"
	var moving: bool = start in ["moving", "scanning"]
	if stationary and moving:
		h.facing = h.facing.rotated(0.018 * (_frame - HIT))
	var travel: float = mini(_frame - HIT + 1, 0) * 0.051 if moving and not stationary else 0.0
	h.pos = _mark(i) + h.facing * travel
	var ai: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	ai.pos = h.pos
	ai.facing = h.facing
	ai.vel = h.facing * 3.06 if moving and not stationary else Vector2.ZERO
	var wind: int = ai.arch.telegraph_ticks
	var left: int = HIT + 3 - _frame
	if moving or left > wind or (start == "interrupted" and _frame >= HIT - 5):
		left = 0
	_cue(h, ai, left, wind)
	if start == "interrupted" and _frame == HIT - 5:
		_arena.hit_dir = -h.facing
		_arena.hit_at = h.pos
		_arena.damage(h, 0.05, _arena.rivet.id, &"pistol")
		_arena.struck.emit(h, _arena.hit_dir, false, &"pistol")


func _cue(h: Fighter, ai: EnemyAgent, left: int, wind: int) -> void:
	h.tell_left = 0
	h.swing_left = 0
	if h.archetype in RangedTell.STREET:
		RangedTell.set_due(h, _arena.tick, _arena.tick + left, wind)
	elif ai.melee():
		h.swing_left = left
		if left > 0:
			h.swing_tick = _arena.tick + left - wind
	else:
		h.tell_left = left
	var brain: NewFoeBrain = NewFoes.brain_for(_arena, h)
	if brain != null:
		brain.aim = h.facing
		brain.now = _arena.tick
		brain.pose = NewFoeBrain.TELL_A if left > 0 else NewFoeBrain.WALK
		brain.until = _arena.tick + left


func _land(h: Fighter, action: StringName, i: int) -> void:
	_arena.hit_dir = Vector2(-1.0 if i % 2 == 0 else 1.0, 0.18).normalized()
	_arena.hit_at = h.pos - _arena.hit_dir * h.radius_m
	if action == &"assault_rifle":
		action = &"assault-rifle"
	var kind: StringName = &"shot"
	if action in [&"rocket_launcher", &"mini_nuke"]:
		kind = &"blown"
	if action in [&"burn", &"molotov"]:
		if action == &"molotov":
			_arena.struck.emit(h, _arena.hit_dir, false, action)
		action = &"burn"
		kind = &"burned"
	var source: RobotFinish = _electric(action)
	if source != null and source.contact(_arena, h) != RobotFinish.Effect.NORMAL:
		var mode: RobotFinish.Effect = source.contact(_arena, h)
		if mode == RobotFinish.Effect.OVERLOAD:
			source.apply(_arena, h, _arena.rivet.id, 0.0, mode)
			mode = source.contact(_arena, h)
			_readout.cases[h.id]["secondary"] = "primed"
		source.apply(_arena, h, _arena.rivet.id, 100000.0, mode)
	else:
		_arena.damage(h, 100000.0, _arena.rivet.id, action, kind)
	_arena.struck.emit(h, _arena.hit_dir, not h.alive(), action)


static func _electric(id: StringName) -> RobotFinish:
	if id == &"electro_gun":
		var t: DataTable = DataTable.open(RobotFinish.BOLT_TABLE, RobotFinish.BOLT_SCHEMA)
		return RobotFinish.from_row(t, t.object(t.raw, "electro_gun"))
	if id == &"claw_shock":
		return PlayerShock.shipped().finisher
	if id == &"electro_baton":
		return MeleeTable.weapon(id)
	return null


func _exit_tree() -> void:
	_readout.close()
	if _session != null:
		_session.close()
