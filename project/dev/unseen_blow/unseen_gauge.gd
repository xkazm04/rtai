extends Node
## n45 unseen-blow: plays whole street fights without a picture and says of every loss of health
## whether a player could see who did it (UnseenWatch). One line a fight, one table an arm.
##   node tools/dev/run.mjs project/dev/unseen_blow/unseen_gauge.tscn --unseen-seeds=300-319
##     [--unseen-arms=off,on] [--unseen-switch=--unseen-blow-n45] [--unseen-bots=average]
##     [--unseen-wave=5] [--unseen-ticks=3000] [--unseen-bare=on: no weapon is ever picked]
##     [--unseen-tough=on: the slam course] [--unseen-loadout=ghost_tonnage]
##     [--unseen-tell=on: a line for each unseen blow]

const KNOWN_FLAGS: PackedStringArray = [
	"--unseen-seeds",
	"--unseen-arms",
	"--unseen-switch",
	"--unseen-bots",
	"--unseen-wave",
	"--unseen-ticks",
	"--unseen-bare",
	"--unseen-tough",
	"--unseen-loadout",
	"--unseen-tell",
]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")
const HARD: Array[StringName] = [&"patrol_cop", &"riot_cop", &"swat", &"contractor"]

var _args: ArenaArgs
var _limit: int = 3000
var _sum: Dictionary[String, float] = {}
var _why: Dictionary[String, int] = {}
var _who: Dictionary[String, int] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(_args, KNOWN_FLAGS)
	if problem != "":
		Log.error("unseen", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	_limit = _args.text("--unseen-ticks", "3000").to_int()
	for arm: String in _args.text("--unseen-arms", "off").split(","):
		_arm(arm)
	get_tree().quit(0)


func _arm(arm: String) -> void:
	_sum.clear()
	_why.clear()
	_who.clear()
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var flag: String = _args.text("--unseen-switch", "--unseen-blow-n45")
	if LaunchArgs.is_known(flag):
		given += PackedStringArray(["%s=%s" % [flag, arm]])
	if _args.text("--unseen-bare") == "on":
		given += PackedStringArray(["--pick-filter=weapon_"])
	LaunchArgs.parse(given)
	for bot: String in _args.text("--unseen-bots", "average").split(","):
		for s: int in seeds(_args.text("--unseen-seeds", "300-319")):
			_fight(s, StringName(bot), arm)
	Log.info("unseen", "%s all: %s" % [arm, JSON.stringify(_sum)])
	Log.info("unseen", "%s why: %s" % [arm, JSON.stringify(_why)])
	Log.info("unseen", "%s who: %s" % [arm, JSON.stringify(_who)])


## `300-309`, or `300,304-306`.
static func seeds(text: String) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for part: String in text.split(","):
		var span: PackedStringArray = part.split("-")
		out.append_array(range(span[0].to_int(), span[-1].to_int() + 1))
	return out


func _fight(s: int, bot: StringName, arm: String) -> void:
	var case: WaveCase = WaveCase.new()
	case.seed = s
	case.start_wave = _args.text("--unseen-wave", "5").to_int()
	case.loadout = _args.text("--unseen-loadout")
	RunMemory.restore({})
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var hands: GauntletTestPlayer = GauntletTestPlayer.new()
	hands.configure(bot, &"random", s)
	var play: WavePlay = case.open(events, data, hands)
	play.owned = [events, data]
	play.loop().set_input(hands)
	var arena: CombatArena = play.session.stage.arena
	var watch: UnseenWatch = UnseenWatch.new(arena)
	while play.session.tick() < _limit and not play.over() and arena.rivet.alive():
		if _args.text("--unseen-tough") == "on":
			for kind: StringName in HARD:
				TellState.keep_up(play.session.stage, kind)
		play.step()
		watch.step()
	_tell("%s %s %d" % [arm, bot, s], play, watch)
	play.close()


func _tell(named: String, play: WavePlay, w: UnseenWatch) -> void:
	var row: Dictionary[String, float] = {
		"fights": 1,
		"ticks": play.session.tick(),
		"waves": play.run.waves.size(),
		"fell": int(not play.session.stage.arena.rivet.alive()),
		"blows": w.blows,
		"hurts": w.hurts,
		"lost_hp": snappedf(w.lost, 0.1),
		"others": w.others,
		"unseen": w.lines.size(),
		"bursts": w.bursts,
		"bare_bursts": w.bare,
		"batons": w.batons,
		"arm_hidden": w.arm_hidden,
	}
	for key: String in row:
		_sum[key] = _sum.get(key, 0.0) + row[key]
	for key: String in w.by_reason:
		_why[key] = _why.get(key, 0) + w.by_reason[key]
	for key: String in w.by_kind:
		_who[key] = _who.get(key, 0) + w.by_kind[key]
	var state: String = play.loop().state_hash().left(10)
	Log.info("unseen", "%s %s state %s" % [named, JSON.stringify(row), state])
	if _args.text("--unseen-tell") == "on":
		for line: String in w.lines:
			Log.info("unseen", "  " + line)
