extends Node
## n35 judges J3: the dot-path input (gtai.foes-tracks/1) for the two prologue-only kinds, the
## appliance warden and Sergeant Mulroney, which no gauntlet run spawns. Plays the prologue with
## the real bot pilot headless, the way yard_pilot_rows does, and samples Rivet and every hostile
## every 6 ticks (read-only: the run is unchanged). A foe "fires" (fx 1) when a new round in
## arena.shots names it, or when Rivet is struck while it is the nearest hostile within 2.5 m.
## godot --headless --path project res://dev/cast/cast_prologue_tracks.tscn -- \
##   --seeds=1,2,3 --out=<abs dir> [--subjects=a,b]   (writes <dir>/prologue-<seed>.tracks.json)

const KNOWN_FLAGS: PackedStringArray = ["--seeds", "--out", "--bot", "--subjects"]
## The kinds dot_clips may pick as subjects from these tracks (the rest of the prologue cast stays
## grey rings): the two kinds no gauntlet spawns.
const SUBJECTS: String = "appliance_warden,sergeant_mulroney"
const ENTRY: PackedScene = preload("res://boot/prologue/prologue.tscn")
const PILOT: GDScript = preload("res://dev/bots/prologue_bot.gd")
const Tracks = preload("res://dev/foes_n33/kind_tracks.gd")
const BUDGET: int = 300 * SimClock.TICK_RATE
const STRIKE_M: float = 2.5

var _foes: Dictionary[int, Dictionary] = {}
var _fired: Dictionary[int, bool] = {}
var _seen_shots: Dictionary[int, bool] = {}
var _subjects: PackedStringArray = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	for key: String in args.values:
		if key not in KNOWN_FLAGS:
			Log.error("prologue-tracks", "unknown option " + key)
			get_tree().quit(2)
			return
	var out: String = args.text("--out")
	if not out.is_absolute_path() or not args.has("--seeds"):
		Log.error("prologue-tracks", "expected --seeds and an absolute --out")
		get_tree().quit(2)
		return
	_subjects = args.text("--subjects", SUBJECTS).split(",")
	var ok: bool = DirAccess.make_dir_recursive_absolute(out) == OK
	for seed_text: String in args.text("--seeds").split(","):
		LaunchArgs.parse(["--seed=" + seed_text, "--bot=" + args.text("--bot", "skipper")])
		ok = ok and _run(seed_text.to_int(), out.path_join("prologue-%s.tracks.json" % seed_text))
	get_tree().quit(0 if ok else 1)


func _run(seed_value: int, path: String) -> bool:
	_foes.clear()
	_fired.clear()
	_seen_shots.clear()
	var game: PrologueGame = ENTRY.instantiate() as PrologueGame
	add_child(game)
	game.boot()
	game.world.set_process(false)
	var loop: SimLoop = game.world.loop()
	var pilot: InputSource = PILOT.new(game.stage, game.encounter)
	loop.set_input(pilot)
	var arena: CombatArena = game.stage.arena
	var on_struck: Callable = _on_struck.bind(arena)
	@warning_ignore("return_value_discarded")
	arena.struck.connect(on_struck)
	var tracks: Tracks = Tracks.new()
	while game.encounter.street.end_tick < 0 and game.world.context().clock.tick() < BUDGET:
		loop.step()
		tracks.observe(game.stage)
		_observe(arena)
	arena.struck.disconnect(on_struck)
	var run: GauntletRun = GauntletRun.new()
	run.seed = seed_value
	run.profile = &"prologue"
	for foe: Dictionary in _foes.values():
		foe["death"] = null if foe["death"] < 0 else foe["death"]  # alive at the end: no death
	var data: Dictionary = tracks.to_dict(run, _foes.values())
	data["subjects"] = Array(_subjects)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(data) + "\n")
	var said: String = "seed %d ticks %d ended %s kinds %s -> %s"
	var ended: bool = game.encounter.street.end_tick >= 0
	Log.info("prologue-tracks", said % [seed_value, arena.tick, ended, _census(), path])
	game.release()
	game.free()
	return ok


func _observe(arena: CombatArena) -> void:
	for shot: Shot in arena.shots:
		if not shot.from_rivet and not _seen_shots.has(shot.get_instance_id()):
			_seen_shots[shot.get_instance_id()] = true
			_fired[shot.shooter_id] = true
	var here: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		here[h.id] = true
		if not _foes.has(h.id):
			_foes[h.id] = {
				"uid": h.id, "kind": String(h.archetype), "spawn": arena.tick, "death": -1, "s": []
			}
		var foe: Dictionary = _foes[h.id]
		if foe["death"] >= 0:
			continue
		if not h.alive():
			foe["death"] = arena.tick
		elif arena.tick % Tracks.STEP == 0:
			var fx: int = 1 if _fired.has(h.id) else 0
			@warning_ignore("return_value_discarded")
			_fired.erase(h.id)
			var samples: Array = foe["s"]
			samples.append([arena.tick, snappedf(h.pos.x, 0.01), snappedf(h.pos.y, 0.01), "", fx])
	for id: int in _foes:
		if _foes[id]["death"] < 0 and not here.has(id):
			_foes[id]["death"] = arena.tick


func _on_struck(
	victim: Fighter, _dir: Vector2, _lethal: bool, _weapon: StringName, arena: CombatArena
) -> void:
	if victim != arena.rivet:
		return
	var best: Fighter = null
	for h: Fighter in arena.hostiles:
		var d: float = h.pos.distance_to(victim.pos)
		if h.alive() and d <= STRIKE_M and (best == null or d < best.pos.distance_to(victim.pos)):
			best = h
	if best != null:
		_fired[best.id] = true


func _census() -> Dictionary:
	var kinds: Dictionary = {}
	for foe: Dictionary in _foes.values():
		kinds[foe["kind"]] = kinds.get(foe["kind"], 0) + 1
	return kinds
