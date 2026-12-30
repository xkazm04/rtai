extends Node
## n45 block-men (dev, headless): chases by car at wanted 3 (CarChase), and what the officers at
## each roadblock do while Rivet goes by (BlockMenTally). One row a seed.
## Usage: node tools/dev/run.mjs block_men_probe --block-out=<abs .json> [--block-seeds=1-20]
##   [--block-seconds=62] [--block-watch=<from>-<to>] [--n45=on] [--block-men-n45=off]
##   [--block-arms=off,on] (each seed once with the switch off and once on, in this order)

const KNOWN_FLAGS: PackedStringArray = [
	"--block-out", "--block-seeds", "--block-seconds", "--block-watch", "--block-arms"
]
const SCHEMA: String = "gtai.block-men/1"

var _args: ArenaArgs = null


func _ready() -> void:
	_args = ArenaArgs.parse()
	_run.call_deferred()


func _run() -> void:
	var out: Dictionary = {"schema": SCHEMA}
	var now: String = "on" if LaunchArgs.on("--block-men-n45") else "off"
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var runs: Array[Dictionary] = []
	for s: int in _seeds(_args.text("--block-seeds", "1-20")):
		for arm: String in _args.text("--block-arms", now).split(","):
			LaunchArgs.parse(given + PackedStringArray(["--block-men-n45=" + arm]))
			runs.append(_one(s))
			runs[-1]["arm"] = arm
	out["runs"] = runs
	var f: FileAccess = FileAccess.open(_args.text("--block-out"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


## `1-20`, or `3,5,8`.
static func _seeds(text: String) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for part: String in text.split(","):
		var span: PackedStringArray = part.split("-")
		out.append_array(range(int(span[0]), int(span[-1]) + 1))
	return out


func _one(seed_value: int) -> Dictionary:
	var chase: CarChase = CarChase.open(self, seed_value)
	var tally: BlockMenTally = BlockMenTally.new()
	var span: PackedStringArray = _args.text("--block-watch", "").split("-", false)
	if span.size() == 2:
		tally.watch = Vector2i(int(span[0]), int(span[1]))
	var course: PackedStringArray = []
	var took: int = 0
	var ticks: int = roundi(_args.number("--block-seconds", 62.0) * SimClock.TICK_RATE)
	for tick: int in ticks:
		var t0: int = Time.get_ticks_usec()
		chase.step()
		took += Time.get_ticks_usec() - t0
		tally.see(tick, chase.city, chase._heat.roadblock, chase.cars)
		if tick % 60 == 0:
			@warning_ignore("return_value_discarded")
			course.append(chase.world.loop().state_hash())
	tally.close(chase.cars.driving)
	var end: Dictionary = chase.hands.driver.tally.to_dict()
	var res: Dictionary = {"seed": seed_value, "blocks": tally.blocks, "posted": tally.posted}
	for k: String in ["outcome", "end_s", "hp_lost", "rams", "dist_m"]:
		res[k] = end[k]
	res["step_us"] = roundi(took / float(ticks))
	res["passages"] = tally.passages
	res["course"] = " ".join(course).sha256_text()
	if not tally.lines.is_empty():
		res["watch"] = tally.lines
	chase.close()
	return res
