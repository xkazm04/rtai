extends SceneTree
## n35 types: the weapon-switching TTK matrix (every Rivet gun and melee weapon x every enemy kind,
## front and rear, `--damage-types` off and on).
## node tools/dev/run.mjs type_ttk --out=<absolute.json> [--seeds=5] [--kinds=a+b] [--weapons=a+b]
##   [--floor=on|off] (n36 soften: the light floor in every arm; absent = the shipped default)

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--seeds", "--kinds", "--weapons", "--arms", "--floor"
]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var path: String = args.text("--out")
	if not path.is_absolute_path() or path.get_extension() != "json":
		printerr("type_ttk needs --out=<absolute.json>")
		quit(2)
		return
	var script: GDScript = load("res://dev/enemy_ai/type_ttk_run.gd")
	if script == null or not script.can_instantiate():
		quit(1)
		return
	var runner: Object = script.new()
	runner.set("seeds", maxi(int(args.number("--seeds", 5.0)), 1))
	runner.set("only_kinds", _list(args.text("--kinds")))
	runner.set("only_weapons", _list(args.text("--weapons")))
	var arms: String = args.text("--arms")
	runner.set("arms", _list(arms) if arms != "" else PackedStringArray(["off", "on"]))
	runner.set("floor", args.text("--floor"))
	var code: int = runner.call("run", path)
	quit(code)


func _list(text: String) -> PackedStringArray:
	return PackedStringArray() if text == "" else text.split("+")
