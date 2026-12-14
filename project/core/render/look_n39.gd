class_name LookN39
extends RefCounted
## Night n39 gfx: the one switch of the lane's look work. Default ON since the round-4 verdict
## (2026-12-13, the row is an arm): `--look-n39=off` is the before, and wins over `--n39=on`.
## Render only: nothing behind it reads or changes sim state. asked(): the round-4 additions,
## which need the look asked for by name (`--look-n39=on`) or by the umbrella `--n39=on`.
## d40 gfx (verdict 2026-12-14, shared call 1): a place can draw without the look by default
## (place_off: the boss arena, where it doubled the King duel's p99); there only the flag named on
## (`--look-n39=on`) brings it back, not its default and not an umbrella.

const FLAG: String = "--look-n39"
const UMBRELLA: String = "--n39"

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
## The launch flags' answer, read once (flags do not change in a run; shadows ask every frame).
static var _read: int = -1
static var _asked: int = -1
## The place drawing now keeps the look off unless it is named on (set_place_off).
static var _place_off: bool = false


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if _read < 0 and _place_off:
		_read = int(named_on(LaunchArgs.has(FLAG), LaunchArgs.value(FLAG)))
	elif _read < 0:
		var own: bool = LaunchArgs.on(FLAG)
		_read = int(
			decide(own, LaunchArgs.on(UMBRELLA), LaunchArgs.has(FLAG), LaunchArgs.value(FLAG))
		)
	return _read == 1


## The look asked for by name or by the umbrella (not only by its default): the gate of work
## added after the default flip, so the default stays what was measured.
static func asked() -> bool:
	if forced >= 0:
		return forced == 1
	if _asked < 0 and _place_off:
		_asked = int(named_on(LaunchArgs.has(FLAG), LaunchArgs.value(FLAG)))
	elif _asked < 0:
		var named: bool = LaunchArgs.has(FLAG)
		var value: String = LaunchArgs.value(FLAG)
		var own: bool = named and value != "off"
		_asked = int(decide(own, LaunchArgs.on(UMBRELLA), named, value))
	return _asked == 1


## The rule on plain values: the lane flag on, or the umbrella on and no explicit `=off`.
static func decide(own: bool, umbrella: bool, named: bool, value: String) -> bool:
	if own:
		return true
	return umbrella and not (named and value == "off")


## A place that draws without the look by default (`off`: the boss arena), or not. Call it before
## the place builds its drawing: shadows and floors take the answer when they are made.
static func set_place_off(off: bool) -> void:
	_place_off = off
	_read = -1
	_asked = -1


## The flag named on: `--look-n39` bare or `=on` (the only way the look reaches a place_off place).
static func named_on(named: bool, value: String) -> bool:
	return named and (value == "" or value == "on")
