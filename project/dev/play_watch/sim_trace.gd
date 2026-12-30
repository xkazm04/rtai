class_name SimTrace
extends InputSource
## A fight's state as each tick begins, one JSON line a tick: the input, each random stream, a hash
## of each part of the stage and every fighter in plain numbers. It stands between the loop and the
## run's own input, so it sees what was chosen between two ticks (a card, a road) as well.
## tools/night/same_fight.mjs lays two such files beside each other and names the first tick that
## differs. It only reads, and adds nothing to the state hash.

var stage: ArenaStage
var _rng: RngRegistry
var _input: InputSource
var _file: FileAccess


## Null when `path` cannot be written. `input` is what drives the run: the bot, or its tape.
static func open(session: ArenaSession, input: InputSource, path: String) -> SimTrace:
	var out: SimTrace = SimTrace.new()
	out._file = FileAccess.open(path, FileAccess.WRITE)
	if out._file == null:
		Log.error("sim_trace", "cannot write %s" % path)
		return null
	out.stage = session.stage
	out._rng = session.world.context().rng
	out._input = input
	session.world.loop().set_input(out)
	return out


func sample(tick: int) -> TickInput:
	var state: Dictionary = row(tick)  # before the bot looks: its own dice are not the fight's
	var input: TickInput = _input.sample(tick)
	state["input"] = str(input.pack())
	if _file != null:
		@warning_ignore("return_value_discarded")
		_file.store_line(JSON.stringify(state, "", false, true))
	return input


## Closes the file (a run cut short keeps what the engine flushed).
func close() -> void:
	if _file != null:
		_file.close()
	_file = null


func row(tick: int) -> Dictionary:
	return {
		"tick": tick,
		"rng": _streams(),
		"parts": _parts(),
		"fighters": _fighters(),
	}


func _streams() -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	for id: StringName in _rng.names():
		out[String(id)] = str(_rng.stream(id).state)
	return out


func _parts() -> Dictionary[String, int]:
	var out: Dictionary[String, int] = {
		"heat": _hash(stage.heat.write_state),
		"router": _hash(stage.router.write_state),
		"arena": _hash(stage.arena.write_state),
	}
	if stage.pilot != null:
		out["pilot"] = _hash(stage.pilot.write_state)
	for i: int in stage.hooks.size():
		var hook: ArenaHook = stage.hooks[i]
		var script: Script = hook.get_script()
		out["%02d %s" % [i, script.get_global_name()]] = _hash(hook.write_state)
	return out


func _fighters() -> Dictionary[String, Array]:
	var out: Dictionary[String, Array] = {"rivet": _numbers(stage.arena.rivet)}
	for foe: Fighter in stage.arena.hostiles:
		out["%d %s" % [foe.id, foe.archetype]] = _numbers(foe)
	return out


static func _numbers(f: Fighter) -> Array[float]:
	return [f.pos.x, f.pos.y, f.hp, f.facing.x, f.facing.y, f.cooldown, f.tell_left, f.swing_left]


static func _hash(writer: Callable) -> int:
	var buf: StreamPeerBuffer = StreamPeerBuffer.new()
	writer.call(buf)
	return hash(buf.data_array)
