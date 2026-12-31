extends Node
## n45 idle-machine (dev, headless): who stands near Rivet and does nothing, in fights nobody
## arranged (StandTally). Bots play whole waves; the game places every foe itself.
##   node tools/dev/run.mjs stand_probe --out=<abs .json> [--mode=gauntlet,survival] [--seeds=3]
##     [--first=1] [--wave=5] [--waves=1] [--bot=average|none] [--rivet-floor=1] [--n45=on]
##   --place=raw|settled: no wave, but the war machine of the war-stomp scene, 2.3 m to Rivet's
##     left at the start: put there as that scene did, or as a wave puts its men (BodySettle).

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--mode", "--seeds", "--first", "--wave", "--waves", "--bot", "--place"
]
const BOT: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const MAX_TICKS: int = 100 * SimClock.TICK_RATE
const PLACE_TICKS: int = 15 * SimClock.TICK_RATE
const BESIDE_M: float = 2.3


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: Array[Dictionary] = []
	var first: int = args.text("--first", "1").to_int()
	for mode: String in args.text("--mode", "gauntlet,survival").split(","):
		for seed_value: int in range(first, first + args.text("--seeds", "3").to_int()):
			var play: WavePlay = _open(args, mode, seed_value)
			var row: Dictionary = {"mode": mode, "seed": seed_value}
			row.merge(_place(play, args) if args.has("--place") else _count(play))
			row["real_s"] = snappedf(Time.get_ticks_msec() / 1000.0, 0.1)
			row["hash"] = play.loop().state_hash().left(12)
			play.close()
			out.append(row)
	var file: FileAccess = FileAccess.open(args.text("--out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


static func _open(args: ArenaArgs, mode: String, seed_value: int) -> WavePlay:
	RunMemory.restore({})  # what a boss learned in the seed before
	var c: WaveCase = WaveCase.new()
	c.mode = StringName(mode)
	c.seed = seed_value
	c.start_wave = args.text("--wave", "5").to_int()
	c.waves = c.start_wave - 1 + args.text("--waves", "1").to_int()
	c.profile = StringName(args.text("--bot", "average"))
	var pilot: GauntletPilot = null
	if c.profile != &"none":  # none: Rivet stands where he starts
		pilot = (load(BOT) as GDScript).new()
		pilot.configure(c.profile, &"random", seed_value)
	return c.open(Events, Data, pilot)


static func _count(play: WavePlay) -> Dictionary:
	var tally: StandTally = StandTally.new()
	while not play.over() and play.session.tick() < MAX_TICKS:
		play.step()
		tally.see(play.session.stage.arena)
	tally.close()
	return {
		"ticks": play.session.tick(),
		"over": play.over(),
		"hp": snappedf(play.session.stage.arena.rivet.hp, 0.1),
		"fell": tally.fell,
		"near": tally.near,
		"near_fell": tally.near_fell,
		"stands": tally.rows,
	}


static func _place(play: WavePlay, args: ArenaArgs) -> Dictionary:
	while play.session.tick() <= 30:
		play.step()
	var arena: CombatArena = play.session.stage.arena
	var at: Vector2 = arena.rivet.pos + Vector2.LEFT * BESIDE_M
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, &"war_machine")
	if args.text("--place") == "settled" and arena.settle != null:
		foe.pos = arena.settle.entry(foe.pos, foe.radius_m, play.session.stage.walls)
	var row: Dictionary = {"rivet": str(arena.rivet.pos), "put": str(foe.pos), "saw": 0, "told": 0}
	row["in_street"] = arena.squad_ai.pit.bounds.has_point(foe.pos)
	row["wall_between"] = play.session.stage.walls.blocks(foe.pos, arena.rivet.pos)
	row["street"] = str(arena.squad_ai.pit.bounds)
	var from: Vector2 = foe.pos
	var far: float = 0.0
	var tally: StandTally = StandTally.new()
	for _tick: int in PLACE_TICKS:
		if play.over() or not foe.alive():
			break
		play.step()
		tally.see(arena)
		var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
		row["saw"] += int(mind != null and mind.agent.sees)
		row["told"] += int(foe.tell_left > 0 or foe.swing_left > 0)
		far = maxf(far, foe.pos.distance_to(from))
	row["went_m"] = snappedf(far, 0.01)
	tally.close()
	row["stands"] = tally.rows
	row["watched"] = play.session.tick() - 31
	return row
