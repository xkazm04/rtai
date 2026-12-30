extends "res://dev/gauntlet/gauntlet.gd"
## One bot's gauntlet with its state written down tick by tick (SimTrace), opened as a window opens
## it or as a windowless run does. `--open-as=none` steps the bare sim, `play` opens the street's
## whole view, `film` opens it with the pick cards; without a window too (--screen is its picture's
## size). tools/night/same_fight.mjs runs it several ways on one seed and names the first tick at
## which two of them part.
## Usage: node tools/dev/run.mjs same_fight -- --bot=average --seed=7 --waves=3 --trace=<file>

const OWN_FLAGS: PackedStringArray = ["--trace", "--open-as", "--screen"]

var _trace: SimTrace


func _invalid_arg(args: ArenaArgs) -> String:
	return invalid_flag(args, KNOWN_FLAGS + OWN_FLAGS)


func _arrange(args: ArenaArgs) -> void:
	if not args.text("--trace").is_empty():
		var input: InputSource = pilot if pilot != null else session.tape
		_trace = SimTrace.open(session, input, args.text("--trace"))


func _run_headless() -> void:
	var how: String = ArenaArgs.parse().text("--open-as", "none")
	if how == "none":
		super._run_headless()
	else:
		var size: PackedStringArray = ArenaArgs.parse().text("--screen", "1920x1080").split("x")
		get_window().size = Vector2i(size[0].to_int(), size[-1].to_int())  # else stamp-sized
		_open_view(how == "film")


func _finish() -> bool:
	if _trace != null:
		_trace.close()
	_trace = null
	return super._finish()
