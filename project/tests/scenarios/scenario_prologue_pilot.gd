extends Scenario
## The same scene, input source and 60 Hz loop as --bot, stepped without rendering
## or sleeping between ticks. A missing gate, answer or accept times out in its phase.

## The retired yards keep the rules they were pinned with: they are only there to compare with.
const RETIRED_RULES: String = "--hunt-n43=off"
const ENTRY: PackedScene = preload("res://boot/prologue/prologue.tscn")
const PILOT: GDScript = preload("res://dev/bots/prologue_bot.gd")
const Watch = preload("res://dev/prologue_yard/yard_motion_watch.gd")
const BUDGET: int = 300 * SimClock.TICK_RATE
## SHA-256 over PrologueGame's sorted result JSON at the end card (torn_line and plain), measured
## before line_fire; re-pinned in n32 ground g05b (yard footprint trim + the patrol's FIGHT/TRAVEL).
const LEGACY: Dictionary[int, String] = {
	7: "06b023db239d6d950c805180b81262e82b7e9f295007bb1d8967f1c514a1aac0",
	3: "aa33010a682a4d3df13f4279834b6f229cecc94a7916d314bcbd38a734a88860",
	11: "bbbcea02b6942ef7d058d9bf3dc144c57975a788579e04d0faf35301bb02b805",
	21: "cf662e6dcf430e0385f87450265f056f29e0cde70def2f5201929a425bbc23b6",
	42: "1c4f2322e4afb215450e16bbe9d2c6c64d5c639fd3253136172bbaee4d26ea31",
}
## Finish ticks per seed, re-pinned in n32 ground g05b (items 2+3).
const LINE_FIRE_TICKS: Dictionary[int, int] = {7: 10715, 3: 9894, 11: 8986, 21: 9509, 42: 8749}
## The shipped default is arched_line: raised_line's collision, so these ticks (raised_line one
## flag away). Since the melee sweep (n31 melee 02p3b) they no longer share line_fire's run.
const RAISED_LINE_TICKS: Dictionary[int, int] = {7: 10715, 3: 10781, 11: 9442, 21: 9509, 42: 8749}
## Seed 7's sorted result bytes per collision (raised_line, arched_line and line_fire),
## re-pinned in n32 ground g05b (items 2+3: raised_line and line_fire now share seed 7's run).
const COVER_SEED_7: String = "6b5bdb4c555f41dc7cd73aa72d288dc1cccfa0caf0b26844e59dd000f8083c9d"
const LINE_FIRE_SEED_7: String = "6b5bdb4c555f41dc7cd73aa72d288dc1cccfa0caf0b26844e59dd000f8083c9d"
## arched_line since n31-19: its conveyor boxes on the drawn machines' base, 12 solid arch supports;
## re-measured in n32 ground g05b (item 2's trimmed press/forklift + item 3's FIGHT/TRAVEL patrol).
## Re-pinned at the night 43 promotion: bodies stay out of walls (--hunt-n43), so the fights run
## otherwise. Over seeds 100-139 no harder: 3 deaths with it, 9 without, every run ends.
const ARCHED_LINE_TICKS: Dictionary[int, int] = {7: 10069, 3: 9494, 11: 9566, 21: 10413, 42: 9724}
const ARCHED_SEED_7: String = "eb1fd3e144c9d948b3f7d13fbeb8687133ef49102e455603e1302f1adce969d4"


func run(tree: SceneTree) -> String:
	var reasons: Array[String] = []
	var measurements: Array[Dictionary] = []
	for dressing: String in ["", "raised_line", "line_fire", "torn_line", "plain"]:
		for seed_value: int in LINE_FIRE_TICKS:
			var flags: PackedStringArray = ["--seed=%d" % seed_value]
			if not dressing.is_empty():
				flags.append_array(["--yard-dressing=" + dressing, RETIRED_RULES])
			LaunchArgs.parse(flags)
			var reason: String = _run_seed(tree, measurements)
			if not reason.is_empty():
				reasons.append("%s seed %d: %s" % [dressing, seed_value, reason])
	LaunchArgs.parse()
	var error: String = write_evidence("prologue-yard-pilots.json", {"runs": measurements})
	if error != "":
		reasons.append(error)
	return ", ".join(reasons)


func _run_seed(tree: SceneTree, measurements: Array[Dictionary]) -> String:
	var game: PrologueGame = ENTRY.instantiate() as PrologueGame
	tree.root.add_child(game)
	game.boot()
	game.world.set_process(false)
	var loop: SimLoop = game.world.loop()
	var pilot: InputSource = PILOT.new(game.stage, game.encounter)
	loop.set_input(pilot)
	var watch: Watch = Watch.new()
	watch.sample(game)
	var lowest: float = game.stage.arena.rivet.hp
	while game.encounter.street.end_tick < 0 and game.world.context().clock.tick() < BUDGET:
		loop.step()
		lowest = minf(lowest, game.stage.arena.rivet.hp)
		watch.sample(game)
	var result: Dictionary = game.result()
	var summary: Dictionary = {
		"dressing": (game.stage.plan as PrologueYard).dressing.id,
		"seed": result["seed"],
		"ended": result["ended"],
		"ticks": result["ticks"],
		"deaths": result["deaths"],
		"min_hp": lowest,
		"stuck": watch.stuck,
		"sha256": (JSON.stringify(result, "  ", true) + "\n").sha256_text()
	}
	measurements.append(summary)
	Log.info("scenario", "prologue pilot " + JSON.stringify(summary))
	var reason: String = _progress(game, result)
	if reason == "":
		reason = _dialogue(game.lines, game.encounter.spans)
	if reason == "":
		reason = _pin(summary)
	game.release()
	game.free()
	PlayerActions.shipped().install()
	return reason


func _pin(row: Dictionary) -> String:
	var seed_value: int = row["seed"]
	if row["dressing"] in ["line_fire", "raised_line", "arched_line"]:
		var arched: bool = row["dressing"] == "arched_line"
		var pinned: Dictionary[int, int] = (
			LINE_FIRE_TICKS
			if row["dressing"] == "line_fire"
			else (ARCHED_LINE_TICKS if arched else RAISED_LINE_TICKS)
		)
		var seed_7: String = ARCHED_SEED_7 if arched else COVER_SEED_7
		if row["dressing"] == "line_fire":
			seed_7 = LINE_FIRE_SEED_7
		if seed_value == 7 and row["sha256"] != seed_7:
			return "seed-7 cover result bytes changed: " + str(row["sha256"])
		if row["ticks"] != pinned[seed_value]:
			return "finished in %d ticks, expected %d" % [row["ticks"], pinned[seed_value]]
	elif row["sha256"] != LEGACY[seed_value]:
		return "legacy result bytes changed: " + str(row["sha256"])
	return ""


func _progress(game: PrologueGame, result: Dictionary) -> String:
	var encounter: PrologueEncounter = game.encounter
	if not result["ended"]:
		return (
			"tick budget %d expired in encounter %d, street %d at %s"
			% [BUDGET, encounter.phase, encounter.street.phase, game.stage.arena.rivet.pos]
		)
	if result["beats_reached"] != [1, 2, 3]:
		return "unexpected beat order %s" % str(result["beats_reached"])
	if not encounter.patrol.cleared() or result["wave_one"]["standing"] != 0:
		return "patrol survived wave one"
	if encounter.battle.formation.boss.alive() or encounter.battle.formation.men_standing():
		return "commander or squad survived wave two"
	if not result.get("pistol_left", false) or game.stage.pilot.wheel.order() != [&"hands"]:
		return "pistol still carried at the gate"
	return _milestones(result)


func _milestones(result: Dictionary) -> String:
	var previous: int = -1
	for key: String in [
		"dale_died_tick",
		"wave_one_cleared_tick",
		"pistol_picked_tick",
		"mulroney_died_tick",
		"call_answered_tick",
		"channel_accepted_tick",
		"end_tick"
	]:
		var tick: int = result.get(key, -1)
		if tick <= previous:
			return "%s missing or out of order (%d after %d)" % [key, tick, previous]
		previous = tick
	if result.get("wave_two_cleared_tick", -1) != result["mulroney_died_tick"]:
		return "wave two did not clear on Mulroney's fall"
	if not result["call_answered"] or not result["channel_accepted"]:
		return "phone or radio never connected"
	return ""


func _dialogue(lines: PrologueLines, spans: Array[Dictionary]) -> String:
	var data: DataTable = DataTable.open(PrologueLines.TABLE, PrologueLines.SCHEMA)
	var expected: Array[String] = []
	for span: Dictionary in spans:
		# The hands checkpoint resumes after Dale's dialogue. The squad checkpoint replays beat two.
		if span["id"] == "dale_patrol":
			continue
		for row: Dictionary in data.array(data.raw, "rows"):
			if row["k"] == "line" and row["beat"] == span["beat"]:
				expected.append(str(row["id"]))
	if lines.shown != expected or lines.events.size() != expected.size():
		return (
			"expected %d spoken rows in checkpoint order, saw %s" % [expected.size(), lines.shown]
		)
	for i: int in expected.size():
		var event: Dictionary = lines.events[i]
		if event["id"] != expected[i] or not event["shown"] or event.get("skipped", false):
			return "pilot missed or skipped spoken row %s" % expected[i]
	return ""
