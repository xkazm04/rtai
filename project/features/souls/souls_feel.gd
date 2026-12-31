class_name SoulsFeel
extends RefCounted
## n45 souls-feel: the lane's switch. On with --souls-feel-n45=on or under --n45=on.

const FLAG: String = "--souls-feel-n45"

## Tests: 1 forces on, 0 forces off, -1 reads the launch flags.
static var forced: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)
