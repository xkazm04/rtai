extends Node
## n45 walk-in: how a wave arrives and how hard it is, over many seeds in one process.
##   node tools/dev/run.mjs walk_in_probe --mode=gauntlet,late,survival --seeds=10 --out=<file.json>
##        [--waves=3] [--first=1] [--bot=average] [--picture=22.2x13.3] [--walk-in-n45=on]
## `late` is the gauntlet's waves 6 to 8; `survival` plays two waves.
## A row a wave: arrivals, how many of them stood in the picture (`popped`), seconds to the first
## hostile round and the first hurt, the wave's length, Rivet's health at its end, and how bunched
## the wave came (`crowd`, WalkInCrowd). `node tools/squad/crowd.mjs <off.json> <on.json>`
## puts the rows of two runs side by side.

const KNOWN_FLAGS: PackedStringArray = [
	"--mode", "--seeds", "--first", "--waves", "--out", "--bot", "--picture", "--start-wave"
]
const MAX_TICKS: int = 5 * 60 * SimClock.TICK_RATE
const BOT: String = "res://features/gauntlet/bot/gauntlet_bot.gd"


class Row:
	var mode: String
	var seed: int
	var wave: int
	var tick: int
	var came: int = 0
	var popped: int = 0
	var near_m: float = 999.0
	var nearest: String = ""
	var shot_s: float = -1.0
	var hurt_s: float = -1.0
	var seconds: float = -1.0
	var cleared: bool = false
	var hp: float
	var hp_end: float = -1.0
	var kinds: Dictionary[String, int] = {}
	var crowd: WalkInCrowd = WalkInCrowd.new()

	func to_dict() -> Dictionary:
		return {
			"mode": mode,
			"seed": seed,
			"wave": wave,
			"tick": tick,
			"came": came,
			"popped": popped,
			"near_m": near_m,
			"nearest": nearest,
			"shot_s": shot_s,
			"hurt_s": hurt_s,
			"seconds": seconds,
			"cleared": cleared,
			"hp": snappedf(hp, 0.1),
			"hp_end": snappedf(hp_end, 0.1),
			"kinds": kinds,
			"crowd": crowd.to_dict(),
		}


var _half: Vector2
var _mode: String
var _rows: Array[Row] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var size: PackedStringArray = args.text("--picture", "22.2x13.3").split("x")
	_half = Vector2(size[0].to_float(), size[1].to_float())
	var first: int = args.text("--first", "1").to_int()
	for mode: String in args.text("--mode", "gauntlet").split(","):
		for seed_value: int in range(first, first + args.text("--seeds", "10").to_int()):
			_play(args, mode, seed_value)
	var out: Array[Dictionary] = []
	for row: Row in _rows:
		out.append(row.to_dict())
	var file: FileAccess = FileAccess.open(args.text("--out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(out, " ", true) + "\n")
	get_tree().quit(0 if ok else 1)


func _play(args: ArenaArgs, mode: String, seed_value: int) -> void:
	_mode = mode
	RunMemory.restore({})  # what a boss learned in the seed before
	var c: WaveCase = WaveCase.new()
	c.mode = &"survival" if mode == "survival" else &"gauntlet"
	c.seed = seed_value
	c.waves = args.text("--waves", "2" if mode == "survival" else "3").to_int()
	c.start_wave = args.text("--start-wave", "6" if mode == "late" else "1").to_int()
	c.waves += c.start_wave - 1
	c.profile = StringName(args.text("--bot", "average"))
	var pilot: GauntletPilot = (load(BOT) as GDScript).new()
	pilot.configure(c.profile, &"random", seed_value)
	var play: WavePlay = c.open(Events, Data, pilot)
	if play.waves.walk_in != null:
		@warning_ignore("return_value_discarded")
		play.waves.walk_in.set_picture(SquadWalkIn.packed(_half))
	var open: Dictionary[int, Row] = {}
	@warning_ignore("return_value_discarded")
	(play.session.stage.arena as GauntletCombat).rivet_contact.connect(_blow.bind(play, open))
	var seen: Dictionary[int, bool] = {}
	while not play.over() and play.session.tick() < MAX_TICKS:
		play.step()
		_watch(play, open, seen)
	play.close()


func _watch(play: WavePlay, open: Dictionary[int, Row], seen: Dictionary[int, bool]) -> void:
	var arena: CombatArena = play.session.stage.arena
	for wave: GauntletLiveWave in play.waves._live:
		if wave.start_tick < 0:
			continue
		var n: int = wave.row["n"]
		if not open.has(n):
			open[n] = _open_row(play, n)
		for foe: Fighter in wave.members:
			if not seen.has(foe.id):
				seen[foe.id] = true
				_came(open[n], foe, arena.rivet.pos)
		if open[n].seconds < 0.0:
			var age: int = play.session.tick() - open[n].tick
			var roster: EnemyRoster = arena.squad_ai.pit.roster
			open[n].crowd.sample(wave, arena.rivet.pos, _half, age, roster)
	for n: int in open:
		if open[n].seconds < 0.0:
			_note(open[n], play, arena)


func _blow(
	victim: Fighter, counter: StringName, play: WavePlay, open: Dictionary[int, Row]
) -> void:
	if counter == &"hits_melee":
		for n: int in open:
			open[n].crowd.struck(victim, play.session.tick())


func _open_row(play: WavePlay, n: int) -> Row:
	var row: Row = Row.new()
	row.mode = _mode
	row.seed = play.run.seed
	row.wave = n
	row.tick = play.session.tick()
	row.hp = play.session.stage.arena.rivet.hp
	_rows.append(row)
	return row


func _came(row: Row, foe: Fighter, rivet: Vector2) -> void:
	var off: Vector2 = (foe.pos - rivet).abs()
	var kind: String = String(foe.archetype)
	row.came += 1
	row.popped += int(off.x < _half.x and off.y < _half.y)
	if off.length() < row.near_m:
		row.near_m = snappedf(off.length(), 0.1)
		row.nearest = "%s %s, rivet %s" % [kind, foe.pos.snappedf(0.1), rivet.snappedf(0.1)]
	row.kinds[kind] = row.kinds.get(kind, 0) + 1


func _note(row: Row, play: WavePlay, arena: CombatArena) -> void:
	var age: float = snappedf((play.session.tick() - row.tick) * SimClock.TICK_DT, 0.01)
	if row.shot_s < 0.0:
		for shot: Shot in arena.shots:
			if not shot.from_rivet:
				row.shot_s = age
				break
	if row.hurt_s < 0.0 and arena.rivet.hp < row.hp:
		row.hurt_s = age
	for book: Dictionary in play.run.waves:
		var n: int = book["n"]
		if n == row.wave and book.has("seconds"):
			row.cleared = true
	if row.cleared or not arena.rivet.alive():
		row.seconds = age
		row.hp_end = arena.rivet.hp
