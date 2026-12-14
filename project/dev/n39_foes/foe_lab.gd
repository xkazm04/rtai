extends "res://dev/gauntlet/gauntlet.gd"
## n39 foes: the new kinds on the real gauntlet street, alone or mixed, against a scripted Rivet.
##   node tools/dev/run.mjs foe_lab --lab=pouncer --answer=dodge --seed=3 --new-foes=on
##   --lab=pouncer|pouncers|winch|lobber|snapper|snapper_pair|mixed (FoeLabComposer.LABS; refused
##     without --new-foes=on or --n39=on) or wave (the game's waves; --lab-wave=<n> stops after n)
##   --answer=ignore|dodge|roll|guard|parry (FoeLabPilot; parry needs --stance=on), bot (the
##     game's own bot, which reads none of their tells), reader | reader-parry (that bot with a
##     person's late eyes: FoeReaderPilot), reader-reflex (he rolls by an armed snapper too),
##     reader-backoff (he backs off a close blow, firing, instead of guarding: an A/B arm)
##   --fire=always|punish|never (punish: only a new kind that is open); --bot defaults to average
##   --lab-s=<s> from the first spawn (default 40); --lab-from=<wave> (--lab=wave); --lab-trace
##   windowed, --frames-out=<abs dir>: --lab-s seconds of 1920x1080 jpg frames at --zoom-ppm=
##     <32|48|64> on the nearest new kind (needs --pick-view). Ends with a `foe-lab: {json}` line.
const KNOWN: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--waves",
	"--result",
	"--controls",
	"--pick-view",
	"--wave-timeout",
	"--lab",
	"--answer",
	"--lab-s",
	"--lab-wave",
	"--frames-out",
	"--zoom-ppm",
	"--fire",
	"--lab-trace",
	"--lab-from",
]
const OWN_FIRST: int = 8
const FRAME: Vector2i = Vector2i(1920, 1080)
const ANSWERS: PackedStringArray = [
	"ignore", "dodge", "roll", "guard", "parry", "parry-late", "bot"
]
const READERS: PackedStringArray = ["reader", "reader-parry", "reader-reflex", "reader-backoff"]

var _lab: String = "pouncer"
var _answer: String = "ignore"
var _ticks: int = 40 * SimClock.TICK_RATE
var _lab_wave: int = 0
var _from: int = 0
var _frames_out: String = ""
var _fire: String = "always"
var _tracing: bool = false
var _tally: FoeLabTally = FoeLabTally.new()
var _stance: FoeStanceWatch = FoeStanceWatch.new()  # n40 foes
var _written: int = 0
var _last_tick: int = -1
var _done: bool = false


func _invalid_arg(args: ArenaArgs) -> String:
	if not args.has("--bot"):  # a bot lab: the default "human" waits for a person and fights nothing
		args.values["--bot"] = "average"
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if KNOWN.find(flag) < OWN_FIRST:
			rest.values[flag] = args.values[flag]
	_lab = args.text("--lab", "pouncer")
	_answer = args.text("--answer", "ignore")
	_ticks = roundi(args.text("--lab-s", "40").to_float() * SimClock.TICK_RATE)
	_lab_wave = args.text("--lab-wave", "0").to_int()
	_from = args.text("--lab-from", "0").to_int()
	_frames_out = args.text("--frames-out")
	_fire = args.text("--fire", "always")
	_tracing = args.has("--lab-trace")
	camera_ppm = args.text("--zoom-ppm", "48").to_float()
	if _lab != "wave" and not FoeLabComposer.LABS.has(_lab):
		return "--lab=%s" % _lab
	if _lab != "wave" and not NewFoes.on():  # its kinds are off: it would fight nothing
		return "--lab=%s needs --new-foes=on or --n39=on" % _lab
	if not (ANSWERS.has(_answer) or READERS.has(_answer)) or _ticks <= 0:
		return "--answer=%s" % _answer
	return super._invalid_arg(rest)


func _bot() -> GauntletPilot:
	if _answer == "bot":
		return super._bot()
	if _answer.begins_with("reader"):  # the game's bot with a person's late eyes for the tells
		return FoeReaderPilot.over(super._bot(), _answer)
	var scripted: FoeLabPilot = FoeLabPilot.new()
	scripted.answer = _answer
	scripted.fire = _fire
	return scripted


func _swap_roster() -> void:
	if _lab != "wave":
		waves._composer = FoeLabComposer.make(session.world.context().rng, _lab)


func _run_headless() -> void:
	_swap_roster()
	while not _over():
		session.step()
		_tally.observe(session.stage.arena)
		_stance.observe(session.stage.arena)
		_trace()
	_report()
	_result_path = ""
	@warning_ignore("return_value_discarded")
	_finish()
	get_tree().quit(0)


func _trace() -> void:
	if not _tracing or session.tick() % SimClock.TICK_RATE != 0:
		return
	var arena: CombatArena = session.stage.arena
	for h: Fighter in arena.hostiles:
		var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
		if brain == null or not h.alive():
			continue
		var row: Array = [
			session.tick(), arena.rivet.pos.snappedf(0.1), arena.rivet.hp, h.archetype
		]
		row.append_array([h.pos.snappedf(0.1), h.hp, brain.phase, brain.pose])
		Log.info("foe-lab", "t=%d rivet=%s hp=%.0f | %s at %s hp=%.1f phase=%d pose=%s" % row)


func _over() -> bool:
	if waves.done or session.tick() >= RUN_TICKS:
		return true
	if _lab_wave > 0 and run.wave > _lab_wave:
		return true
	return _tally.first_tick >= 0 and session.tick() - _tally.first_tick >= _ticks


func _open_view(film: bool) -> void:
	_swap_roster()
	while not _started() and not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_tally.observe(session.stage.arena)
	super._open_view(film)
	if _frames_out.is_empty() or DirAccess.make_dir_recursive_absolute(_frames_out) != OK:
		return
	get_window().size = FRAME
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_on_drawn)


func _started() -> bool:
	return run.wave >= _from if _from > 0 else _tally.first_tick >= 0


func _physics_process(_delta: float) -> void:
	if _done:
		return
	super._physics_process(_delta)
	if session == null or session.tick() == _last_tick:
		return
	_last_tick = session.tick()
	_tally.observe(session.stage.arena)
	_stance.observe(session.stage.arena)
	_follow()
	if _over() and _frames_out.is_empty():
		_close()


func _follow() -> void:
	var arena: CombatArena = session.stage.arena
	var focus: Vector2 = arena.rivet.pos
	var best: float = INF
	for h: Fighter in arena.hostiles:
		var d: float = h.pos.distance_to(arena.rivet.pos)
		if h.alive() and NewFoes.is_kind(h.archetype) and d < best:
			best = d
			focus = arena.rivet.pos.lerp(h.pos, 0.5)
	if view != null:
		view.focus = focus


func _on_drawn() -> void:
	if _done or _last_tick < 0:
		return
	var frame: Image = get_viewport().get_texture().get_image()
	var path: String = _frames_out.path_join("%04d.jpg" % (_written + 1))
	if frame == null or frame.save_jpg(path, 0.92) != OK:
		Log.error("foe-lab", "frame %d failed to write" % (_written + 1))
		_close()
		return
	_written += 1
	if _written >= _ticks or waves.done:
		_close()


func _close() -> void:
	_done = true
	_report()
	get_tree().quit(0)


func _report() -> void:
	var row: Dictionary = _tally.row(_lab, _answer, session.stage.arena.rivet)
	row["seed"] = run.seed
	row["frames"] = _written
	row["wave"] = run.wave
	row["cues"] = FoeLabTally.cues(self)
	row["stance"] = _stance.row()
	if pilot is FoeReaderPilot:
		row["reader"] = (pilot as FoeReaderPilot).stats
	Log.info("foe-lab", JSON.stringify(row))
