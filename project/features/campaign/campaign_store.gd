class_name CampaignStore
extends RefCounted
## The campaign bank (money-between-runs): CampaignState in its own rotating GTSV pair (the
## ProgressStore / RingsideStore pattern: `<profile>/campaign/{auto_a,auto_b}/state.sav` +
## `campaign/meta.json`, its own SaveWorker, SaveLoader's cold paths). Body {schema
## gtai.campaign-state/1, version, data}. Missing or unreadable reads as cash 0 with one Log line.
## follow() mirrors a run's cash into it: on every Events.cash_changed the bank is SET to the
## run's cash (never added to, so a quit and a Continue cannot count twice) and flushed.

const DIR: String = "campaign"
const POINT: String = "campaign"
const VERSION: int = 1

var slots: SaveSlots
var worker: SaveWorker
var state: CampaignState = CampaignState.new()
var _bus: EventBus = null
var _cash_of: Callable = Callable()


func _init(profile_root: String) -> void:
	slots = SaveSlots.new(profile_root.path_join(DIR))
	worker = SaveWorker.new(slots)


## Loads the newest readable body (cash 0 when none or both are bad).
func read() -> void:
	worker.flush()
	var out: SaveLoader.Outcome = SaveLoader.load_latest(slots, accept)
	var value: Dictionary = out.value if out.value is Dictionary else {}
	var raw: Variant = value.get("data", {})
	var data: Dictionary = raw if raw is Dictionary else {}
	var read_state: CampaignState = CampaignState.from_dict(data)
	state = read_state if read_state != null else CampaignState.new()
	if read_state == null:
		var why: String = "; ".join(out.lines) if not out.lines.is_empty() else "none saved"
		Log.info("campaign", "no bank to read (%s): cash starts at 0" % why)


## Sets the banked cash and writes it at once (a no-op when it is already that).
func set_cash(cash: int) -> void:
	if cash == state.cash:
		return
	state.cash = maxi(cash, 0)
	var body: Dictionary = {
		"schema": CampaignState.SCHEMA, "version": VERSION, "data": state.to_dict()
	}
	worker.submit({"point": POINT, "body": body, "meta": {"quest": "campaign"}})
	worker.flush()


func flush() -> void:
	worker.flush()


## Mirrors a run's cash: `cash_of` (-> int, the run's Wallet) is read on each cash_changed on
## `bus`. A store follows one run at a time; the last follow wins.
func follow(bus: EventBus, cash_of: Callable) -> void:
	unfollow()
	_bus = bus
	_cash_of = cash_of
	@warning_ignore("return_value_discarded")
	_bus.cash_changed.connect(_on_cash_changed)


func unfollow() -> void:
	if _bus != null and _bus.cash_changed.is_connected(_on_cash_changed):
		_bus.cash_changed.disconnect(_on_cash_changed)
	_bus = null
	_cash_of = Callable()


## The run's own cash, not the signal's: another world on the same bus (a Continue re-simulating
## before the old run is dropped) never writes its numbers into this run's bank.
func _on_cash_changed(_cash: int, _delta: int) -> void:
	if _cash_of.is_valid():
		var cash: int = _cash_of.call()
		set_cash(cash)


## SaveLoader's check: a body of this schema and version holding a valid state, else refused.
static func accept(body: Dictionary) -> Variant:
	var raw: Variant = body.get("data")
	if body.get("schema") != CampaignState.SCHEMA or not raw is Dictionary:
		return null
	if GtsvContainer.as_int(body.get("version")) != VERSION:
		return null
	var data: Dictionary = raw
	return body if CampaignState.from_dict(data) != null else null
