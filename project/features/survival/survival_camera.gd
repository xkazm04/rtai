class_name SurvivalCamera
extends RefCounted
## n45 survival-look: the picture stops at the edge of the yard instead of keeping Rivet in its
## middle, so at a wall the ground he fights on fills it and not the dark outside. The strip left
## above and below is as high as the panels that lie on it: he never stands under one of them.
## View only: the sim never reads it.

const FLAG: String = "--survival-look-n45"
## Dark ground left past the wall: at the sides, above (the health panel) and below (the wheel).
const SIDE_PX: float = 64.0
const TOP_PX: float = 128.0
const BOTTOM_PX: float = 150.0


static func shipped() -> SurvivalCamera:
	return SurvivalCamera.new() if LaunchArgs.on(FLAG) else null


## Where the camera looks (m) while Rivet stands at `rivet`; `size_px` is the window, `ground_k`
## how much a metre up the screen is squashed. A picture longer than the yard rests on its middle.
func centre(rivet: Vector2, yard: Rect2, size_px: Vector2, ppm: float, ground_k: float) -> Vector2:
	var up: float = ppm * ground_k
	var half: Vector2 = Vector2(size_px.x / ppm, size_px.y / up) * 0.5
	var low: Vector2 = yard.position + half - Vector2(SIDE_PX / ppm, TOP_PX / up)
	var high: Vector2 = yard.end - half + Vector2(SIDE_PX / ppm, BOTTOM_PX / up)
	return Vector2(_stop(rivet.x, low.x, high.x), _stop(rivet.y, low.y, high.y))


## Where he stands in the window (px): the mouse aims from here.
static func on_screen(
	rivet: Vector2, eye: Vector2, size_px: Vector2, ppm: float, ground_k: float
) -> Vector2:
	return size_px * 0.5 + (rivet - eye) * Vector2(ppm, ppm * ground_k)


static func _stop(at: float, low: float, high: float) -> float:
	return clampf(at, low, high) if low <= high else (low + high) * 0.5
