extends "res://dev/cast/cast_lineup.gd"
## Staged marks and intent, live feed, damage and LOD. One tick per frame under --fixed-fps 60.
## GTAI_ACTING_TRACE writes the pose visible AFTER frame_pre_draw, including planted feet.

const KNOWN_FLAGS: PackedStringArray = [
	"--pitch", "--ticks", "--cut", "--matte", "--turn", "--four"
]
const CYCLE: int = 180
const STRIKE: int = 76
const IMPACT: int = 121
const DUE: int = 129
const STEP_M: float = 0.045
const TURRET: StringName = &"sentry_turret"
const FRONT: Array[Vector2] = [Vector2.ONE, Vector2(-1, 1), Vector2.RIGHT, Vector2.LEFT]
const BACK: Array[Vector2] = [Vector2(1, -1), -Vector2.ONE, Vector2.DOWN, Vector2.UP]
const FACES: Array[Vector2] = FRONT + BACK

var _cast: Array[Fighter] = []
var _trace: ActingTrace = ActingTrace.new()
var _frame: int = -1
var _ticks: int
var _cut: int
var _quartet: bool
var _turn: bool


func _ready() -> void:
	_board.free()
	var args: ArenaArgs = ArenaArgs.parse()
	_pitch = args.text("--pitch", "55").to_int()
	_ticks = args.text("--ticks", "1440").to_int()
	_cut = args.text("--cut", "-1").to_int()
	_quartet = args.has("--four")
	_turn = args.has("--turn")
	_ppm = 32
	if _pitch not in [0, 55, 70] or _ticks <= 0 or _cut >= _ticks:
		_fail("use pitch 0, 55 or 70 and cut < ticks")
		return
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	ViewMode.select("top" if _pitch == 0 else "combo")
	if _pitch > 0:
		ViewMode.shared().set_pitch(float(_pitch))
		ViewMode.shared().art = "p%d" % _pitch
	var host: ArenaRigs = _open_wave()
	if host == null:
		_fail("no arena cast")
		return
	_stage(args.text("--matte", "dark"))
	if not _trace.open(host, _pitch):
		_fail("could not write GTAI_ACTING_TRACE")
		return
	process_priority = RigTickOrder.WORLD_FIRST
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_sample)


## The top view deliberately has no RigCastShadows layer.
func _studio() -> bool:
	return super._studio() or _pitch == 0


func _stage(matte: String) -> void:
	# The portrait studio is away from the street. Give it a road or the first dead frame
	# lands at the real nearest kerb, thousands of pixels outside this camera.
	if _cut >= 0:
		_session.street.rest = GauntletRest.new(Rect2(MARK - Vector2(30, 30), Vector2(60, 60)), [])
		_session.kills_hook.kills.push_out = Callable()
	for node: Node in _view.print_stage.actor_layer().get_children():
		if node is ColorRect and (node as ColorRect).z_index == -4096:
			(node as ColorRect).color = CastPlate.PAPER if matte == "day" else Color("292728")
	for parked: Fighter in _arena.hostiles:
		parked.pos = PARK
	var stage: GauntletCombat = _arena as GauntletCombat
	stage.note_roster(&"gauntlet", StreetPerformance.LEADS)
	stage.wave_live = true
	_view.hud_view.visible = false
	_arena.rivet.pos = MARK + Vector2(0, 11)
	_arena.rivet.facing = Vector2.UP
	var ids: Array[StringName] = StreetPerformance.LEADS + StreetPerformance.OTHERS
	ids.append(TURRET)
	if NewFoes.on():
		ids.append_array(NewFoes.KINDS)
	for i: int in 4 if _quartet else ids.size():
		var h: Fighter = _arena.squad_ai.spawn_member(_arena, _mark(i), ids[i])
		@warning_ignore("return_value_discarded")
		_arena.squad_ai.mind_for(h)
		_cast.append(h)


func _mark(i: int) -> Vector2:
	if i < 4:
		return MARK + Vector2((i - 1.5) * (8.0 if _quartet else 5.0), -4.5)
	if i < 9:
		return MARK + Vector2((i - 6) * 5.0, 0)
	return MARK + Vector2((i - 10.5) * 5.0, 4.5)


func _process(_delta: float) -> void:
	_frame += 1
	if _frame >= _ticks:
		set_process(false)
		get_tree().quit()
		return
	_clock.complete_tick()
	_arena.tick = _clock.tick()
	if _cut >= 0:
		_session.stage.tick = _arena.tick
		_session.kills_hook.step(_session.stage, _arena.tick)
	for i: int in _cast.size():
		var h: Fighter = _cast[i]
		if h.alive():
			_direct(h, i, _frame % CYCLE)
			if _frame == _cut:
				_damage(h, true)


func _direct(h: Fighter, i: int, t: int) -> void:
	var sector: int = floori(float(_frame) / CYCLE) % FACES.size()
	h.facing = FACES[sector].normalized()
	h.pos = _mark(i) if h.archetype == TURRET else _mark(i) + h.facing * _travel(t)
	# The second impact stops the turn over a fixed mark. Mirror each pass.
	if _turn and h.archetype != TURRET:
		var turn: float = smoothstep(103.0, 130.0, float(mini(t, IMPACT)))
		turn *= 1.0 - smoothstep(130.0, 140.0, float(t))
		h.facing = h.facing.rotated(turn * PI * (-1.0 if sector % 2 else 1.0))
	var agent: EnemyAgent = _arena.squad_ai.mind_for(h).agent
	agent.pos = h.pos
	agent.facing = h.facing
	var wind: int = agent.arch.telegraph_ticks
	# The second wind-up is cancelled. Never start it on the first action or its release.
	var left: int = STRIKE - t if t < 96 else DUE - t
	if left > wind or left < 1 or t >= IMPACT:
		left = 0
	agent.token = left > 0
	agent.state = EnemyAgent.State.WINDUP if left > 0 else EnemyAgent.State.ENGAGE
	h.tell_left = 0
	h.swing_left = 0
	if h.archetype in RangedTell.STREET:
		RangedTell.set_due(h, _arena.tick, _arena.tick + left, wind)
	elif agent.melee():
		h.swing_left = left
		if left > 0:
			h.swing_tick = _arena.tick + left - wind
	else:
		h.tell_left = left
	if t == STRIKE:
		agent.state = EnemyAgent.State.FIRE
		agent.shot_tick = _arena.tick
	_new_pose(h, t, left)
	if t == IMPACT:
		_damage(h, false)


## A stop after a short stride, then the first step out of a hit. Return to the same
## mark facing forward next pass. Facing flips only while stationary.
func _travel(t: int) -> float:
	return clampi(mini(t - 18, 170 - t), 0, 30) * STEP_M


func _new_pose(h: Fighter, t: int, left: int) -> void:
	var brain: NewFoeBrain = NewFoes.brain_for(_arena, h)
	if brain == null:
		return
	brain.aim = h.facing
	brain.now = _arena.tick
	brain.pose = NewFoeBrain.WALK
	if left > 0:
		brain.pose = NewFoeBrain.TELL_A
		brain.until = _arena.tick + left
	elif t >= STRIKE and t < STRIKE + 10:
		brain.pose = NewFoeBrain.STRIKE_A
	elif t >= STRIKE + 10 and t < STRIKE + 18:
		brain.pose = NewFoeBrain.RECOVER


func _damage(h: Fighter, lethal: bool) -> void:
	_arena.hit_dir = -h.facing
	_arena.hit_at = h.pos
	_arena.damage(h, 100000.0 if lethal else 0.05, _arena.rivet.id, &"pistol")
	_arena.struck.emit(h, _arena.hit_dir, not h.alive(), &"pistol")


func _sample() -> void:
	if _frame >= 0 and _frame < _ticks:
		_trace.write(_frame, _arena, _cast)


func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_sample):
		RenderingServer.frame_post_draw.disconnect(_sample)
	_trace.close()
	if _session != null:
		_session.close()
