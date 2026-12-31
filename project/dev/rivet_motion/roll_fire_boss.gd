extends "res://dev/arena/arena_game.gd"
## n45 roll-fire (dev): RollFire's count in a boss fight, one gun a run: the boss bot with
## RollFireBot's finger on the trigger. It does not get out of the way, so Rivet is hit and thrown.
## node tools/dev/run.mjs res://dev/rivet_motion/roll_fire_boss.tscn --rf-ticks=3000
##   --boss=torque --bot=boss --boss-cam --weapon=<id>

const KNOWN_FLAGS: PackedStringArray = ["--rf-ticks", "--rf-roll"]
const FIXED_FPS: int = 60

var _ticks: int = 3000
var _over: bool = false
var _watch: RollFireLog


func _ready() -> void:
	super._ready()
	var args: ArenaArgs = ArenaArgs.parse()
	RollFireBot.rolls = args.text("--rf-roll") != "off"
	_ticks = int(args.number("--rf-ticks", 3000.0))
	_watch = RollFireLog.attach(self, session.stage, cast, view.fx_view)
	_watch.want = StringName(args.text("--weapon"))
	@warning_ignore("return_value_discarded")
	get_tree().process_frame.connect(_look)


func _boss_bot(args: ArenaArgs) -> InputSource:
	return Finger.new(super._boss_bot(args), session)


func _look() -> void:
	session.stage.arena.rivet.hp_floor = 1.0
	if _over or session.tick() < _ticks:
		return
	_over = true
	var state: String = str(session.world.loop().state_hash()).left(12)
	Log.info("roll_fire", "%s | hash %s" % [_watch.line(), state])
	for row: String in _watch.told.slice(0, 40):
		Log.info("roll_fire", "  " + row)
	Log.info("roll_fire", "blind %s" % _watch.blind)
	_quit()


class Finger:
	extends InputSource
	var _bot: InputSource
	var _session: ArenaSession

	func _init(bot: InputSource, p_session: ArenaSession) -> void:
		_bot = bot
		_session = p_session

	func sample(tick: int) -> TickInput:
		var was: TickInput = _bot.sample(tick)
		return RollFireBot.finger(was, tick, _session.stage, _session.actions)
