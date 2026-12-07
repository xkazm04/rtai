class_name RingsideConfig
extends RefCounted
## data/tables/ringside.json (gtai.ringside/1): where the local Ringside bridge listens, the game
## id it knows gtai by, and the game-side rules of the closed verb list (caps, costs, lists, the
## fact texts). The whole feature exists only under --ringside (experiment, default off).

const FLAG: String = "--ringside"
const TABLE: String = "res://data/tables/ringside.json"
const SCHEMA: String = "gtai.ringside/1"
const PROTOCOL: int = 1
const TOKEN_ENV: String = "RINGSIDE_TOKEN"

var port: int = 7461
var game_id: String = "gtai"
var resident: String = "don-fax"
var tip_cap: int = 0
var delay_days_cap: int = 0
var cool_off_cost: int = 0
var snitch_targets: PackedStringArray = []
var contracts: PackedStringArray = []
var memory_cap: int = 20
var promises_cap: int = 20
var processed_cap: int = 200
var backoff_min_ms: int = 1000
var backoff_max_ms: int = 30000
## verb -> the accepted fact's template ({amount}, {who}, ...); `rejected` is one template.
var accepted_facts: Dictionary[String, String] = {}
var rejected_fact: String = ""
## A settled spend applied again after a Retry that the Wallet could not cover ({verb}, {amount},
## {paid}: RingsideResettle).
var short_fact: String = ""


## The flag's after is live: the feature is constructed (flag off: never).
static func wanted() -> bool:
	return LaunchArgs.on(FLAG)


static func shipped() -> RingsideConfig:
	return from_table(DataTable.open(TABLE, SCHEMA))


static func from_table(t: DataTable) -> RingsideConfig:
	var c: RingsideConfig = RingsideConfig.new()
	c.port = t.integer(t.raw, "port")
	c.game_id = t.text(t.raw, "game_id")
	c.resident = t.text(t.raw, "resident")
	var caps: Dictionary = t.object(t.raw, "caps")
	c.tip_cap = t.integer(caps, "tip_amount")
	c.delay_days_cap = t.integer(caps, "delay_contract_days")
	c.cool_off_cost = t.integer(t.raw, "cool_off_cost")
	c.snitch_targets = _strings(t.array(t.raw, "snitch_targets"))
	c.contracts = _strings(t.array(t.raw, "contracts"))
	c.memory_cap = t.integer(t.raw, "memory_cap")
	c.promises_cap = t.integer(t.raw, "promises_cap")
	c.processed_cap = t.integer(t.raw, "processed_cap")
	var backoff: Array = t.array(t.raw, "backoff_ms")
	if backoff.size() == 2:
		c.backoff_min_ms = t.integer({"v": backoff[0]}, "v")
		c.backoff_max_ms = t.integer({"v": backoff[1]}, "v")
	var facts: Dictionary = t.object(t.raw, "facts")
	var accepted: Dictionary = t.object(facts, "accepted")
	for verb: String in accepted:
		c.accepted_facts[verb] = t.text(accepted, verb)
	c.rejected_fact = t.text(facts, "rejected")
	c.short_fact = t.text(facts, "short")
	if not t.ok():
		Log.error("ringside", str(t.errors()))
	return c


## The bridge's token from the environment ("" = none: hello carries no token key).
static func token() -> String:
	return OS.get_environment(TOKEN_ENV)


func url() -> String:
	return "ws://127.0.0.1:%d" % port


static func _strings(values: Array) -> PackedStringArray:
	var out: PackedStringArray = []
	for v: Variant in values:
		@warning_ignore("return_value_discarded")
		out.append(str(v))
	return out
