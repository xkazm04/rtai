extends Node
## n32-g05b: scenario_prologue_handover's save + cold Continue, with the live and the replayed
## state hash per tick. Plays the menu prologue (PrologueMenuDrive, autosave on) to the
## street_call checkpoint, then replays that checkpoint's tape in a fresh chapter the way
## NewGamePath.accept does and logs the first tick whose hash differs (phase, Rivet, hostiles).
## --seed=<n> (default 7), --foe-moves=legacy passes through, --result=<abs dir> (save root).

const KNOWN_FLAGS: PackedStringArray = ["--foe-moves", "--result", "--seed"]
const MENU: PackedScene = preload("res://boot/quest1.tscn")
const PROLOGUE: PackedScene = preload("res://boot/prologue/prologue.tscn")

var _live: Dictionary[int, String] = {}
var _rows: Dictionary[int, String] = {}
var _minds: Dictionary[int, String] = {}


func _ready() -> void:
	var out: String = LaunchArgs.value("--result")
	var seed_text: String = LaunchArgs.value("--seed")
	var flags: PackedStringArray = ["--seed=" + ("7" if seed_text.is_empty() else seed_text)]
	if LaunchArgs.has("--foe-moves"):
		@warning_ignore("return_value_discarded")
		flags.append("--foe-moves=" + LaunchArgs.value("--foe-moves"))
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out)
	Save.use_root(out)
	LaunchArgs.parse(flags)
	var cp: Checkpoint = _play()
	if cp == null:
		Log.error("continue-probe", "no street_call checkpoint")
		get_tree().quit(1)
		return
	var first: int = _replay(cp)
	Log.info("continue-probe", "checkpoint tick %d first divergent tick %d" % [cp.tick, first])
	get_tree().quit(0)


func _play() -> Checkpoint:
	var game: Quest1Game = MENU.instantiate() as Quest1Game
	game.new_game_path.campaign_menu = true
	game.settings_path = ""
	game.save_path = Checkpoint.DEFAULT_PATH
	add_child(game)
	game.boot()
	var drive: PrologueMenuDrive = PrologueMenuDrive.new()
	var issue: String = drive.press(game)
	var chapter: PrologueGame = game.new_game_path.prologue
	var cp: Checkpoint
	while issue == "" and chapter != null:
		cp = chapter.checkpoints.last
		if cp != null and cp.beat == "street_call":
			break
		issue = drive.step()
		var tick: int = chapter.world.context().clock.tick()
		_live[tick] = chapter.world.loop().state_hash()
		_rows[tick] = _row(chapter)
		_minds[tick] = _mind_state(chapter)
	if issue != "":
		Log.error("continue-probe", issue)
	chapter.release()
	game.free()
	return cp


func _replay(cp: Checkpoint) -> int:
	var chapter: PrologueGame = PROLOGUE.instantiate() as PrologueGame
	chapter.embedded = true
	chapter.boot(str(cp.master_seed))
	chapter.checkpoints = PrologueAutosave.new(chapter)
	chapter.world.add_system(chapter.checkpoints)
	chapter.checkpoints.tape.preload_history(cp.input_ticks, cp.inputs, cp.tick)
	var first: int = -1
	while chapter.world.context().clock.tick() < cp.tick:
		chapter.world.loop().step()
		var tick: int = chapter.world.context().clock.tick()
		if first < 0 and _live.has(tick) and chapter.world.loop().state_hash() != _live[tick]:
			first = tick
			Log.info("continue-probe", "live   " + _rows[tick])
			Log.info("continue-probe", "replay " + _row(chapter))
		var hidden: String = _mind_state(chapter)
		if _minds.has(tick) and hidden != _minds[tick]:
			Log.info("continue-probe", "minds differ at %d live %s" % [tick, _minds[tick]])
			Log.info("continue-probe", "minds differ at %d replay %s" % [tick, hidden])
			_minds.clear()
	chapter.release()
	chapter.free()
	return first


func _row(chapter: PrologueGame) -> String:
	var arena: CombatArena = chapter.stage.arena
	var foes: Array[Array] = []
	for h: Fighter in arena.hostiles:
		if h.alive():
			foes.append([h.id, snappedf(h.pos.x, 0.01), snappedf(h.pos.y, 0.01), h.hp])
	var row: Dictionary = {
		"t": chapter.world.context().clock.tick(),
		"ph": chapter.encounter.phase,
		"r": [snappedf(arena.rivet.pos.x, 0.001), snappedf(arena.rivet.pos.y, 0.001)],
		"hp": arena.rivet.hp,
		"foes": foes,
	}
	return JSON.stringify(row)


func _mind_state(chapter: PrologueGame) -> String:
	var parts: PackedStringArray = []
	var minds: Dictionary[int, SquadMind] = chapter.stage.arena.squad_ai.minds
	for id: int in minds:
		var mind: SquadMind = minds[id]
		@warning_ignore("return_value_discarded")
		parts.append("%d:%s|%s|%s" % [id, _vars(mind), _vars(mind.agent), _vars(mind.agent.gait)])
	return ",".join(parts)


## Script variables of `target` that are plain values (objects skipped), as one string.
func _vars(target: Object) -> String:
	var out: PackedStringArray = []
	for prop: Dictionary in target.get_property_list():
		var usage: int = prop["usage"]
		var key: StringName = prop["name"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		var value: Variant = target.get(key)
		if value is Object:
			continue
		@warning_ignore("return_value_discarded")
		out.append("%s=%s" % [key, str(value)])
	return ";".join(out)
