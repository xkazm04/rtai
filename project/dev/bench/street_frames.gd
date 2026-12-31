extends "res://dev/gauntlet/gauntlet.gd"
## The gauntlet's street for comparing two builds (tools/perf/street_ab.mjs). Headless it opens the
## whole view all the same: every node's _process and _draw runs, nothing is printed, no window and
## no capture slot is needed, so --spans=<json> gives the script side of a street fight's frame on
## one tape even on a busy machine (the graphics card's side is missing). In a window --shots=<dir>
## keeps a still every --shots-every ticks. --series writes every frame's rows and redraws too.
## Usage: node tools/dev/run.mjs street_frames -- --bot=average --seed=7 --waves=2 --spans=<json>

const OWN_FLAGS: PackedStringArray = ["--shots", "--shots-every", "--series"]
const SCREEN: Vector2i = Vector2i(1920, 1080)


func _invalid_arg(args: ArenaArgs) -> String:
	return invalid_flag(args, KNOWN_FLAGS + OWN_FLAGS)


func _run_headless() -> void:
	get_window().size = SCREEN  # headless opens a stamp-sized one, and the street culls by it
	_open_view(ArenaArgs.parse().has("--pick-view"))
	FightFrames.attach(self, ArenaArgs.parse(), session.world)
	_keep_series()


## --series: NodeSpans writes every frame's rows and redraws beside its summary.
func _keep_series() -> void:
	if not NodeSpans.keep_series:
		return
	for child: Node in get_children():
		if child is NodeSpans:
			(child as NodeSpans).tick_of = _tick


func _tick() -> int:
	return session.tick() if session != null else -1


func _open_view(film: bool) -> void:
	super._open_view(film)
	var args: ArenaArgs = ArenaArgs.parse()
	NodeSpans.keep_series = args.has("--series")
	_keep_series.call_deferred()
	if args.text("--shots") == "":
		return
	var shots: StreetShots = StreetShots.new()
	shots.dir = args.text("--shots")
	shots.every = maxi(args.text("--shots-every", "40").to_int(), 1)
	shots.tick_of = func() -> int: return session.tick() if session != null else 1
	add_child(shots)
