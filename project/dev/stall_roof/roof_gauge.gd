extends Node
## n45 stall-roof: plays whole fights without a picture and counts who is in a prop and who is
## painted on its roof (RoofWatch).
##   node tools/dev/run.mjs project/dev/stall_roof/roof_gauge.tscn --roof-seeds=300-319
##     [--roof-mode=gauntlet|survival] [--roof-arms=off,on] [--roof-wave=5] [--roof-ticks=3000]
##     [--roof-tell=on: a line for every visit]

const KNOWN_FLAGS: PackedStringArray = [
	"--roof-seeds", "--roof-mode", "--roof-arms", "--roof-wave", "--roof-ticks", "--roof-tell"
]
const FLAG: String = "--stall-roof-n45"
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")

var _args: ArenaArgs
var _sums: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(_args, KNOWN_FLAGS)
	if problem != "":
		Log.error("roof", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	for arm: String in _args.text("--roof-arms", "off").split(","):
		_sums.clear()
		var given: PackedStringArray = OS.get_cmdline_user_args()
		if LaunchArgs.is_known(FLAG):
			given += PackedStringArray(["%s=%s" % [FLAG, arm]])
		LaunchArgs.parse(given)
		for s: int in _seeds(_args.text("--roof-seeds", "300-319")):
			_fight(s, arm)
		for key: String in _sums:
			Log.info("roof", "%s all %s: %s" % [arm, key, JSON.stringify(_sums[key])])
	get_tree().quit(0)


## `300-309`, or `300,304-306`.
static func _seeds(text: String) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for part: String in text.split(","):
		var span: PackedStringArray = part.split("-")
		out.append_array(range(span[0].to_int(), span[-1].to_int() + 1))
	return out


func _fight(s: int, arm: String) -> void:
	var case: WaveCase = WaveCase.new()
	case.mode = StringName(_args.text("--roof-mode", "gauntlet"))
	case.seed = s
	case.start_wave = _args.text("--roof-wave", "5").to_int()
	RunMemory.restore({})
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var hands: GauntletTestPlayer = GauntletTestPlayer.new()
	hands.configure(&"average", &"random", s)
	var play: WavePlay = case.open(events, data, hands)
	play.owned = [events, data]
	play.loop().set_input(hands)
	var stage: ArenaStage = play.session.stage
	var street: GauntletStreet = play.session.street if case.mode == &"gauntlet" else null
	var watch: RoofWatch = RoofWatch.new(stage, street)
	if street != null:
		var ids: Array = street.window.map(func(b: GauntletSegment) -> StringName: return b.id)
		Log.info("roof", "seed %d begins in %s" % [s, ids])
	var limit: int = _args.text("--roof-ticks", "3000").to_int()
	while play.session.tick() < limit and not play.over() and stage.arena.rivet.alive():
		play.step()
		watch.step()
	var state: String = play.loop().state_hash().left(10)
	var told: Array = [arm, s, play.session.tick(), watch.inside, watch.behind, state]
	Log.info("roof", "%s seed %d, %d ticks: in %s, on a roof %s, state %s" % told)
	if _args.text("--roof-tell") == "on":
		for line: String in watch.spells:
			Log.info("roof", "  " + line)
	_add("ticks", {"all": play.session.tick()})
	_add("ticks inside", watch.inside)
	_add("times inside", watch.visits)
	_add("ticks on a roof", watch.behind)
	_add("on what", watch.on_what)
	play.close()


func _add(key: String, from: Dictionary[String, int]) -> void:
	var sum: Dictionary = _sums.get_or_add(key, {})
	for k: String in from:
		var was: int = sum.get(k, 0)
		sum[k] = was + from[k]
