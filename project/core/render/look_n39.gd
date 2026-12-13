class_name LookN39
extends RefCounted
## Night n39 gfx: the one switch of the lane's look work (`--look-n39=on`, also on under the
## umbrella `--n39=on` unless `--look-n39=off` says otherwise). Render only: nothing behind it
## reads or changes sim state. Off (the default) is the game as it was.

const FLAG: String = "--look-n39"
const UMBRELLA: String = "--n39"

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
## The launch flags' answer, read once (flags do not change in a run; shadows ask every frame).
static var _read: int = -1


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if _read < 0:
		var own: bool = LaunchArgs.on(FLAG)
		_read = int(
			decide(own, LaunchArgs.on(UMBRELLA), LaunchArgs.has(FLAG), LaunchArgs.value(FLAG))
		)
	return _read == 1


## The rule on plain values: the lane flag on, or the umbrella on and no explicit `=off`.
static func decide(own: bool, umbrella: bool, named: bool, value: String) -> bool:
	if own:
		return true
	return umbrella and not (named and value == "off")
