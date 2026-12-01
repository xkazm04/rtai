class_name RunMeta
extends RefCounted
## wk 02 CL-11/CL-13: the between-run loop of the waves modes. `--meta=on` reads the ledger
## from Save.progress() and banks each finished run into it; `--meta-fixture=<abs json>` reads a
## fixed ledger (batches) and never writes; off (the default) touches no file.

const FLAG: String = "--meta"
const FIXTURE_FLAG: String = "--meta-fixture"
const HULL_STEP: float = 0.05

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag
static var fixture_path: String = ""  # tests: overrides --meta-fixture
static var _end_hook: RunEndHook = null


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


static func fixture() -> String:
	return fixture_path if not fixture_path.is_empty() else LaunchArgs.value(FIXTURE_FLAG)


## The ledger this run starts from: the fixture, the stored progress, or null when meta is off.
static func ledger() -> ProgressLedger:
	var path: String = fixture()
	if not path.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not parsed is Dictionary:
			Log.error("progress", "meta fixture %s is not a JSON object" % path)
			return null
		var data: Dictionary = parsed
		return ProgressLedger.shipped().from_dict(data)
	if not on():
		return null
	return ProgressLedger.shipped().from_dict(Save.progress().read())


## Banks a finished run of `mode_name` and stores the ledger; the salvage paid (0 when meta is
## off, a fixture is in use, or the store is read-only).
static func finish(run: GauntletRun, mode_name: StringName) -> int:
	if not on() or not fixture().is_empty():
		return 0
	var store: ProgressStore = Save.progress()
	var book: ProgressLedger = ProgressLedger.shipped().from_dict(store.read())
	var paid: int = book.bank(mode_name, run.to_result())
	if not store.save(book.to_dict()):
		return 0
	RunSummary.last_banked = paid
	store.flush()
	Log.info("progress", "banked %d salvage (%s); total %d" % [paid, mode_name, book.salvage])
	return paid


## wk 02 CL-13: applies `book`'s owned rows at run start: the chosen loadout weapon and starting
## ghost (RunLoadout), hull as one hp_max stat (1 + 0.05 x ranks), and re-roll tokens. Returns
## the rows applied (for the log and tests).
static func start(
	book: ProgressLedger, bonuses: GauntletBonusApply, run: GauntletRun, spend: RestSpend
) -> Array[String]:
	var applied: Array[String] = []
	if book == null:
		return applied
	var ladder: UnlockLadder = UnlockLadder.shipped()
	var grant: Array[StringName] = []
	var weapon: String = str(book.choices.get("loadout", ""))
	if book.owned.has("loadout_slot") and book.known_weapons.has(weapon):
		grant.append(StringName(weapon))
		applied.append("loadout_slot")
	var ghost: String = str(book.choices.get("ghost", ""))
	if book.owned.has("ghost_start") and not ghost.is_empty():
		grant.append(StringName("ghost_" + ghost))
		applied.append("ghost_start")
	if not grant.is_empty():
		@warning_ignore("return_value_discarded")
		RunLoadout.apply(bonuses, run, grant)
	var hull: int = ladder.owned_count(book, "hull")
	if hull > 0:
		@warning_ignore("return_value_discarded")
		bonuses.apply({"kind": "stat", "ref": "hp_max", "k": 1.0 + HULL_STEP * hull})
		applied.append("hull x%d" % hull)
	spend.tokens = ladder.owned_count(book, "reroll_token")
	if spend.tokens > 0:
		applied.append("reroll_token x%d" % spend.tokens)
	return applied


## wk 02: an entry's run opening, in order: the --start-loadout grant (CL-04), the run-end
## lines on the results card (CL-12) and the workshop rows (CL-13).
static func open_run(
	session: GauntletSession, run: GauntletRun, waves: GauntletWaves, loadout: String
) -> void:
	if not loadout.is_empty():
		@warning_ignore("return_value_discarded")
		RunLoadout.apply(session.bonuses, run, RunLoadout.parse(loadout))
	RunSummary.install()
	@warning_ignore("return_value_discarded")
	start(ledger(), session.bonuses, run, waves.spend)
	_end_hook = RunEndHook.attach(session, waves, run)


## wk 02 CL-11/CL-14: an entry's run closing: bank a finished run of `mode_name` (--meta) or
## report a run closed mid-way as run_ended(..., quit).
static func close(run: GauntletRun, mode_name: StringName, done: bool) -> void:
	if done:
		@warning_ignore("return_value_discarded")
		finish(run, mode_name)
	elif _end_hook != null:
		_end_hook.end(&"quit")
	_end_hook = null
