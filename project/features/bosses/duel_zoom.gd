class_name DuelZoom
extends RefCounted
## n38 core: `--duel-zoom=on` (with the boss camera): the view closes in on a duel so a boss's body
## can tell his blows with the floor zones off. Within BossCam.NEAR_M of the boss the zoom eases to
## DUEL_PPM (never out from a closer zoom the player chose), past BossCam.FAR_M it is back at the
## player's own zoom, a smoothstep between (the same band as the camera's lean). The zoom moves at
## most RATE_PPM a frame, so a respawn or a dash never jumps it. A zoom the player sets by hand
## becomes the new base; with it on, BossCam lets the view run OFF_FLOOR_M past the floor. View
## only (SIM-03): the caller applies it through the scene's own zoom setter, so the mouse aim reads
## the same px/m the screen shows.

const FLAG: String = "--duel-zoom"
const DUEL_PPM: float = 48.0
const RATE_PPM: float = 0.5
## Zoomed in, the camera may show this much ground past the fight's floor, so a duel at the floor's
## edge sits in the middle of the screen, not pinned to its top with the rest empty floor.
const OFF_FLOOR_M: float = 4.0

var base: float = -1.0
var _set: float = -1.0


static func wanted() -> bool:
	return LaunchArgs.value(FLAG) == "on"


## The zoom (px per m) to show now, from the zoom on screen `now_ppm` and the pair's distance.
func step(now_ppm: float, dist_m: float) -> float:
	if base < 0.0 or not is_equal_approx(now_ppm, _set):
		base = now_ppm  # the first frame, or the player zoomed by hand
	var k: float = 1.0 - smoothstep(BossCam.NEAR_M, BossCam.FAR_M, dist_m)
	var want: float = lerpf(base, maxf(base, DUEL_PPM), k)
	_set = move_toward(now_ppm, want, RATE_PPM)
	return _set
