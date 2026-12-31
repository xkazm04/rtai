extends Node
## n45 souls-feel: plays whole street fights without a picture, all four souls in hand, and counts
## what became of every press of a soul key. One line a fight, one table a soul.
##   node tools/dev/run.mjs project/dev/souls_feel/souls_gauge.tscn --feel-seeds=300-309
##     [--feel-arms=off,on] [--feel-wave=3] [--feel-ticks=3000] [--feel-tell=on]
##     [--feel-hand=hasty: he presses the moment a foe is near] (a wave that divides by 5 is a boss)

const KNOWN_FLAGS: PackedStringArray = [
	"--feel-seeds",
	"--feel-arms",
	"--feel-wave",
	"--feel-ticks",
	"--feel-tell",
	"--feel-hand",
]
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")
const Unseen = preload("res://dev/unseen_blow/unseen_gauge.gd")
const FLAG: String = "--souls-feel-n45"
const LOADOUT: String = "ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage"

var _args: ArenaArgs
var _sum: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	_args = ArenaArgs.parse()
	var problem: String = StreetEntry.invalid_flag(_args, KNOWN_FLAGS)
	if problem != "":
		Log.error("souls-feel", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	for arm: String in _args.text("--feel-arms", "off").split(","):
		_sum.clear()
		var given: PackedStringArray = OS.get_cmdline_user_args()
		if LaunchArgs.is_known(FLAG):
			given += PackedStringArray(["%s=%s" % [FLAG, arm]])
		LaunchArgs.parse(given)
		for s: int in Unseen.seeds(_args.text("--feel-seeds", "300-309")):
			_fight(s, arm)
		for soul: String in _sum:
			Log.info("souls-feel", "%s all %s: %s" % [arm, soul, JSON.stringify(_sum[soul])])
	get_tree().quit(0)


func _fight(s: int, arm: String) -> void:
	var case: WaveCase = WaveCase.new()
	case.seed = s
	case.start_wave = _args.text("--feel-wave", "3").to_int()
	case.loadout = LOADOUT
	RunMemory.restore({})
	var events: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var hand: SoulHand = SoulHand.new()
	hand.hasty = _args.text("--feel-hand") == "hasty"
	hand.configure(&"average", &"random", s)
	var play: WavePlay = case.open(events, data, hand)
	play.owned = [events, data]
	play.loop().set_input(hand)
	var stage: ArenaStage = play.session.stage
	var watch: SoulWatch = SoulWatch.new(stage, hand)
	var limit: int = _args.text("--feel-ticks", "3000").to_int()
	while play.session.tick() < limit and not play.over() and stage.arena.rivet.alive():
		play.step()
		watch.step()
	for p: SoulWatch.Press in watch.done:
		_count(p, s)
	var row: Array = [arm, s, play.session.tick(), watch.done.size(), play.loop().state_hash()]
	Log.info("souls-feel", "%s seed %d ticks %d presses %d state %s" % row)
	play.close()


func _count(p: SoulWatch.Press, s: int) -> void:
	var keys: Array[String] = ["presses", String(p.out)]
	if p.went > p.tick:
		keys.append("kept")
	if p.struck >= 0:
		keys.append("struck")
		if p.hits == 0:
			keys.append("air")
		if p.hit_foe:
			keys.append("hit_foe")
		elif p.foe_gone:
			keys.append("foe_gone")
		else:
			keys.append("missed_foe")
	for soul: String in [String(p.form), "every"]:
		var row: Dictionary = _sum.get_or_add(soul, {})
		for key: String in keys:
			row[key] = row.get(key, 0) + 1
		row["hits"] = row.get("hits", 0) + p.hits
		row["kills"] = row.get("kills", 0) + p.kills
		if p.went > p.tick:
			row["kept_ticks"] = row.get("kept_ticks", 0) + p.went - p.tick
	if _args.text("--feel-tell") == "on":
		var line: Array = [s, p.tick, p.form, p.out, p.went - p.tick, p.struck - p.tick]
		line.append_array([p.hits, p.kills, p.hit_foe, p.foe_gone, p.foe.id, p.foe.kind])
		line.append_array([p.foe_m, p.clock, p.note])
		Log.info(
			"souls-feel",
			(
				(
					"  s%d t%d %s %s went+%d struck+%d hits=%d kills=%d foe=%s gone=%s"
					+ " id=%s kind=%s %.1fm clock=%d %s"
				)
				% line
			)
		)
