class_name MoveStreet
extends "res://dev/gauntlet/gauntlet.gd"
## Use the live pick-view branch of the actual gauntlet scene even with a headless display.
## Its original physics callback advances the bot, pick holds and 120-frame card selections.

var measured_seed: int
var trace: MoveContacts = MoveContacts.new()


func _open_street(args: ArenaArgs) -> GauntletSession:
	run.seed = measured_seed
	return super._open_street(args)


func _invalid_arg(args: ArenaArgs) -> String:
	var game: ArenaArgs = ArenaArgs.new()
	game.values = args.values.duplicate()
	for key: String in ["--out", "--commit"]:
		@warning_ignore("return_value_discarded")
		game.values.erase(key)
	return super._invalid_arg(game)


func _run_headless() -> void:
	_open_view(true)
	trace.bind(session, _cast(), view)
	process_priority = 999


## 04b: n33-fight-02c's gauntlet keeps its ArenaRigs local (a child), not the later `cast` field.
func _cast() -> ArenaRigs:
	for n: Node in get_children():
		if n is ArenaRigs:
			return n as ArenaRigs
	return null


func _process(_delta: float) -> void:
	if session != null:
		trace.sample()


func save(path: String, commit: String) -> bool:
	var summary: Dictionary = run.to_result()
	summary["measured_commit"] = commit
	summary["swings"] = trace.swings
	summary["last_tick"] = session.stage.tick
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(summary) + "\n")
