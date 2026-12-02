class_name ProgressMigrations
extends RefCounted
## wk 02 CL-11: chained pure migrations of the progress body (`gtai.progress/1`, its own
## `version`, separate from the quest checkpoints' SaveMigrations). STEPS[i] turns a version i+1
## body into i+2. A fixture for every released version lives in tests/saves/progress_vN.sav.

const SCHEMA: String = "gtai.progress/1"
const CURRENT: int = 1
## Callables (Dictionary) -> Dictionary, oldest first. Empty while version 1 is the only one.
const STEPS: Array[Callable] = []


## The body brought up to `target` through `steps`; unchanged when already there.
static func migrate(
	body: Dictionary, target: int = CURRENT, steps: Array[Callable] = STEPS
) -> Dictionary:
	var out: Dictionary = body.duplicate(true)
	var version: int = GtsvContainer.as_int(out.get("version"))
	while version < target and version >= 1 and version - 1 < steps.size():
		out = steps[version - 1].call(out)
		version += 1
		out["version"] = version
	return out
