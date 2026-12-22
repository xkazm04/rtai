class_name TapeReel
extends Node
## Drives a tape on an open waves scene, windowed (a tick a frame, fast and undrawn up to
## `--from-tick`) or at once when headless (`--view` opens the view there too, undrawn, so its
## script errors show), then prints whether the run came out as recorded.

const FLAGS: PackedStringArray = ["--play-tape", "--from-tick", "--stay", "--trace", "--view"]
const SKIP_PER_FRAME: int = 40
const END_FRAMES: int = 150

var deck: TapeDeck
var _session: GauntletSession
var _from: int = 0
var _stay: bool = false
var _after: int = 0
var _verdict: String = ""
var _sight: TapeSight = null
var _trace: int = 0  # the last ticks told line by line (TapeTrace)


## Puts the tape named in `args` on `session`, before its first tick.
static func mount(args: ArenaArgs, session: GauntletSession, run: GauntletRun) -> TapeReel:
	var reel: TapeReel = TapeReel.new()
	reel._session = session
	reel._from = args.text("--from-tick", "0").to_int()
	reel._stay = args.has("--stay")
	reel._trace = args.text(TapeTrace.FLAG, "0").to_int()
	reel.deck = TapeDeck.open(args)
	if reel.deck != null:
		reel.deck.start(session, run)
	return reel


static func wants_view() -> bool:
	return ArenaArgs.parse().has("--view")


func run_now() -> void:
	var trace: TapeTrace = null
	if deck != null and _trace > 0:
		trace = TapeTrace.new(_session, str(deck.fault.get("subject", "")))
	while deck != null and not deck.over():
		_session.step()
		if trace != null and _session.tick() > deck.log.ticks - _trace:
			trace.line()
	_end()


func _ready() -> void:
	if deck != null:
		add_child(TapeBanner.new(deck, _session))
	if wants_view():
		_sight = TapeSight.new()
		add_child(_sight)


func _physics_process(_delta: float) -> void:
	if deck == null:
		_end()
		return
	var skip: bool = _session.tick() < _from
	RenderingServer.render_loop_enabled = not skip or wants_view()
	for i: int in SKIP_PER_FRAME if skip else 1:
		if not deck.over():
			_session.world.loop().frame(SimClock.TICK_DT)
	if deck.over():
		if _after == 0:
			_verdict = deck.verdict()
			_session.world.loop().set_input(FuzzTape.new(PackedInt64Array()))  # hands off
		_after += 1
		var waves: GauntletWaves = get_parent().get(&"waves")
		if not waves.done:  # a run that is over does not step in the game either
			_session.world.loop().frame(SimClock.TICK_DT)  # what became of it
	if _after > END_FRAMES and not _stay:
		_end()


func _end() -> void:
	set_physics_process(false)
	var verdict: String = "no tape"
	if deck != null:
		verdict = deck.verdict() if _after == 0 else _verdict
	if _sight != null:
		Log.info("sight", _sight.line())
	Log.info("tape", "identical" if verdict.is_empty() else "DIVERGED: " + verdict)
	(Engine.get_main_loop() as SceneTree).quit(0 if verdict.is_empty() else 1)
