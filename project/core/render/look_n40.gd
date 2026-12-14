class_name LookN40
extends RefCounted
## Night n40 gfx: the one switch of the lane's look work (`--look-n40`, default off): on by name
## or under the umbrella `--n40=on`; an explicit `--look-n40=off` wins over the umbrella. Render
## only: nothing behind it reads or changes sim state.

const FLAG: String = "--look-n40"
const UMBRELLA: String = "--n40"

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
## The launch flags' answer, read once (flags do not change in a run).
static var _read: int = -1


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if _read < 0:
		var own: bool = LaunchArgs.on(FLAG)
		var umbrella: bool = LaunchArgs.on(UMBRELLA)
		_read = int(LookN39.decide(own, umbrella, LaunchArgs.has(FLAG), LaunchArgs.value(FLAG)))
	return _read == 1
