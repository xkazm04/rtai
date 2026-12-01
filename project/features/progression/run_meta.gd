class_name RunMeta
extends RefCounted
## wk 02 CL-11/CL-13: the between-run loop of the waves modes. `--meta=on` reads the ledger
## from Save.progress() and banks each finished run into it; `--meta-fixture=<abs json>` reads a
## fixed ledger (batches) and never writes; off (the default) touches no file.

const FLAG: String = "--meta"
const FIXTURE_FLAG: String = "--meta-fixture"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag
static var fixture_path: String = ""  # tests: overrides --meta-fixture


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
	store.flush()
	Log.info("progress", "banked %d salvage (%s); total %d" % [paid, mode_name, book.salvage])
	return paid
