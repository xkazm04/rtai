extends Node
## n45 roll-fire (dev): the bot that rolls with his finger on the trigger (RollFireBot), one street
## fight a gun, all in one engine and drawn as a window draws it. A line a gun: what Rivet did,
## rounds / with no weapon in the picture / over 25 cm off the muzzle / weapon without a muzzle.
## node tools/dev/run.mjs res://dev/rivet_motion/roll_fire.tscn --rf-out=<file>
##   [--rf-guns=flamethrower,pistol] [--rf-ticks=1200] [--rf-seed=1] [--rf-ppm=96]
##   [--rf-roll=off] he stands up to be hit; [--rf-knock=60] a car's knock-down every 200 ticks

const KNOWN_FLAGS: PackedStringArray = [
	"--rf-out",
	"--rf-guns",
	"--rf-ticks",
	"--rf-seed",
	"--rf-roll",
	"--rf-ppm",
	"--rf-knock",
]
const FIXED_FPS: int = 60
const FIGHT: GDScript = preload("res://dev/rivet_motion/roll_fire_fight.gd")

var _lines: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var guns: PackedStringArray = args.text("--rf-guns").split(",", false)
	if guns.is_empty():
		for id: StringName in WeaponTable.shipped().weapons:
			@warning_ignore("return_value_discarded")
			guns.append(String(id))
	RollFireBot.rolls = args.text("--rf-roll") != "off"
	RollFireBot.knock = int(args.number("--rf-knock", 0.0))
	for gun: String in guns:
		await _fight(StringName(gun), args)
	var file: FileAccess = FileAccess.open(args.text("--rf-out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string("\n".join(_lines) + "\n")
	get_tree().quit(0 if ok else 1)


func _fight(gun: StringName, args: ArenaArgs) -> void:
	var fight: Node = FIGHT.new()
	fight.set("case_seed", int(args.number("--rf-seed", 1.0)))
	fight.set("max_ticks", int(args.number("--rf-ticks", 1200.0)))
	fight.set("gun", gun)
	fight.set("camera_ppm", args.number("--rf-ppm", 32.0))
	add_child(fight)
	var told: Array = await Signal(fight, &"over")
	var log_node: RollFireLog = fight.get("watch")
	@warning_ignore("return_value_discarded")
	_lines.append("%s | hash %s" % [log_node.line(), told[1]])
	Log.info("roll_fire", _lines[-1])
	for row: String in log_node.told.slice(0, 6):
		Log.info("roll_fire", "  " + row)
	fight.queue_free()
	await get_tree().process_frame
