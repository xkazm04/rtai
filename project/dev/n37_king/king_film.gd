extends SceneTree
## n37 king (dev only, never shipped): films the King's fight with a camera on HIM and writes his
## grounding numbers per tick. Loads KingFilmRun at run time (a -s main script must not name global
## classes at parse time). Settings come from the environment so LaunchArgs sees only game flags:
## KING_OUT=<abs dir> (probe.json and stills), KING_STILLS=<t,t,a-b>, KING_CAM=king|mid|off.
## Usage: <godot> --rendering-driver d3d12 --path project -s res://dev/n37_king/king_film.gd
##   [--write-movie <abs.avi>] --fixed-fps 60 --quit-after 1800 -- --boss=king --bot=boss --rigs ...

const RUN: String = "res://dev/n37_king/king_film_run.gd"


func _initialize() -> void:
	var script: GDScript = load(RUN) as GDScript
	if script == null or not script.can_instantiate():
		printerr("king_film: %s does not compile" % RUN)
		quit(1)
		return
	var run: Node = script.new()
	root.add_child(run)
