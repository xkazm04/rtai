class_name ProgressStore
extends RefCounted
## wk 02 CL-11: between-run progress in its own rotating GTSV pair (DEVIATION SAV-06):
## `<profile>/progress/{auto_a,auto_b}/state.sav` + `progress/meta.json`, written by its own
## SaveWorker and read by SaveLoader with the same cold paths as the quest slots. The body is
## {schema gtai.progress/1, version, data}. A body newer than this build is refused and kept:
## the store turns read-only for the session and never writes over it.

const DIR: String = "progress"
const POINT: String = "progress"

var slots: SaveSlots
var worker: SaveWorker
var read_only: bool = false
var notice: String = ""


func _init(profile_root: String) -> void:
	slots = SaveSlots.new(profile_root.path_join(DIR))
	worker = SaveWorker.new(slots)


## The newest readable progress `data` ({} when fresh, both slots bad, or newer).
func read() -> Dictionary:
	worker.flush()
	var out: SaveLoader.Outcome = SaveLoader.load_latest(slots, accept)
	notice = out.notice
	for line: String in out.lines:
		Log.warn("progress", line)
	var value: Dictionary = out.value if out.value is Dictionary else {}
	if value.get("newer", false):
		read_only = true
		notice = "Progress was saved by a newer build; this run will not change it."
		return {}
	return value.get("data", {})


## Queues a write of `data` (a snapshot); false when the store is read-only.
func save(data: Dictionary) -> bool:
	if read_only:
		return false
	var body: Dictionary = {
		"schema": ProgressMigrations.SCHEMA,
		"version": ProgressMigrations.CURRENT,
		"data": data.duplicate(true),
	}
	worker.submit({"point": POINT, "body": body, "meta": {"quest": "progress"}})
	return true


func flush() -> void:
	worker.flush()


func poll() -> void:
	worker.poll()


## SaveLoader's check: a progress body of a known version, migrated; {"newer": true} for a
## newer one (loaded as a refusal, so the slot is neither quarantined nor overwritten).
static func accept(body: Dictionary) -> Variant:
	if body.get("schema") != ProgressMigrations.SCHEMA or not body.get("data") is Dictionary:
		return null
	var version: int = GtsvContainer.as_int(body.get("version"))
	if version > ProgressMigrations.CURRENT:
		return {"newer": true}
	if version < 1:
		return null
	return ProgressMigrations.migrate(body)
