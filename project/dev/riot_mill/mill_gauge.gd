extends Node
## n45 riot-mill: plays whole fights without a picture and counts the foes a player has to go and
## fetch (MillWatch), with the reason, and the foes who stand in one another; one line a fight and
## one for all of them. The fight is not touched.
##   node tools/dev/run.mjs project/dev/riot_mill/mill_gauge.tscn --mill-seeds=300-309
##     [--mill-bots=average,expert] [--mill-wave=5] [--mill-ticks=3000] [--riot-mill-n45=on]
##     [--mill-tough=on: men take eight times as much and Rivet stays whole (the slam course)]
##     [--mill-loadout=ghost_tonnage] [--mill-tell=on: a line for every case]
##     [--mill-keep=<abs file.json>: the tape of the last fight, for the gauntlet's --play-tape]

const KNOWN_FLAGS: PackedStringArray = [
	"--mill-seeds",
	"--mill-bots",
	"--mill-wave",
	"--mill-ticks",
	"--mill-tough",
	"--mill-loadout",
	"--mill-tell",
	"--mill-keep"
]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")
const HARD: Array[StringName] = [&"patrol_cop", &"riot_cop", &"swat", &"contractor"]

var _limit: int = 3000
var _tough: bool = false
var _tell_all: bool = false
var _loadout: String = ""
var _keep: String = ""
var _sum: Dictionary[String, int] = {}
var _by: Dictionary[String, int] = {}


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(args, KNOWN_FLAGS)
	if problem != "":
		Log.error("mill", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	_limit = args.text("--mill-ticks", "3000").to_int()
	_tough = args.text("--mill-tough") == "on"
	_tell_all = args.text("--mill-tell") == "on"
	_loadout = args.text("--mill-loadout")
	_keep = args.text("--mill-keep")
	var span: PackedStringArray = args.text("--mill-seeds", "300-309").split("-")
	for bot: String in args.text("--mill-bots", "average,expert").split(","):
		for s: int in range(span[0].to_int(), span[-1].to_int() + 1):
			_fight(s, StringName(bot), args.text("--mill-wave", "5").to_int())
	Log.info("mill", "all: %s" % JSON.stringify(_sum))
	Log.info("mill", "why: %s" % JSON.stringify(_by))
	get_tree().quit(0)


func _fight(s: int, bot: StringName, wave: int) -> void:
	var case: WaveCase = WaveCase.new()
	case.seed = s
	case.start_wave = wave
	case.loadout = _loadout
	RunMemory.restore({})
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var hands: FuzzMutant = FuzzMutant.new()
	hands.configure(bot, &"random", s)
	var play: WavePlay = case.open(events, data, hands)
	play.owned = [events, data]
	play.loop().set_input(hands)
	if _keep != "":
		play.loop().start_recording()
	var arena: CombatArena = play.session.stage.arena
	var watch: MillWatch = MillWatch.new(arena)
	var waves: Array[int] = []
	while play.session.tick() < _limit and not play.over() and arena.rivet.alive():
		if _tough:
			for kind: StringName in HARD:
				TellState.keep_up(play.session.stage, kind)
		watch.before()
		play.step()
		watch.step()
		if play.run.waves.size() > waves.size():
			waves.append(play.session.tick())
	if _keep != "" and play.loop().finish_recording().save(_keep) != OK:
		Log.error("mill", "cannot save %s" % _keep)
	_tell("%s %d" % [bot, s], play, watch, waves)
	play.close()


func _tell(named: String, play: WavePlay, w: MillWatch, waves: Array[int]) -> void:
	var row: Dictionary[String, int] = {
		"fights": 1,
		"ticks": play.session.tick(),
		"waves": waves.size(),
		"wave_ticks": waves[-1] - waves[0] if waves.size() > 1 else 0,
		"fell": int(not play.session.stage.arena.rivet.alive()),
		"cases": w.cases.size(),
		"with_cases": int(not w.cases.is_empty()),
		"case_ticks": w.case_ticks,
		"foe_ticks": w.foe_ticks,
		"piles": w.piles.size(),
		"pile_ticks": w.pile_ticks,
		"shots": w.shots,
		"blows": w.blows,
		"hurts": w.hurts,
		"lost_hp": roundi(w.lost),
	}
	for key: String in row:
		_sum[key] = _sum.get(key, 0) + row[key]
	for key: String in w.by:
		_by[key] = _by.get(key, 0) + w.by[key]
	var state: String = play.loop().state_hash().left(10)
	Log.info("mill", "%s %s state %s" % [named, JSON.stringify(row), state])
	if not _tell_all:
		return
	for line: String in w.cases:
		Log.info("mill", "  " + line)
	for line: String in w.piles:
		Log.info("mill", "  heap: " + line)
