extends Node
## Headless and live gauntlet entry. The engine cap allows one simulated hour of street fighting.

const KNOWN_FLAGS: PackedStringArray = [
	"--seed",
	"--armed-run",  # n35 armedrun: =off is the before (the shot latches the fire cell)
	"--bot",
	"--cop-step",
	"--pick",
	"--waves",
	"--result",
	"--controls",
	"--pick-view",
	"--foe-fire",
	"--foe-moves",
	"--foe-sig",
	"--foe-press",
	"--foe-wall",
	"--foe-flank",
	"--gore",
	"--kill-feed",
	"--human-ranged",
	"--prologue-splits",
	"--human-flinch",
	"--robot-wrecks",
	"--melee-sweep",
	"--baton-arc",  # n34 reach: the baton arc, =off is the before
	"--kerf-ring",  # n34 chores C1: Kerf's claw-range lock frame, =off is the before
	"--bot-salt",
	"--pick-filter",
	"--gun-recoil-draw",
	"--gun-cadence",
	"--wave-timeout",
	"--pick-hold",
	"--machine-jolt",
	"--damage-types",  # n35 types: =off untyped hits (before), =on per-type resists
	"--bot-switch",  # n35 types T5: =on the bot holds the weapon its target is weakest to
	"--riot-tell",  # n35 coverage V1: the riot cop's drawn baton swing, =off is the before
	"--spark-body",  # n35 types2 Y1: =off the typed spark at the contact point (before)
	"--type-hint",  # n35 types2 Y3: =off no effectiveness pips on the wheel / weapon slot
	"--war-fatality",  # n36 routes R2: =off a blade kill on the war machine plays its type death
	"--hit-answer",
	"--light-floor",  # n36 soften: =off light rounds take plate x resist on robots (n35 before)
	"--ranged-tell",
	"--war-saw-pop",  # n36 routes2 W1: =off the chainsaw war machine fatality has no core pop
	"--war-overload",  # n36 routes2 W2: =off an electric kill on the war machine powers down
	"--hud-fx",  # n36 hudfx: =off no enemy bars, damage numbers or hit reaction (before)
	"--own-pieces",
]
## Ticks the world keeps running after a wave's last kill before the pick cards open: -1 = as long
## as that death needs (LastKillHold), 0 = the old behaviour (cards on the clear tick, world frozen
## behind them), more = a fixed hold. See evidence/n33-fight/01-last-kill.
const PICK_HOLD_TICKS: int = -1
## n35 flags that take exactly off|on.
const ON_OFF: PackedStringArray = [
	"--cop-step",
	"--edge-marks",
	"--breather",
	"--riot-tell",
	"--robot-wrecks",
	"--prologue-splits",
	"--war-fatality",
	"--hit-answer",
	"--light-floor",
	"--ranged-tell",
	"--war-saw-pop",
	"--war-overload",
	"--hud-fx",
	"--own-pieces",
]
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
var cast: ArenaRigs
var _rockets: GauntletRocketProbe = GauntletRocketProbe.new()
var _result_path: String = ""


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
	PlayerSettings.shared().apply()  # n36: keep rebinds saved in the test menu
	var picker: GauntletPilot = pilot if pilot != null else GauntletPilot.new()
	picker.configure(run.profile, StringName(args.text("--pick", "random")), run.seed)
	picker.bind(run, session)
	waves = GauntletWaves.attach(session, run, picker, args.text("--waves", "0").to_int())
	_result_path = args.text("--result")
	if not _result_path.is_empty():
		_rockets.attach(session, waves)
	if DisplayServer.get_name() == "headless":
		_run_headless()
	else:
		_open_view(args.has("--pick-view"))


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
	if session != null and waves != null and waves.done:
		TestModeLaunch.leave(self, 0 if _finish() else 1)


func _physics_process(_delta: float) -> void:
	if session == null or waves.done:
		return
	var holding: bool = pick_view != null and pick_view.holding()
	if waves.pending.is_empty() or holding:
		session.world.loop().frame(SimClock.TICK_DT)
		if holding:
			pick_view.hold_step()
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
	# n35 audio: the visible view voices foes and guns, as the arena does (headless stays silent).
	@warning_ignore("return_value_discarded")
	StageAudio.attach(self, session.stage, null, Events, run.seed)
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
	session.live.viewport = get_viewport()
	session.live.origin_px = func() -> Vector2: return get_viewport().get_visible_rect().size * 0.5
	session.live.px_per_m = func() -> float: return view.px_per_m


func _input(event: InputEvent) -> void:
	var held: bool = pick_view != null and pick_view.holding()
	if session != null and waves != null and (waves.pending.is_empty() or held):
		session.live.note_event(event)


func _exit_tree() -> void:
	if session != null and not _finish():
		get_tree().quit(1)


func _finish() -> bool:
	Log.info("gauntlet", "tick %d, segment %d" % [session.tick(), session.street.index])
	run.capped = not waves.done and maxi(session.tick(), Engine.get_process_frames()) >= RUN_TICKS
	var ok: bool = _result_path.is_empty() or _write_result(_result_path)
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


static func invalid_flag(args: ArenaArgs, known: PackedStringArray) -> String:
	for flag: String in args.values:
		var s: String = args.text(flag)
		if not known.has(flag):
			return flag
		var valid: bool = not ON_OFF.has(flag) or s in ["off", "on"]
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
			"--controls":
				valid = s in ["legacy", "wheel"]
			"--yard-floor":
				valid = s in ["dock", "yard"]
			"--gun-cadence":
				valid = s in ["old", "new"]
			"--foe-fire":
				valid = s in ["hot", "calm"]
			"--foe-moves":
				valid = s in ["legacy", "split"]
			"--foe-press", "--foe-wall", "--foe-flank":
				valid = s in ["off", "on", "hold", "cover"]
			"--gore":
				valid = s in ["full", "reduced"]
			"--kill-feed", "--human-ranged", "--human-flinch", "--melee-sweep", "--baton-arc", "--kerf-ring":
				valid = s in ["", "on", "off"]
			"--result":
				valid = s.is_absolute_path()
		if not valid:
			return "%s=%s" % [flag, s]
	return ""


func _write_result(path: String) -> bool:
	var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE) if dir_error == OK else null
	_rockets.log_waves()
	if file == null or not file.store_string(JSON.stringify(run.to_result(), "  ", true) + "\n"):
		Log.error("gauntlet", "cannot write result to %s" % path)
		return false
	file.close()
	return true
