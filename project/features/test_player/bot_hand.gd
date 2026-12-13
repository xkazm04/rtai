class_name BotHand
extends RefCounted
## A person's hands for a bot: when it notices a thing, whether it notices at all, whether the
## press comes out, how far the aim is off, and what low health does to all of it. One profile
## set for the street, duel and driving bots (data/tables/bot_hands.json: novice, average,
## expert, and perfect for the machine a lane's bot is today). A bot keeps its own brain and
## asks the hand three questions: reacts() before it answers a tell, presses() before a timed
## input, aim() / stick() before it points. Every roll comes from the caller's RNG stream
## (`ctx.rng.stream(&"bot_hand")`), so a run replays.

const TABLE: String = "res://data/tables/bot_hands.json"
const SCHEMA: String = "gtai.bot_hands/1"

var id: StringName
var reaction_ticks: int
var reaction_spread_ticks: int
var read_chance: float
var miss_chance: float
var aim_error_deg: float
var panic_below_hp: float
var panic_reaction_factor: float
var panic_miss_add: float
## Set by feel(): the hand is under pressure (slower, and it fumbles more).
var panicked: bool = false
var _rng: RandomNumberGenerator
## Per stimulus: x = 1 when it was noticed, y = the tick the hand can answer it from.
var _seen: Dictionary[Variant, Vector2i] = {}


## The hand `profile_id` of the table, or null when the table has no such row or does not parse.
static func named(
	profile_id: StringName, rng: RandomNumberGenerator, path: String = TABLE
) -> BotHand:
	var table: DataTable = DataTable.open(path, SCHEMA)
	var rows: Dictionary = table.object(table.raw, "hands") if table.ok() else {}
	if not rows.has(String(profile_id)) or not rows[String(profile_id)] is Dictionary:
		return null
	var row: Dictionary = rows[String(profile_id)]
	var hand: BotHand = BotHand.new()
	hand.id = profile_id
	hand._rng = rng
	hand.reaction_ticks = table.integer(row, "reaction_ticks")
	hand.reaction_spread_ticks = table.integer(row, "reaction_spread_ticks")
	hand.read_chance = table.num(row, "read_chance")
	hand.miss_chance = table.num(row, "miss_chance")
	hand.aim_error_deg = table.num(row, "aim_error_deg")
	hand.panic_below_hp = table.num(row, "panic_below_hp")
	hand.panic_reaction_factor = table.num(row, "panic_reaction_factor")
	hand.panic_miss_add = table.num(row, "panic_miss_add")
	return hand if table.ok() else null


## Call once a tick with the player's health as a share of full (0..1).
func feel(hp_fraction: float) -> void:
	panicked = hp_fraction < panic_below_hp


## A stimulus begins (a wind-up, a muzzle turning, a brake light): rolled once per `key`, on the
## tick it is first seen. Calling it again for the same key changes nothing.
func sees(key: Variant, tick: int) -> void:
	if _seen.has(key):
		return
	var read: bool = read_chance >= 1.0 or _rng.randf() < read_chance
	var late: int = reaction_ticks
	if reaction_spread_ticks > 0:
		late += _rng.randi_range(0, reaction_spread_ticks)
	if panicked:
		late = roundi(float(late) * panic_reaction_factor)
	_seen[key] = Vector2i(1 if read else 0, tick + late)


## May the bot answer `key` on this tick: it was noticed, and the hand has had its time.
func reacts(key: Variant, tick: int) -> bool:
	if not _seen.has(key):
		return false
	var plan: Vector2i = _seen[key]
	return plan.x == 1 and tick >= plan.y


## The stimulus is over (the blow landed or was answered): the next one with this key is new.
func forget(key: Variant) -> void:
	@warning_ignore("return_value_discarded")
	_seen.erase(key)


## A timed input the brain has decided on (a parry, a roll, a brake): false = it did not come
## out (too early, the wrong button). Ask once per decided input.
func presses() -> bool:
	var miss: float = miss_chance + (panic_miss_add if panicked else 0.0)
	return miss <= 0.0 or _rng.randf() >= miss


## The direction the hand points when the brain means `dir`: off by up to aim_error_deg.
func aim(dir: Vector2) -> Vector2:
	if aim_error_deg <= 0.0:
		return dir
	return dir.rotated(deg_to_rad(_rng.randf_range(-aim_error_deg, aim_error_deg)))


## A stick or wheel axis (-1..1) the brain means as `value`: the same error, as a share of the
## axis (aim_error_deg / 90), kept inside the axis.
func stick(value: float) -> float:
	if aim_error_deg <= 0.0:
		return clampf(value, -1.0, 1.0)
	var off: float = aim_error_deg / 90.0
	return clampf(value + _rng.randf_range(-off, off), -1.0, 1.0)
