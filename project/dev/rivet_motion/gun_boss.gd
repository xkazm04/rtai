extends "res://dev/arena/arena_game.gd"
## n45 guns-all (dev): the arena's boss fight with GunLog on Rivet, for --gun-ticks ticks.
## node tools/dev/run.mjs res://dev/rivet_motion/gun_boss.tscn --gun-log=<file> --gun-ticks=3600
##   --boss=torque --bot=boss --boss-cam --weapon=<id> (a blade: --boss-blade=<id>)

const KNOWN_FLAGS: PackedStringArray = ["--gun-log", "--gun-ticks", "--boss-blade"]
const FIXED_FPS: int = 60

var _ticks: int = 3600
var _over: bool = false


func _ready() -> void:
	super._ready()
	var args: ArenaArgs = ArenaArgs.parse()
	_ticks = int(args.number("--gun-ticks", 3600.0))
	var path: String = args.text("--gun-log")
	var gun: GunLog = GunLog.attach(self, session.stage, cast, path)
	gun.want = args.text("--weapon", args.text("--boss-blade"))
	@warning_ignore("return_value_discarded")
	get_tree().process_frame.connect(_watch)


func _watch() -> void:
	if _over or session.tick() < _ticks:
		return
	_over = true
	var hash_now: String = str(session.world.loop().state_hash())
	Log.info("gun_boss", "tick %d hash %s" % [session.tick(), hash_now])
	_quit()
