extends Node
## n45 small-faults: plays whole street fights without a picture and counts the plain faults of the
## foes (FootWatch), one line a seed and one for all.
##   node tools/dev/run.mjs project/dev/small_faults/faults_gauge.tscn --gauge-seeds=200-209
##     [--gauge-wave=5] [--gauge-ticks=3000] [--gauge-tape=<abs tape>] [--small-faults-n45=on]
##     [--gauge-tough=on: the men take eight times as much, Rivet stays whole]
##     [--gauge-loadout=ghost_tonnage]
##     [--gauge-keep=<abs file.json>: the tape of the last seed, for the gauntlet's --play-tape]
## --gauge-tape plays that tape's words instead (the fights part where the mend acts).

const KNOWN_FLAGS: PackedStringArray = [
	"--gauge-seeds",
	"--gauge-wave",
	"--gauge-ticks",
	"--gauge-tape",
	"--gauge-tough",
	"--gauge-loadout",
	"--gauge-keep"
]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")

var _errors: FuzzErrors = FuzzErrors.new()
var _limit: int = 3000
var _tough: bool = false
var _loadout: String = ""
var _keep: String = ""
var _sum: Dictionary[String, int] = {}


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(args, KNOWN_FLAGS)
	if problem != "":
		Log.error("gauge", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	OS.add_logger(_errors)
	_limit = args.text("--gauge-ticks", "3000").to_int()
	_tough = args.text("--gauge-tough") == "on"
	_loadout = args.text("--gauge-loadout")
	_keep = args.text("--gauge-keep")
	var tape: String = args.text("--gauge-tape")
	if tape != "":
		_play_tape(ReplayLog.load_file(tape))
	else:
		var span: PackedStringArray = args.text("--gauge-seeds", "200-209").split("-")
		for s: int in range(span[0].to_int(), span[-1].to_int() + 1):
			_play_seed(s, args.text("--gauge-wave", "5").to_int())
	OS.remove_logger(_errors)
	Log.info("gauge", "all: %s" % JSON.stringify(_sum))
	get_tree().quit(0)


func _play_seed(s: int, wave: int) -> void:
	var case: WaveCase = WaveCase.new()
	case.seed = s
	case.start_wave = wave
	case.loadout = _loadout
	var hands: FuzzMutant = FuzzMutant.new()
	hands.configure(&"average", &"random", s)
	_fight(case, hands, null)


func _play_tape(log: ReplayLog) -> void:
	_fight(WaveCase.of_log(log), FuzzTape.new(FuzzTape.of_log(log)), log)


func _fight(case: WaveCase, pilot: GauntletPilot, log: ReplayLog) -> void:
	var carried: Dictionary = log.get_meta(RunMemory.META, {}) if log != null else {}
	RunMemory.restore(carried)
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var play: WavePlay = case.open(events, data, pilot)
	play.owned = [events, data]
	if log != null:
		play.loop().choices.loose = true
		play.loop().choices.play(log.choices)
	play.loop().set_input(pilot)
	if _keep != "":
		play.loop().start_recording()
	var arena: CombatArena = play.session.stage.arena
	var watch: FootWatch = FootWatch.new(arena)
	while play.session.tick() < _limit and not play.over() and arena.rivet.alive():
		if _tough:
			for kind: StringName in [&"patrol_cop", &"riot_cop", &"swat", &"contractor"]:
				TellState.keep_up(play.session.stage, kind)
		play.step()
		watch.step()
	watch.finish()
	if _keep != "" and play.loop().finish_recording().save(_keep) != OK:
		Log.error("gauge", "cannot save %s" % _keep)
	_tell(case.seed, play, watch)
	play.close()


func _tell(s: int, play: WavePlay, w: FootWatch) -> void:
	var row: Dictionary[String, int] = {
		"ticks": play.session.tick(),
		"shots": w.shots,
		"blows": w.blows,
		"shots_lying": w.shots_flat,
		"thrown": w.thrown,
		"gun_ticks": w.gun_ticks,
		"on_the_spot": w.spots.size(),
		"spot_ticks": w.spot_ticks,
		"idle": w.idles.size(),
		"paces": w.pacers.size(),
	}
	for kind: String in w.by_kind:
		row["spot_" + kind] = w.by_kind[kind]
	for key: String in row:
		_sum[key] = _sum.get(key, 0) + row[key]
	var hash_now: String = play.loop().state_hash()
	Log.info("gauge", "seed %d %s state %s" % [s, JSON.stringify(row), hash_now.left(10)])
	for line: String in w.spots:
		Log.info("gauge", "  on the spot: " + line)
	for line: String in w.idles:
		Log.info("gauge", "  stands: " + line)
	for line: String in w.pacers:
		Log.info("gauge", "  paces: " + line)
