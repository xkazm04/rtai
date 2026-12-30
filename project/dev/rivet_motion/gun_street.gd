extends Node
## n45 guns-all (dev): the average bot's street fight once with every weapon a fight hands out, in
## one engine, drawn as a window draws it. GunLog writes <out>/<weapon>.tsv, the state each fight
## ends in goes to <out>/hashes.txt. node tools/dev/run.mjs res://dev/rivet_motion/gun_street.tscn
##   --guns-out=<folder> [--guns=katana,gatling] [--gun-ticks=3600] [--gun-seed=1]

const KNOWN_FLAGS: PackedStringArray = ["--guns-out", "--guns", "--gun-ticks", "--gun-seed"]
const FIXED_FPS: int = 60
const FIGHT: GDScript = preload("res://dev/rivet_motion/stop_fight.gd")
const GUNS: String = (
	"pistol,gloria,machine_pistol,assault-rifle,hand_cannon,plasma_rifle,gatling,flamethrower,"
	+ "rocket_launcher,electro_baton,plasma_sword,katana,chainsaw"
)
const RIFLE: String = "assault-rifle"

var _hashes: PackedStringArray = []
var _rifle: Node = null


func _ready() -> void:
	_run.call_deferred()


## No fight starts with the rifle, it lies on the ground: he is handed one, and the next when empty.
func _process(_delta: float) -> void:
	if _rifle == null or not is_instance_valid(_rifle):
		return
	var stage: CollectCallStage = _stage_of(_rifle)
	var carry: RivetCarry = stage.pilot.carry if stage.pilot != null else null
	if carry != null and stage.tick > 5 and stage.arena.rivet.weapon != &"assault-rifle":
		carry.take(&"assault-rifle", stage.arena)
		carry.select(carry.slot_of(&"assault-rifle"), stage.arena, &"assault-rifle")


static func _stage_of(fight: Node) -> CollectCallStage:
	var session: GauntletSession = fight.get("session")
	return session.stage


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--guns-out")
	for gun: String in args.text("--guns", GUNS).split(","):
		var fight: Node = FIGHT.new()
		fight.set("case_seed", int(args.number("--gun-seed", 1.0)))
		fight.set("case_gun", "" if gun == RIFLE else "weapon_" + gun)
		fight.set("max_ticks", int(args.number("--gun-ticks", 3600.0)))
		add_child(fight)
		var cast: ArenaRigs = fight.get("cast")
		var to: String = out.path_join(gun + ".tsv")
		var gun_log: GunLog = GunLog.attach(fight, _stage_of(fight), cast, to)
		gun_log.want = gun
		_rifle = fight if gun == RIFLE else null
		var told: Array = await Signal(fight, &"over")
		var line: String = "%s tick %s hash %s" % [gun, told[0], told[1]]
		Log.info("gun_street", line)
		@warning_ignore("return_value_discarded")
		_hashes.append(line)
		fight.queue_free()
		await get_tree().process_frame
	var file: FileAccess = FileAccess.open(out.path_join("hashes.txt"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string("\n".join(_hashes) + "\n")
	get_tree().quit(0 if ok else 1)
