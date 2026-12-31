extends Node
## Open-yard entry for live wheel controls and deterministic headless balance runs.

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
]
const RUN_TICKS: int = 216000
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")


class YardHud:
	extends GauntletHud

	func _process(_delta: float) -> void:
		super._process(0.0)
		if (waves as SurvivalWaves).resting():
			_wave.text = tr("SURVIVAL__BREATHER")


@export var camera_ppm: float = 32.0

var run: GauntletRun = GauntletRun.new()
var session: SurvivalYard
var waves: GauntletWaves
var bot: GauntletTestPlayer
var cards: GauntletPickView
var view: CollectCallView
var look: SurvivalLook  # n45 survival-look; null with the switch off
var _path: String
var _rear: int = 0
var _directional: int = 0
var _tape: WaveTape


func _ready() -> void:
	var args: ArenaArgs = TestModeLaunch.attach(self)  # n36 testmenu: the menu's handoff
	var problem: String = StreetEntry.invalid_flag(args, _own_flags())
	if not problem.is_empty():
		Log.error("survival", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	run.seed = args.text("--seed", "0").to_int()
	run.controls = StringName(args.text("--controls", "wheel"))
	run.profile = StringName(args.text("--bot", "human"))
	run.wave_timeout_s = args.text("--wave-timeout", "0").to_int()
	_path = args.text("--result")
	if args.has("--bot"):
		bot = GauntletTestPlayer.new()
	session = SurvivalYard.create(Events, Data, run, bot)
	if session == null:
		get_tree().quit(1)
		return
	RivetKeepAlive.attach(session.stage.arena.rivet)  # wk03 CB-09: --rivet-floor
	PlayerSettings.shared().apply()  # n36: keep rebinds saved in the test menu
	var picker: GauntletPilot = bot if bot != null else GauntletPilot.new()
	picker.configure(run.profile, StringName(args.text("--pick", "random")), run.seed)
	picker.bind(run, session)
	waves = GauntletWaves.attach(
		session,
		run,
		picker,
		args.text("--waves", "0").to_int(),
		SurvivalWaves.new(session, args.text("--breather", "on") == "on")
	)
	RunMeta.open_run(session, run, waves, args.text("--start-loadout"))  # wk 02
	_arrange()
	_tape = WaveTape.attach(WaveCase.from_args(&"survival", run, args), session, waves, args)
	@warning_ignore("return_value_discarded")
	session.stage.arena.struck.connect(_impact)
	if DisplayServer.get_name() == "headless":
		_simulate()
	else:
		_open_view(args)


func _own_flags() -> PackedStringArray:
	return KNOWN_FLAGS


## A dev entry built on this one changes the waves here, before the first tick.
func _arrange() -> void:
	pass


func _impact(victim: Fighter, direction: Vector2, _lethal: bool, _weapon: StringName) -> void:
	if victim == session.stage.arena.rivet and not direction.is_zero_approx():
		_directional += 1
		_rear += int(direction.dot(victim.facing) > 0.0)


func _simulate() -> void:
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		if bot != null and (session.stage.arena as GauntletCombat).report_bot_freeze():
			get_tree().quit(1)
			return
	if not waves.done:
		Log.error("survival", "headless tick cap reached before run ended")
	get_tree().quit(0 if waves.done else 1)


func _open_view(args: ArenaArgs) -> void:
	if args.has("--pick-view"):
		ViewMode.select("tilt70")
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	add_child(session.world)
	FightFrames.attach(self, args, session.world)  # PF-03: --frames, --spans, --perf-hud
	session.world.set_process(false)
	view = CollectCallView.new()
	view.stage_view.free()
	view.stage_view = _floor(args)
	view.px_per_m = camera_ppm
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	if view.print_stage != null:  # n45 survival-roof
		var ground: ArenaFloorView = view.stage_view as ArenaFloorView
		SurvivalPropFront.mount_yard(view.print_stage.actor_layer(), ground, session)
	# n35 audio: the visible view voices foes and guns, as the arena does (headless stays silent).
	@warning_ignore("return_value_discarded")
	StageAudio.attach(self, session.stage, null, Events, run.seed)
	view.hud_view.hide()
	if session.kills_hook != null:
		session.kills_hook.attach_view(view)
	var cast: ArenaRigs = ArenaRigs.new()
	add_child(cast)
	@warning_ignore("return_value_discarded")
	cast.attach(session.stage, view, session.world.context())
	@warning_ignore("return_value_discarded")
	AcidLook.attach(self, view.print_stage, session.stage.arena, session.interior)  # --acid-look
	var hud: GauntletHud = _open_hud(args)
	_open_cards(args, hud, cast)
	session.live.viewport = get_viewport()
	session.live.origin_px = func() -> Vector2: return get_viewport().get_visible_rect().size * 0.5
	look = SurvivalLook.attach(self, session, view, bot != null)
	if look != null:
		session.live.origin_px = look.origin_px
	session.live.px_per_m = func() -> float: return view.px_per_m


func _open_hud(args: ArenaArgs) -> GauntletHud:
	var plain: bool = not LaunchArgs.on(SurvivalCamera.FLAG)  # n45 survival-look
	var hud: GauntletHud = YardHud.new() if plain else SurvivalHud.new()
	hud.session = session
	hud.waves = waves
	hud.run = run
	add_child(hud)
	if args.text("--edge-marks", "on") == "on":
		var marks: SurvivalEdgeMarks = SurvivalEdgeMarks.new()
		marks.arena = session.stage.arena
		marks.floor_view = view.stage_view
		hud.add_child(marks)
		hud.move_child(marks, 0)
	return hud


func _floor(args: ArenaArgs) -> ArenaFloorView:
	if AcidRules.wanted():  # the weekend lab's saturated yard
		return AcidFloor.new()
	var floor_view: ArenaFloorView = ArenaFloorView.new()
	if args.text("--yard-floor", "yard") == "yard":
		floor_view.floor_texture = preload("res://features/city/art/d5/ground/dock_yard.png")
		floor_view.floor_repeat_m = session.interior.size.x * 0.5
		floor_view.jointed_walls = true
	return floor_view


func _open_cards(args: ArenaArgs, hud: GauntletHud, cast: ArenaRigs) -> void:
	@warning_ignore("return_value_discarded")
	WalkInPicture.attach(self, waves, camera_ppm)  # n45 walk-in
	waves.manual_picks = bot == null or args.has("--pick-view")
	if waves.manual_picks:
		cards = GauntletPickView.new()
		cards.waves = waves
		cards.pilot = bot
		cards.hold_ticks = args.text("--pick-hold", "-1").to_int()
		hud.add_child(cards)
		hud.move_child(hud.get_node(^"Status"), -1)
		cards.watch_deaths(session, cast)


func _physics_process(_delta: float) -> void:
	if waves == null:
		return
	if waves.done:
		if look != null:
			look.ending.step()
		else:
			TestModeLaunch.leave(self)
	elif cards != null and cards.holding():
		session.world.loop().frame(SimClock.TICK_DT)
		cards.hold_step()
	elif waves.pending.is_empty():
		session.world.loop().frame(SimClock.TICK_DT)
	elif bot != null:
		cards.advance()


func _input(event: InputEvent) -> void:
	if (
		session != null
		and waves != null
		and (waves.pending.is_empty() or (cards != null and cards.holding()))
	):
		session.live.note_event(event)


func _exit_tree() -> void:
	if session == null:
		return
	if not _path.is_empty() and not _write_result():
		Log.error("survival", "cannot write result to %s" % _path)
		get_tree().quit(1)
	RunMeta.close(run, &"survival", waves != null and waves.done)  # wk 02 CL-11/CL-14
	if _tape != null:
		@warning_ignore("return_value_discarded")
		_tape.close()
	session.close()


func _write_result() -> bool:
	run.capped = not waves.done and maxi(session.tick(), Engine.get_process_frames()) >= RUN_TICKS
	var result: Dictionary = RivetKeepAlive.mark(run.to_result(), session.stage.arena.rivet)
	result.merge(
		{
			"mode": "survival",
			"ticks": session.tick(),
			"rear_contacts": _rear,
			"directional_contacts": _directional
		}
	)
	if DirAccess.make_dir_recursive_absolute(_path.get_base_dir()) != OK:
		return false
	var file: FileAccess = FileAccess.open(_path, FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(result, "  ", true) + "\n")
