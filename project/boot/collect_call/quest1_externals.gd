class_name Quest1Externals
extends RefCounted
## What a quest-1 run takes from outside itself, recorded so `--replay` and Continue re-simulate it
## without asking again (SIM-05): the starting cash (the campaign bank's, money-between-runs) and
## --ringside's intents (RingsideApplier's plan). Both ride in the tape header (SimLoop record
## options: `start_cash`, `externals`) and in the checkpoint, each only when it is not empty, so
## a run that starts at 0 with the flag off writes the same tape and save as before (absent = 0).

const START_CASH_KEY: String = "start_cash"

## The cash the run's Wallet started with (before its first tick).
var start_cash: int = 0
## --ringside's applier (null with the flag off); the session holds it as `ringside` too.
var ringside: RingsideApplier = null
var _stage: CollectCallStage  # not the session: it holds this object (no reference cycle)
var _loop: SimLoop


## Binds `s`'s loop (a replay seeds the tape's starting cash) and, under --ringside, mounts the
## applier after the stage, the quest and the city (`s.ringside`; flag off: nothing built).
static func mount(s: Quest1Session) -> Quest1Externals:
	var x: Quest1Externals = Quest1Externals.new()
	x._stage = s.stage
	x._loop = s.world.loop()
	@warning_ignore("return_value_discarded")
	x._loop.replay_started.connect(x._on_replay)
	if RingsideConfig.wanted():
		var rs: RingsideState = RingsideState.of(
			s.stage.wallet, s.stage.heat, s.stage.router, s.system, s.stage.layout.places
		)
		x.ringside = RingsideApplier.mount(s.world.add_system, x._loop, rs)
	return x


## The run starts with `cash` (between ticks, before the first): the Wallet is seeded without an
## event (nothing was earned or spent) and the amount goes into the tape header.
func seed_cash(cash: int) -> void:
	start_cash = maxi(cash, 0)
	_stage.wallet.start_with(start_cash)
	var current: Dictionary = _loop.get_meta(&"record_options", {})
	var options: Dictionary = current.duplicate()
	if start_cash > 0:
		options[START_CASH_KEY] = start_cash
	else:
		@warning_ignore("return_value_discarded")
		options.erase(START_CASH_KEY)
	_loop.set_record_options(options)


## A resume: the checkpoint's starting cash and plan, before its tape is re-simulated.
func load_checkpoint(cp: Checkpoint) -> void:
	seed_cash(cp.start_cash)
	if ringside != null:
		ringside.load_plan(cp.externals)


func save_checkpoint(cp: Checkpoint) -> void:
	cp.start_cash = start_cash
	if ringside != null:
		cp.externals = ringside.plan_dicts()


func _on_replay(log: ReplayLog) -> void:
	var header: Dictionary = log.get_meta(&"record_options", {})
	seed_cash(start_cash_of(header))


## A header's starting cash (absent, not a number or negative: 0).
static func start_cash_of(options: Dictionary) -> int:
	var raw: Variant = options.get(START_CASH_KEY, 0)
	var value: float = raw if raw is int or raw is float else 0.0  # JSON gives floats (DAT-05)
	return maxi(roundi(value), 0)
