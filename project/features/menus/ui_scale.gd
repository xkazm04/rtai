class_name UiScale
extends RefCounted
## The menu scale (UX-01). Quest 1 stretches its canvas (canvas_items, 1280x800 base) so a page
## reads the same at any window size; the test modes under --pick-view turn the stretch off
## (CONTENT_SCALE_MODE_DISABLED), so their menus scale by the window height over BASE_H instead
## and a page fills the same share of the screen in every mode.

const BASE_H: float = 800.0
const MIN_K: float = 0.5


## The factor for a menu layer in `win` (1 when the window already stretches its canvas).
static func factor(win: Window) -> float:
	if win == null or win.content_scale_mode != Window.CONTENT_SCALE_MODE_DISABLED:
		return 1.0
	return maxf(float(win.size.y) / BASE_H, MIN_K)
