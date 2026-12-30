extends Node
## n45 draw-order (dev, windowed: the views are not built headless): plays the city as it is
## launched and counts who is drawn on the wrong side of a car (OrderTally), several runs in one
## engine. `walk`: Rivet on foot (an odd seed: nobody wants him; an even one: the police do);
## `chase`: he runs from the police and fights; `drive`: an escape by car at wanted 3. One JSON
## and a still of each new pair in <abs dir>.
## Usage: node tools/dev/run.mjs project/dev/draw_order/order_count.tscn --windowed --fixed-fps=60
##   -- --order-out=<abs dir> --order-runs=walk:1:toner_room,drive:2:dock_9 [--order-seconds=30]

const KNOWN_FLAGS: PackedStringArray = ["--order-out", "--order-runs", "--order-seconds"]

var _args: ArenaArgs = null
var _left: PackedStringArray = []
var _counts: Array[Dictionary] = []
## What listened to the Events autoload before the first run.
var _before: Array[Callable] = []


func _ready() -> void:
	_args = ArenaArgs.parse()
	_left = _args.text("--order-runs", "walk:1:toner_room").split(",", false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # the sim's step is fixed
	if DirAccess.make_dir_recursive_absolute(_args.text("--order-out")) != OK:
		get_tree().quit(2)
		return
	for sig: Dictionary in Events.get_signal_list():
		var called: StringName = sig["name"]
		for c: Dictionary in Events.get_signal_connection_list(called):
			var to: Callable = c["callable"]
			_before.append(to)
	_next()


func _next() -> void:
	if _left.is_empty():
		_write()
		return
	var what: PackedStringArray = _left[0].split(":")
	_left.remove_at(0)
	var run: OrderRun = OrderRun.new()
	run.take = what[0]
	run.seed_value = what[1].to_int()
	run.place = what[2]
	run.end_tick = roundi(_args.number("--order-seconds", 30.0) * SimClock.TICK_RATE)
	run.out_dir = _args.text("--order-out")
	@warning_ignore("return_value_discarded")
	run.done.connect(_on_done.bind(run), CONNECT_DEFERRED)
	add_child(run)


func _on_done(counts: Dictionary, run: OrderRun) -> void:
	_counts.append(counts)
	run.free()
	_forget_run()
	_next()


## The game never starts a second world in one engine: what the last one's nodes hung on the
## Events autoload would call them after they are gone.
func _forget_run() -> void:
	for sig: Dictionary in Events.get_signal_list():
		var called: StringName = sig["name"]
		for c: Dictionary in Events.get_signal_connection_list(called):
			var to: Callable = c["callable"]
			if not _before.has(to):
				Events.disconnect(called, to)


func _write() -> void:
	var path: String = _args.text("--order-out").path_join("%s.json" % _counts[0]["run"])
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(_counts, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _exit_tree() -> void:
	DriveStart.place_override = ""
