extends Node
## n45 survival-look: what survival asks of a player, counted over many runs in one process.
##   node tools/dev/run.mjs project/dev/survival/look_probe.tscn --out=<file.json> [--seeds=4]
##        [--first=1] [--waves=4] [--bot=average] [--loadout=<ids>] [--size=1280x720]
##        [--survival-look-n45=on]
## A row a run: how much of the picture is ground (`dark`: ticks with more than 40 % outside), hits
## from somebody in the picture and from outside it, men who were suddenly in it, the longest
## spell without a foe, and the hands of cards that were three bare percentages.

const KNOWN_FLAGS: PackedStringArray = [
	"--out", "--seeds", "--first", "--waves", "--bot", "--loadout", "--size"
]
const BOT: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const PPM: float = 32.0
const MAX_TICKS: int = 4 * 60 * SimClock.TICK_RATE
const WALL_M: float = 1.0
const CONE: float = 0.96

var _k: float = sin(deg_to_rad(70.0))
var _camera: SurvivalCamera = SurvivalCamera.shipped()
var _size_px: Vector2
var _row: Dictionary = {}
var _seen: Dictionary[int, bool] = {}
var _calm: int = 0
var _longest: int = 0


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var size: PackedStringArray = args.text("--size", "1280x720").split("x")
	_size_px = Vector2(size[0].to_float(), size[1].to_float())
	var rows: Array[Dictionary] = []
	var first: int = args.text("--first", "1").to_int()
	for seed_value: int in range(first, first + args.text("--seeds", "4").to_int()):
		rows.append(_play(args, seed_value))
	var file: FileAccess = FileAccess.open(args.text("--out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(rows, " ", true) + "\n")
	get_tree().quit(0 if ok else 1)


func _play(args: ArenaArgs, seed_value: int) -> Dictionary:
	RunMemory.restore({})  # what a boss learned in the seed before
	var c: WaveCase = WaveCase.new()
	c.mode = &"survival"
	c.seed = seed_value
	c.waves = args.text("--waves", "4").to_int()
	c.loadout = args.text("--loadout")
	c.profile = StringName(args.text("--bot", "average"))
	var pilot: GauntletPilot = (load(BOT) as GDScript).new()
	pilot.configure(c.profile, &"random", seed_value)
	var play: WavePlay = c.open(Events, Data, pilot)
	_row = {"seed": seed_value, "ground": 0.0, "dark": 0, "hits_seen": 0, "hits_unseen": 0}
	_row.merge({"popped": 0, "came": 0, "bare_hands": 0})
	_seen.clear()
	_calm = 0
	_longest = 0
	var arena: CombatArena = play.session.stage.arena
	@warning_ignore("return_value_discarded")
	arena.struck.connect(_struck.bind(play))
	while not play.over() and play.session.tick() < MAX_TICKS:
		play.step()
		_watch(play)
	_close(play)
	return _row


func _close(play: WavePlay) -> void:
	var ticks: int = play.session.tick()
	var ground: float = _row["ground"]
	_row["ground"] = snappedf(ground / ticks, 0.001)
	_row["seconds"] = snappedf(ticks * SimClock.TICK_DT, 0.1)
	_row["calm_s"] = snappedf(_longest * SimClock.TICK_DT, 0.1)
	_row["hash"] = play.loop().state_hash().left(12)
	var result: Dictionary = play.run.to_result()
	_row["wave"] = result["wave_reached"]
	_row["death"] = result.get("death", {})
	_row["hands"] = play.run.picks.size()
	var hp: Array[float] = []
	for wave: Dictionary in play.run.waves:
		var book: Dictionary = wave.get("hp", {})
		var end: float = book.get("end", 0.0)
		hp.append(snappedf(end, 0.1))
	_row["hp_end"] = hp
	for pick: Dictionary in play.run.picks:
		var bare: bool = true
		for id: StringName in pick["offered"]:
			bare = bare and String(id).begins_with("stat_")
		_row["bare_hands"] += int(bare)
	play.close()


func _picture(play: WavePlay) -> Rect2:
	var at: Vector2 = play.session.stage.arena.rivet.pos
	if _camera != null:
		at = _camera.centre(at, _yard(play), _size_px, PPM, _k)
	var size: Vector2 = Vector2(_size_px.x, _size_px.y / _k) / PPM
	return Rect2(at - size * 0.5, size)


func _yard(play: WavePlay) -> Rect2:
	return (play.session as SurvivalYard).interior


func _watch(play: WavePlay) -> void:
	var picture: Rect2 = _picture(play)
	var share: float = (
		picture.intersection(_yard(play).grow(WALL_M)).get_area() / picture.get_area()
	)
	_row["ground"] += share
	_row["dark"] += int(share < 0.6)
	var foes: bool = false
	for foe: Fighter in play.session.stage.arena.hostiles:
		var inside: bool = picture.has_point(foe.pos)
		foes = foes or (foe.alive() and inside)
		if not _seen.has(foe.id):
			_seen[foe.id] = true
			_row["came"] += 1
			_row["popped"] += int(inside)
	_calm = 0 if foes else _calm + 1
	_longest = maxi(_longest, _calm)


## The blow's source is the living foe nearest to the line it came along, or one beside him.
func _struck(
	victim: Fighter, dir: Vector2, _lethal: bool, _weapon: StringName, play: WavePlay
) -> void:
	var arena: CombatArena = play.session.stage.arena
	if victim != arena.rivet or dir.is_zero_approx():
		return
	var picture: Rect2 = _picture(play)
	var found: bool = false
	for foe: Fighter in arena.hostiles:
		var to: Vector2 = foe.pos - victim.pos
		if to.length() < 2.5 or to.normalized().dot(-dir.normalized()) > CONE:
			if picture.has_point(foe.pos):
				_row["hits_seen"] += 1
				return
			found = true
	if found:
		_row["hits_unseen"] += 1
