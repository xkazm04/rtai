extends Node
## Headless and live gauntlet entry. The engine cap allows one simulated hour of street fighting.

## Its own flags (`--seed`, `--bot`, `--result` take this entry's values): every live row of
## data/tables/launch_flags.json is accepted too (FP-1).
const KNOWN_FLAGS: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--result",
	"--waves",
	"--pick-view",
	"--wave-timeout",
	"--pick-hold",
	"--tape",
	"--route",
]
## Ticks the world keeps running after a wave's last kill before the pick cards open: -1 = as long
## as that death needs (LastKillHold), 0 = the old behaviour (cards on the clear tick, world frozen
## behind them), more = a fixed hold. See evidence/n33-fight/01-last-kill.
const PICK_HOLD_TICKS: int = -1
const RUN_TICKS: int = 216000
const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"

@export var camera_ppm: float = 32.0

var pick_hold: int = PICK_HOLD_TICKS

var run: GauntletRun = GauntletRun.new()
var session: GauntletSession
var pilot: GauntletPilot
var waves: GauntletWaves
var view: GauntletView
var hud: GauntletHud
var pick_view: GauntletPickView
var road_view: RouteChoiceView  # n43 run
var cast: ArenaRigs
var ending: RunEnd  # n45 gauntlet-end
var _rockets: GauntletRocketProbe = GauntletRocketProbe.new()
var _result_path: String = ""
var _tape: WaveTape


func _ready() -> void:
	var args: ArenaArgs = TestModeLaunch.attach(self)  # n36 testmenu: the menu's handoff
	var problem: String = _invalid_arg(args)
	if problem != "":
		Log.error("gauntlet", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	run.seed = args.text("--seed", "0").to_int()
	pick_hold = args.text("--pick-hold", str(PICK_HOLD_TICKS)).to_int()
	run.profile = StringName(args.text("--bot", "human"))
	if args.has("--bot"):
		pilot = _bot()
		if pilot == null:
			Log.error("gauntlet", "cannot instantiate %s as GauntletPilot" % BOT_PATH)
			get_tree().quit(1)
			return
	session = _open_street(args)
	if session == null:
		get_tree().quit(1)
		return
	RivetKeepAlive.attach(session.stage.arena.rivet)  # wk03 CB-09: --rivet-floor
	PlayerSettings.shared().apply()  # n36: keep rebinds saved in the test menu
	var picker: GauntletPilot = pilot if pilot != null else GauntletPilot.new()
	picker.configure(run.profile, StringName(args.text("--pick", "random")), run.seed)
	picker.route_policy = StringName(args.text("--route", "random"))
	picker.bind(run, session)
	waves = GauntletWaves.attach(session, run, picker, args.text("--waves", "0").to_int())
	RunMeta.open_run(session, run, waves, args.text("--start-loadout"))  # wk 02
	_arrange(args)
	_tape = WaveTape.attach(WaveCase.from_args(&"gauntlet", run, args), session, waves, args)
	_result_path = args.text("--result")
	if not _result_path.is_empty():
		_rockets.attach(session, waves)
	if DisplayServer.get_name() == "headless":
		_run_headless()
	else:
		_open_view(args.has("--pick-view"))
		FightFrames.attach(self, args, session.world)  # PF-03: --frames, --spans, --perf-hud
		ending = RunEnd.on_street(self, session, pilot == null)


## A dev entry built on this one changes the run here, before the first tick.
func _arrange(_args: ArenaArgs) -> void:
	pass


func _open_street(args: ArenaArgs) -> GauntletSession:
	run.controls = StringName(args.text("--controls", "wheel"))
	run.wave_timeout_s = args.text("--wave-timeout", "0").to_int()
	var street_session: GauntletSession = GauntletSession.open_street(Events, Data, run, pilot)
	if street_session != null and run.wave_timeout_s > 0:
		street_session.street.override_timeout(run.wave_timeout_s)
	return street_session


func _run_headless() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		if pilot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			_result_path = ""
			break
	if not waves.done and session.tick() >= RUN_TICKS:
		Log.error("gauntlet", "headless tick cap reached before run ended")
	var written: bool = _finish()
	get_tree().quit(0 if waves.done and written else 1)


func _process(_delta: float) -> void:
	if session != null and waves != null and waves.done and ending == null:
		TestModeLaunch.leave(self, 0 if _finish() else 1)


func _physics_process(_delta: float) -> void:
	if session == null or waves.done:
		if session != null and ending != null:
			ending.step()
		return
	var holding: bool = pick_view != null and pick_view.holding()
	if not waves.choosing() or holding:
		session.world.loop().frame(SimClock.TICK_DT)
		if holding:
			pick_view.hold_step()
	elif road_view != null and pilot != null and waves.pending.is_empty():
		road_view.advance()
	elif pick_view != null and pilot != null:
		pick_view.advance()


func _open_view(film: bool) -> void:
	if film:
		ViewMode.select("tilt70")
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	add_child(session.world)
	# A human clear can occur on any tick. Check for its modal before each 60 Hz step.
	waves.manual_picks = pilot == null or film
	session.world.set_process(not waves.manual_picks)
	set_physics_process(waves.manual_picks)
	view = GauntletView.new(session.street)
	view.px_per_m = camera_ppm
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	@warning_ignore("return_value_discarded")
	StageAudio.attach(self, session.stage, null, Events, run.seed)  # n35 audio
	view.hud_view.visible = false
	hud = GauntletHud.new()
	hud.session = session
	hud.run = run
	hud.waves = waves
	add_child(hud)
	if waves.manual_picks:
		pick_view = GauntletPickView.new()
		pick_view.waves = waves
		pick_view.pilot = pilot
		pick_view.hold_ticks = pick_hold
		hud.add_child(pick_view)
		hud.move_child(hud.get_node(^"Status"), -1)
	cast = ArenaRigs.new()
	add_child(cast)
	@warning_ignore("return_value_discarded")
	cast.attach(session.stage, view, session.world.context())
	if pick_view != null and pick_hold < 0:
		pick_view.watch_deaths(session, cast)
	if cast.ghost_view != null:
		view.style_ghost_meter(cast.ghost_view.hud)
	_boss_views()
	session.live.viewport = get_viewport()
	session.live.origin_px = func() -> Vector2: return get_viewport().get_visible_rect().size * 0.5
	session.live.px_per_m = func() -> float: return view.px_per_m


## --gauntlet-boss: the boss wave's tells, body and bar join the view as the boss is mounted.
func _boss_views() -> void:
	road_view = RouteChoiceView.mount(hud, view.fx_view, cast, waves, pilot)
	@warning_ignore("return_value_discarded")
	WalkInPicture.attach(self, waves, camera_ppm)  # n45 walk-in
	if waves.bosses != null:
		@warning_ignore("return_value_discarded")
		waves.bosses.mounted.connect(func(hook: BossHook) -> void: hook.attach_view(view))


func _input(event: InputEvent) -> void:
	var held: bool = pick_view != null and pick_view.holding()
	if session != null and waves != null and (not waves.choosing() or held):
		session.live.note_event(event)


func _exit_tree() -> void:
	if session != null and not _finish():
		get_tree().quit(1)


func _finish() -> bool:
	Log.info("gauntlet", "tick %d, segment %d" % [session.tick(), session.street.index])
	run.capped = not waves.done and maxi(session.tick(), Engine.get_process_frames()) >= RUN_TICKS
	var ok: bool = _result_path.is_empty() or _write_result(_result_path)
	RunMeta.close(run, &"gauntlet", waves.done)  # wk 02 CL-11/CL-14
	if _tape != null:
		ok = _tape.close() != "" and ok
	if hud != null and is_instance_valid(hud):
		hud.set_process(false)
	session.close()
	session = null
	return ok


func _bot() -> GauntletPilot:
	if not ResourceLoader.exists(BOT_PATH):
		return GauntletWalker.new()
	var script: GDScript = load(BOT_PATH) as GDScript
	if script == null or not script.can_instantiate():
		return null
	var instance: Object = script.new()
	return instance as GauntletPilot


func _invalid_arg(args: ArenaArgs) -> String:
	return invalid_flag(args, KNOWN_FLAGS)


## The first arg refused: a flag neither in `own` (the entry's own flags) nor a live row of the
## flag registry (FP-1), or a value the entry's own check or the row's `values` refuses.
static func invalid_flag(args: ArenaArgs, own: PackedStringArray) -> String:
	for flag: String in args.values:
		var s: String = args.text(flag)
		var row: bool = LaunchArgs.is_known(flag)
		if not own.has(flag) and not row:
			return flag
		var valid: bool = not row or LaunchArgs.invalid(flag, s).is_empty()
		match flag:
			"--pick-view":
				valid = s.is_empty()
			"--seed":
				valid = s.is_valid_int() and s.to_int() >= 0 and s.to_int() <= RngRegistry.SEED_MASK
			"--waves", "--wave-timeout":
				valid = s.is_valid_int() and s.to_int() >= 1
			"--bot":
				valid = s in ["novice", "average", "expert"]
			"--pick":
				valid = s in ["random", "greedy", "scout"]
			"--route":
				valid = s in ["random", "safe", "loud"] or RouteTable.shared().goal(s) != null
			"--result":
				valid = s.is_absolute_path()
		if not valid:
			return "%s=%s" % [flag, s]
	return ""


func _write_result(path: String) -> bool:
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE) if dir_error == OK else null
	_rockets.log_waves()
	var rivet: Fighter = session.stage.arena.rivet if session != null else null
	var result: Dictionary = RivetKeepAlive.mark(run.to_result(), rivet)
	if file == null or not file.store_string(JSON.stringify(result, "  ", true) + "\n"):
		Log.error("gauntlet", "cannot write result to %s" % path)
		return false
	file.close()
	return true
