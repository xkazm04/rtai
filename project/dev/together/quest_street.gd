extends Node
## n45 all-on: does quest 1 still come to its end with the run's switches on (traffic, free-spot and
## the rest share its street)? The scripted pad of the quest's own bench plays it, headless; one
## line a beat with the tick it was reached, then where it ended and the longest stretch in which
## Rivet's place did not change by STILL_M.
## Usage: node tools/dev/run.mjs quest_street --n45=on [--street-ticks=40000]

const KNOWN_FLAGS: PackedStringArray = ["--street-ticks"]
const QUEST: String = "res://boot/quest1.tscn"
const STILL_M: float = 0.5

var _was: Vector2 = Vector2.INF
var _since: int = 0
var _longest: int = 0
var _longest_at: int = 0


func _ready() -> void:
	var most: int = roundi(ArenaArgs.parse().number("--street-ticks", 40000.0))
	var game: Quest1Game = (load(QUEST) as PackedScene).instantiate() as Quest1Game
	game.save_path = ""
	game.settings_path = ""
	add_child(game)
	game.card.start_button.pressed.emit()
	var s: Quest1Session = game.session
	s.world.set_process(false)
	s.live.viewport = null
	var driver: CollectCallInputDriver = CollectCallInputDriver.new(s.stage, s.system)
	var beat: String = ""
	while s.tick() < most and not driver.done():
		driver.act()
		s.step()
		if s.beat_id() != beat:
			beat = s.beat_id()
			Log.info("quest_street", "tick %d beat %s" % [s.tick(), beat])
		_watch(s)
	driver.release()
	var on: PackedStringArray = PackedStringArray()
	for flag: String in ["--traffic-n45", "--free-spot-n45", "--chase-clean-n45", "--walk-in-n45"]:
		if LaunchArgs.on(flag):
			@warning_ignore("return_value_discarded")
			on.append(flag)
	Log.info("quest_street", "on: %s; state %s" % [", ".join(on), s.world.loop().state_hash()])
	Log.info(
		"quest_street",
		(
			"%s at tick %d in beat %s; longest still %d ticks from %d"
			% ["DONE" if driver.done() else "NOT DONE", s.tick(), beat, _longest, _longest_at]
		)
	)
	get_tree().quit(0 if driver.done() else 1)


func _watch(s: Quest1Session) -> void:
	var at: Vector2 = s.stage.arena.rivet.pos
	if at.distance_to(_was) > STILL_M:
		_was = at
		_since = s.tick()
	elif s.tick() - _since > _longest:
		_longest = s.tick() - _since
		_longest_at = _since
