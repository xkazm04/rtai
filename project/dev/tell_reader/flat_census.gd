extends "res://dev/squad_beat/beat_gauge.gd"
## n45 cop-low: how often does a patrol cop shoot while he is drawn lying on his face? Plays the
## gauntlet of several seeds one after the other in one engine (with a window: the drawing is what
## is counted); one line a seed, with the state hash the fight ended on. The fight is not touched.
## Headless it counts by --cop-low-n45's own rule the shots out of a gun that was not up for
## three ticks, and how much of his time the gun is up.
##   node tools/dev/run.mjs project/dev/tell_reader/flat_census.tscn --windowed --bot=average
##     --flat-seeds=1-10 [--flat-ticks=1800] [--flat-tough=on] [--cop-low-n45=on]
## --flat-tough=on: Rivet is kept whole and the cops take eight times as much, as in the tell
## reader, so more of them live through a slam.

const SEEDS: String = "--flat-seeds"
const TICKS: String = "--flat-ticks"
const TOUGH: String = "--flat-tough"
const KIND: StringName = &"patrol_cop"
const SEEN_TICKS: int = 3  # a gun up for less has not been seen going up

static var _seed: int = 0  # the fight being played, 0 = the one who plays them
static var _sum: Vector3i = Vector3i.ZERO  # shots, shots lying down, men thrown flat

var _todo: Array[int] = []
var _limit: int = 1800
var _tough: bool = false
var _fight: Node = null
var _last: int = -1
var _shots: Vector3i = Vector3i.ZERO
var _was_flat: Dictionary[int, bool] = {}


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_limit = args.text(TICKS, "1800").to_int()
	_tough = args.text(TOUGH) == "on"
	if _seed > 0:
		process_priority = 1000
		super._ready()
		return
	var span: PackedStringArray = args.text(SEEDS, "1-10").split("-")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for s: int in range(span[0].to_int(), span[-1].to_int() + 1):
		_todo.append(s)


func _invalid_arg(args: ArenaArgs) -> String:
	for flag: String in [SEEDS, TICKS, TOUGH]:
		@warning_ignore("return_value_discarded")
		args.values.erase(flag)
	args.values["--seed"] = str(_seed)
	return super._invalid_arg(args)


func _process(_delta: float) -> void:
	if _seed > 0 and session != null:
		_count()
		return
	if is_instance_valid(_fight):
		return
	if _todo.is_empty():
		Log.info("flat", "all seeds: %d shots, %d lying down, %d thrown flat" % _row(_sum))
		get_tree().quit(0)
		return
	RunMemory.restore({})  # what a boss learned in the seed before
	_seed = _todo[0]
	_todo.remove_at(0)
	_fight = (load(scene_file_path) as PackedScene).instantiate()
	add_child(_fight)


static func _row(v: Vector3i) -> Array:
	return [v.x, v.y, v.z]


func _count() -> void:
	var arena: CombatArena = session.stage.arena
	if arena.tick == _last:
		return
	_last = arena.tick
	if _tough:
		TellState.keep_up(session.stage, KIND)
	for h: Fighter in arena.hostiles:
		if h.archetype != KIND or not h.alive() or arena.squad_ai == null:
			continue
		var rig: CutRig = cast.rigs.rig_for(h.id)
		var flat: bool = rig != null and StreetWalkerFall.down(rig)
		var was: bool = _was_flat.get(h.id, false)
		_shots.z += int(flat and not was)
		_was_flat[h.id] = flat
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if mind != null and mind.agent.shot_tick == arena.tick:
			_shots.x += 1
			_shots.y += int(flat)
	if waves.done or arena.tick >= _limit or not arena.rivet.alive():
		_sum += _shots
		var told: Array = [_seed] + _row(_shots) + [_last, session.world.loop().state_hash()]
		Log.info(
			"flat", "seed %d: %d shots, %d lying down, %d thrown flat; tick %d, state %s" % told
		)
		_seed = 0
		set_process(false)
		queue_free()


func _run_headless() -> void:
	_set_crowd()
	var arena: CombatArena = session.stage.arena
	var gun: CopGunLow = CopGunLow.new()
	gun.arena = arena
	var up: Dictionary[int, int] = {}  # fighter -> ticks his gun has been up
	var n: Vector4i = Vector4i.ZERO  # shots, shots unseen, ticks up, ticks
	while not waves.done and arena.tick < _limit and arena.rivet.alive():
		session.step()
		for h: Fighter in arena.hostiles:
			var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
			if h.archetype != KIND or not h.alive() or mind == null:
				continue
			var before: int = up.get(h.id, 0)
			up[h.id] = before + 1 if gun.raised(h) else 0
			var fired: bool = mind.agent.shot_tick == arena.tick
			n += Vector4i(int(fired), int(fired and before < SEEN_TICKS), int(up[h.id] > 0), 1)
	gun.free()
	var told: Array = [_seed, n.x, n.y, 100.0 * n.z / maxi(1, n.w), n.w]
	Log.info("flat", "seed %d: %d shots, %d unseen; gun up %.0f %% of %d ticks" % told)
	_seed = 0
	queue_free()
