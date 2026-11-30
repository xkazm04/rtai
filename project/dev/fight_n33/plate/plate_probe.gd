extends Node
## n34 react 05 (dev only): every frontal plate hit on a riot cop in a real gauntlet run, and
## whether the player saw a block (ReactLink.blocked) for it. A plate hit is a non-lethal round
## or a melee block on a riot_cop whose front the plate covers (FoeArmor.k < 1). The victim is
## drawn by a full rig, by a visible wave card, or by neither (hidden). Per seed, headless:
##   node tools/dev/run.mjs res://dev/fight_n33/plate/plate_probe.tscn -- --out=<abs path, no ext>
##   [--seeds=10] [--ticks=9000] [--bot=average]
## Writes <out>.json. Exit 0 when no plate hit on a visible riot cop lacked feedback.

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seeds", "--ticks", "--bot"]
const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")
const GRACE_TICKS: int = 4
const RUN_TICKS: int = 400000

var _out: String = ""
var _seeds: int = 10
var _ticks: int = 9000
var _bot: StringName = &"average"
var _seed: int = 0
var _rows: Array[Dictionary] = []
var _entry: Entry = null
var _hits: Array[Dictionary] = []
var _blocked: Array[Vector2i] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_out = args.text("--out")
	var bad: bool = not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS)
	if bad or not _out.is_absolute_path():
		printerr("plate_probe needs --out=<absolute path, no ext>")
		get_tree().quit(2)
		return
	_seeds = int(args.number("--seeds", 10))
	_ticks = int(args.number("--ticks", 9000))
	_bot = StringName(args.text("--bot", "average"))
	_next_seed()


func _next_seed() -> void:
	_seed += 1
	if _seed > _seeds:
		_finish()
		return
	_entry = PlateRun.open(self, _seed, _bot)
	if _entry == null:
		get_tree().quit(1)
		return
	_hits.clear()
	_blocked.clear()
	var arena: CombatArena = _entry.session.stage.arena
	@warning_ignore("return_value_discarded")
	arena.struck.connect(_on_struck)
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_on_wounded)
	@warning_ignore("return_value_discarded")
	_entry.cast.react.blocked.connect(
		func(victim: int, _d: Vector2) -> void: _blocked.append(Vector2i(victim, _tick()))
	)


func _tick() -> int:
	return _entry.session.tick()


func _physics_process(_delta: float) -> void:
	if _entry == null:
		return
	if _entry.waves.done or _tick() >= _ticks:
		_close_seed()


func _on_struck(v: Fighter, dir: Vector2, lethal: bool, weapon: StringName) -> void:
	if not lethal:
		_consider(v, dir, weapon)


func _on_wounded(v: Fighter, weapon: StringName) -> void:
	if weapon != MeleeLethal.BLOCK:
		return
	var arena: CombatArena = _entry.session.stage.arena
	_consider(v, (v.pos - arena.rivet.pos).normalized(), weapon)


func _consider(v: Fighter, dir: Vector2, weapon: StringName) -> void:
	if v.archetype != &"riot_cop" or dir.is_zero_approx():
		return
	var arena: CombatArena = _entry.session.stage.arena
	var k: float = FoeArmor.k(v, dir, &"shot", arena.squad_ai, arena.tick)
	if k >= 1.0:
		return
	var cast: ArenaRigs = _entry.cast
	var card: Sprite2D = cast.wave_cards.card_for(v.id) if cast.wave_cards != null else null
	var mode: String = "hidden"
	if cast.rigs.rig_for(v.id) != null:
		mode = "rig"
	elif card != null and card.is_visible_in_tree():
		mode = "card"
	_hits.append({"id": v.id, "tick": _tick(), "weapon": String(weapon), "mode": mode, "k": k})


func _close_seed() -> void:
	var row: Dictionary = PlateRun.tally(_hits, _blocked, GRACE_TICKS)
	row["seed"] = _seed
	row["ticks"] = _tick()
	_rows.append(row)
	Log.info("react-n34", "seed %d: %s" % [_seed, JSON.stringify(row)])
	PlateRun.close(_entry)
	_entry = null
	call_deferred("_next_seed")


func _finish() -> void:
	var total: Dictionary = PlateRun.sum(_rows)
	var ok: bool = PlateRun.write(_out + ".json", {"seeds": _rows, "total": total})
	var card_miss: int = total.get("card_skipped", 0)
	var rig_miss: int = total.get("rig_skipped", 0)
	var missed: int = card_miss + rig_miss
	get_tree().quit(0 if ok and missed == 0 else 1)
