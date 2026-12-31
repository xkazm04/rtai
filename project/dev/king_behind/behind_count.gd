extends Node
## n45 king-behind (dev, windowed: the picture is what is counted): one boss, several seeds in one
## engine, BehindWatch's counts of each fight as JSON. The arena's own flags pick boss and bot.
## Usage: node tools/dev/run.mjs project/dev/king_behind/behind_count.tscn --windowed --fixed-fps=60
##   -- --boss=king --boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-human
##   --behind-seeds=1-5 --behind-arms=off,on --behind-seconds=60 --behind-out=<abs json>
##   [--behind-switch=who: the arms are --who-nearer-n45, king-behind stays as the flags say]

const KNOWN_FLAGS: PackedStringArray = [
	"--behind-arms", "--behind-out", "--behind-seconds", "--behind-seeds", "--behind-switch"
]

var _args: ArenaArgs = null
## Fights to come: (seed, the switch off or on).
var _left: Array[Vector2i] = []
var _began: int = 0
var _game: BehindGame = null
var _watch: BehindWatch = null
var _who: WhoWatch = null
var _arm: int = 0
var _done: Array[Dictionary] = []
var _before: Array[Callable] = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	process_priority = 2000
	var span: PackedStringArray = _args.text("--behind-seeds", "1-5").split("-")
	for s: int in range(span[0].to_int(), span[-1].to_int() + 1):
		for arm: String in _args.text("--behind-arms", "off,on").split(","):
			_left.append(Vector2i(s, int(arm == "on")))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.render_loop_enabled = false  # what is counted is set, not painted
	for sig: Dictionary in Events.get_signal_list():
		var called: StringName = sig["name"]
		for c: Dictionary in Events.get_signal_connection_list(called):
			var to: Callable = c["callable"]
			_before.append(to)
	_next()


## The next fight, or the end.
func _next() -> void:
	var file: FileAccess = FileAccess.open(_args.text("--behind-out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(_done))  # kept after each
	if _left.is_empty() or not ok:
		get_tree().quit(0 if ok else 1)
		return
	RunMemory.restore({})
	_game = BehindGame.new()
	var one: Vector2i = _left.pop_front()
	_game.pick = one.x
	_arm = one.y
	if _args.text("--behind-switch") == "who":
		WhoNearer.pinned = _arm
	else:
		ArenaDepth.forced = _arm
	_began = Time.get_ticks_msec()
	add_child(_game)
	_watch = BehindWatch.new()
	_watch.game = _game
	_game.add_child(_watch)
	_who = WhoWatch.new()
	_who.game = _game
	_game.add_child(_who)


func _process(_delta: float) -> void:
	if _game == null or _game.session.tick() < _args.number("--behind-seconds", 60.0) * 60.0:
		return
	var row: Dictionary = {
		"seed": _game.pick,
		"arm": "on" if _arm == 1 else "off",
		"real_s": (Time.get_ticks_msec() - _began) / 1000.0,
		"ticks": _watch.ticks,
		"out": _watch.out,
		"windups": _watch.windups,
		"wind_wrong": _watch.wind_wrong,
		"wind_hidden": _watch.wind_hidden,
		"hash": _game.session.world.loop().state_hash(),
		"who": _who.out,
		"who_rows": _who.rows,
		"rows": _watch.rows,
	}
	_done.append(row)
	Log.info(
		"behind",
		(
			"seed %d %s"
			% [
				_game.pick,
				JSON.stringify([row["arm"], row["out"], row["who"], str(row["hash"]).left(10)])
			]
		)
	)
	_close.call_deferred()
	_game.set_process(false)
	set_process(false)


func _exit_tree() -> void:
	ArenaDepth.forced = -1
	WhoNearer.pinned = -1


func _close() -> void:
	_game.free()
	_game = null
	for sig: Dictionary in Events.get_signal_list():
		var called: StringName = sig["name"]
		for c: Dictionary in Events.get_signal_connection_list(called):
			var to: Callable = c["callable"]
			if not _before.has(to):
				Events.disconnect(called, to)
	set_process(true)
	_next()
