extends Node
## n45 road-ahead: what a choice of the road changes in the picture, over many seeds in one process.
##   node tools/dev/run.mjs road_ahead_probe --seeds=10 --waves=4 --out=<file.json>
##        [--first=1] [--bot=average] [--half=22.2] [--walk-in-n45=on] [--road-ahead-n45=on]
## `choices`: a row a road taken: what of the street went out of and came into the picture on that
## tick, how much of the block ahead was in it, metres and seconds to the wave on the chosen block.
## `runners`: a row a man let go, with his distance from Rivet across the picture.

const KNOWN_FLAGS: PackedStringArray = [
	"--seeds", "--first", "--waves", "--out", "--bot", "--half", "--start-wave"
]
const MAX_TICKS: int = 5 * 60 * SimClock.TICK_RATE
const BOT: String = "res://features/gauntlet/bot/gauntlet_bot.gd"

var _half: float
var _choices: Array[Dictionary] = []
var _runners: Array[Dictionary] = []
var _seed: int
var _ways: Dictionary[Fighter, Array] = {}


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_half = args.text("--half", "22.2").to_float()
	var first: int = args.text("--first", "1").to_int()
	for seed_value: int in range(first, first + args.text("--seeds", "10").to_int()):
		_seed = seed_value
		_play(args)
	var file: FileAccess = FileAccess.open(args.text("--out"), FileAccess.WRITE)
	var out: Dictionary = {"choices": _choices, "runners": _runners}
	var ok: bool = file != null and file.store_string(JSON.stringify(out, " ", true) + "\n")
	get_tree().quit(0 if ok else 1)


func _play(args: ArenaArgs) -> void:
	RunMemory.restore({})  # what a boss learned in the seed before
	var c: WaveCase = WaveCase.new()
	c.seed = _seed
	c.start_wave = args.text("--start-wave", "1").to_int()
	c.waves = args.text("--waves", "4").to_int() + c.start_wave - 1
	c.profile = StringName(args.text("--bot", "average"))
	var pilot: GauntletPilot = (load(BOT) as GDScript).new()
	pilot.configure(c.profile, &"random", _seed)
	var play: WavePlay = c.open(Events, Data, pilot)
	var waves: RouteWaves = play.waves as RouteWaves
	while not play.over() and play.session.tick() < MAX_TICKS:
		var before: Array[GauntletSegment] = play.session.street.window.duplicate()
		var seen: Dictionary[String, bool] = {}
		if _may_choose(waves, play):
			seen = shown(before, play.session.stage.arena.rivet.pos.x)
		var running: Dictionary[Fighter, int] = _running(waves, play)
		var roads: int = play.run.route.size()
		var wave: int = play.run.wave
		play.step()
		_gone(running, play)
		if play.run.route.size() > roads:
			_chosen(before, seen, play)
		if play.run.wave > wave and not _choices.is_empty() and _choices[-1]["seed"] == _seed:
			_arrived(play)
	play.close()


## A choice can only follow the tick on which nobody is left to fight; the list costs too much for
## every tick.
func _may_choose(waves: RouteWaves, play: WavePlay) -> bool:
	if not is_finite(play.session.street.forward_limit):
		return false
	for foe: Fighter in play.session.stage.arena.hostiles:
		if foe.alive() and foe.hp > 60.0 and not waves._orders.runners.has(foe.id):
			return false
	return true


func _chosen(
	before: Array[GauntletSegment], seen: Dictionary[String, bool], play: WavePlay
) -> void:
	var x: float = play.session.stage.arena.rivet.pos.x
	var now: Dictionary[String, bool] = shown(play.session.street.window, x)
	var ahead: GauntletSegment = before[-1]
	(
		_choices
		. append(
			{
				"seed": _seed,
				"tick": play.session.tick(),
				"x": snappedf(x, 0.1),
				"seam": ahead.start_x,
				"seen_m": snappedf(maxf(0.0, x + _half - ahead.start_x), 0.1),
				"was": String(ahead.id),
				"now": String(play.session.street.window[-1].id),
				"gone": _only(seen, now),
				"came": _only(now, seen),
				"walk_m": snappedf(play.session.street.window[-1].start_x - x, 0.1),
				"hp": snappedf(play.session.stage.arena.rivet.hp, 0.1),
			}
		)
	)


func _arrived(play: WavePlay) -> void:
	var row: Dictionary = _choices[-1]
	if row.has("walk_s"):
		return
	var tick: int = row["tick"]
	row["walk_s"] = snappedf((play.session.tick() - tick) * SimClock.TICK_DT, 0.01)
	row["hp_there"] = snappedf(play.session.stage.arena.rivet.hp, 0.1)


func _running(waves: RouteWaves, play: WavePlay) -> Dictionary[Fighter, int]:
	var out: Dictionary[Fighter, int] = {}
	for foe: Fighter in play.session.stage.arena.hostiles:
		if waves._orders.runners.has(foe.id):
			out[foe] = waves._orders.runners[foe.id]
			if play.session.tick() % 30 == 0:
				var way: Array = _ways.get_or_add(foe, [str(waves._orders.exits[foe.id])])
				way.append("%s %s" % [foe.pos.snappedf(0.1), play.session.stage.arena.rivet.pos])
	return out


func _gone(running: Dictionary[Fighter, int], play: WavePlay) -> void:
	var arena: CombatArena = play.session.stage.arena
	for foe: Fighter in running:
		if foe.alive() and not arena.hostiles.has(foe):
			var off: float = absf(foe.pos.x - arena.rivet.pos.x)
			(
				_runners
				. append(
					{
						"seed": _seed,
						"tick": play.session.tick(),
						"kind": String(foe.archetype),
						"way": _ways.get(foe, []),
						"off_m": snappedf(off, 0.01),
						"seen": off < _half + foe.radius_m,
						"ran_s":
						snappedf((play.session.tick() - running[foe]) * SimClock.TICK_DT, 0.01),
					}
				)
			)


## Everything `window` draws of itself within the picture round `x`, one key a thing.
func shown(window: Array[GauntletSegment], x: float) -> Dictionary[String, bool]:
	var out: Dictionary[String, bool] = {}
	for block: GauntletSegment in window:
		var lots: float = block.dressing["lots"]
		var width: float = block.length_m / lots
		for i: int in roundi(lots):
			var from: float = block.start_x + i * width
			_see(out, block, "front %s" % block.dressing["front"], Vector2(from, from + width), x)
		for row: Dictionary in block.dressing["fixtures"]:
			var at: Array = row["at"]
			var fx: float = at[0]
			var foot: float = block.start_x + fx
			_see(out, block, "fixture %s" % row["art"], Vector2(foot - 0.5, foot + 0.5), x)
		if block.crossing.has_area():
			_see(
				out, block, "crossing", Vector2(block.crossing.position.x, block.crossing.end.x), x
			)
		for p: ArenaStation.Prop in block.station.props:
			if block.side_wall(p):
				continue
			var kind: String = "car" if p.size == GauntletCars.FOOT else p.kind
			var half: float = p.size.x * 0.5
			_see(out, block, "%s y%.1f" % [kind, p.at.y], Vector2(p.at.x - half, p.at.x + half), x)
	return out


## `span` (from, to) of a thing of `block`, when some of it is within the picture round `x`.
func _see(
	out: Dictionary[String, bool], block: GauntletSegment, what: String, span: Vector2, x: float
) -> void:
	if span.x < minf(block.cut_x, x + _half) and span.y > x - _half:
		out["%s x%.1f (%s)" % [what, span.x, block.id]] = true


static func _only(a: Dictionary[String, bool], b: Dictionary[String, bool]) -> Array[String]:
	var out: Array[String] = []
	for key: String in a:
		if not b.has(key):
			out.append(key)
	return out
