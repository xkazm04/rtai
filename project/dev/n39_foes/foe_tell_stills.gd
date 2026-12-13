extends SceneTree
## n39 foes: the tell stills of the new kinds, through the n33 tell studio (the real brains run
## one attack against a pinned Rivet; idle | mid-tell | strike at 32 and 64 px/m on a matte).
## Writes tells_<ppm>.png and tells.json (gtai.foe-tells/1) like tell_stills; the register's
## `tells` stage reads the kinds' rows once they are merged into its evidence file.
## node tools/dev/run.mjs foe_tell_stills --windowed --out=<abs dir> [--pitch=55]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--pitch"]
## label, archetype, Rivet's distance in metres (a first attack from its range, a close one inside).
const KINDS: Array = [
	["winch_hook", &"winch", 7.0],
	["winch_punch", &"winch", 2.0],
	["pouncer_leap", &"pouncer", 6.0],
	["pouncer_rake", &"pouncer", 1.4],
	["lobber_lob", &"lobber", 8.0],
	["lobber_swat", &"lobber", 2.0],
	["snapper_snap", &"snapper", 4.5],
]


func _initialize() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	var src: GDScript = load("res://dev/n39_foes/foe_tell_studio.gd")
	if not out.is_absolute_path() or src == null or not src.can_instantiate():
		printerr("foe_tell_stills needs --out=<absolute dir> and the tell studio")
		quit(2)
		return
	var rig: Node = src.new()
	rig.set("kinds", KINDS)
	rig.set("out", out)
	rig.set("pitch", 55 if args.text("--pitch").is_empty() else args.text("--pitch").to_int())
	rig.set("sig", "")
	root.add_child(rig)
