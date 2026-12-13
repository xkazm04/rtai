extends Node
## n39 squad: quest 1 (collect-call) played by its bot, headless, with the station guards' search
## read each tick (GuardSearch, `--squad-tactics` or `--n39`): how many guard-ticks were spent
## searching, how many searches began, and one log line at each start (tick, guard, Rivet, the
## spot) so a take can be cut at it. gtai.n39-quest-search/1.
## Usage: godot --headless --path project res://dev/n39_squad/quest_search_probe.tscn --
##   --out=<abs .json> [--seed=20261102] [game flags, e.g. --n39=on]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seed"]


func _ready() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	var out: String = a.text("--out")
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag) and not LaunchArgs.is_known(flag):
			out = ""
	if not out.is_absolute_path():
		printerr("quest_search_probe: --out=<abs .json> [--seed=20261102] [game flags]")
		get_tree().quit(2)
		return
	_run.call_deferred(int(a.number("--seed", CollectCallPlay.MASTER_SEED)), out)


func _run(seed: int, path: String) -> void:
	var p: CollectCallPlay = CollectCallPlay.begin(seed)
	var starts: Array = []
	var n: Dictionary = {"guard_ticks": 0, "search_ticks": 0, "searches": 0, "starts": starts}
	var was: Dictionary[int, bool] = {}
	while p.running():
		p.tick_once()
		_tally(p, n, was, starts)
	p.finish()
	n["ticks"] = p.ticks
	n["schema"] = "gtai.n39-quest-search/1"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(n, "  ", true) + "\n"):
		Log.error("quest-search", "cannot write %s" % path)
		get_tree().quit(1)
		return
	file.close()
	p.release()
	Log.info(
		"quest-search",
		"%d searches, %d of %d guard ticks" % [n["searches"], n["search_ticks"], n["guard_ticks"]]
	)
	get_tree().quit(0)


func _tally(p: CollectCallPlay, n: Dictionary, was: Dictionary[int, bool], starts: Array) -> void:
	var arena: CombatArena = p.stage.arena
	for g: Fighter in arena.hostiles:
		if not g.alive():
			continue
		n["guard_ticks"] += 1
		var now: bool = GuardSearch.searching(g)
		n["search_ticks"] += int(now)
		if now and not was.get(g.id, false):
			n["searches"] += 1
			var at: Vector2 = GuardSearch.memory(g).spot
			starts.append([p.ticks, g.id, g.pos.round(), arena.rivet.pos.round()])
			Log.info(
				"quest-search",
				(
					"tick %d guard %d at %s, Rivet %s, spot %s"
					% [p.ticks, g.id, g.pos.round(), arena.rivet.pos.round(), at.round()]
				)
			)
		was[g.id] = now
