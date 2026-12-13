class_name CarCamera
extends RefCounted
## In-car camera maths (w07 VC-09), pure: how many seconds of road the view shows ahead of a car,
## and the speed camera's zoom (the px/m eased from ppm at rest toward ppm_top at top_mps, its
## rate capped so the zoom never pumps). View only; no feature names, no sim state.

## A menu mode's `--car-cam` (menu flags never reach LaunchArgs); "" reads the flag.
static var mode_override: String = ""
## The speed camera's state (`--car-cam=speed`): the px/m it eases along, -1 until the first tick.
var zoom_ppm: float = -1.0
## The car-row block this camera follows ("speed" or "wide").
var block_name: String = block_id()


## Seconds of road ahead of a car at `speed` m/s heading `heading`: the ground from the screen
## centre to the view's edge along the heading (view_px at ppm px/m; the vertical extent stretched
## by 1 / sin(pitch) under a tilt: about 6 % at 70 degrees) plus the camera's lead `lead_m` along
## the heading. 0 at rest.
static func road_ahead_s(
	ppm: float, lead_m: float, view_px: Vector2, pitch_deg: float, speed: float, heading: Vector2
) -> float:
	if speed <= 0.0:
		return 0.0
	return road_ahead_m(ppm, lead_m, view_px, pitch_deg, heading) / speed


## The metres of road ahead (see road_ahead_s).
static func road_ahead_m(
	ppm: float, lead_m: float, view_px: Vector2, pitch_deg: float, heading: Vector2
) -> float:
	var h: Vector2 = heading.normalized()
	var half_x: float = view_px.x * 0.5 / ppm
	var half_y: float = view_px.y * 0.5 / ppm / sin(deg_to_rad(pitch_deg))
	var to_edge: float = INF
	if absf(h.x) > 1e-6:
		to_edge = half_x / absf(h.x)
	if absf(h.y) > 1e-6:
		to_edge = minf(to_edge, half_y / absf(h.y))
	return to_edge + lead_m


## The speed camera's target px/m at `speed`: ppm at rest, ppm_top from top_mps on, linear between.
static func target_ppm(ppm: float, ppm_top: float, top_mps: float, speed: float) -> float:
	return lerpf(ppm, ppm_top, clampf(speed / maxf(top_mps, 0.001), 0.0, 1.0))


## One tick of the zoom toward `target`: follow `k` of the gap, but never faster than `max_rate`
## px/m per second (the anti-pump cap).
static func approach(cur: float, target: float, k: float, max_rate: float, dt: float) -> float:
	var stepped: float = (target - cur) * clampf(k, 0.0, 1.0)
	var cap: float = max_rate * dt
	return cur + clampf(stepped, -cap, cap)


## The lead at `speed` m/s: per m/s, capped.
static func lead_at(per_mps: float, cap_m: float, speed: float) -> float:
	return minf(per_mps * speed, cap_m)


## The camera.json car-row block `--car-cam` names: "speed" (36 to 26 px/m with speed) or "wide"
## (32 px/m, 10 m lead); "" for fixed or absent (48 px/m, 7 m: the before). A menu mode's
## mode_override wins.
static func block_id() -> String:
	var v: String = mode_override if mode_override != "" else LaunchArgs.value("--car-cam")
	if v == "" and night_cars():
		v = "speed"  # n39 vehicles: the speed camera is the night's default (an explicit fixed wins)
	return v if v == "speed" or v == "wide" else ""


## Night n39's car upgrade is on (`--cars-n39=on`, or the umbrella `--n39=on` without an explicit
## `--cars-n39=off`): the same rule as the vehicles feature's own switch, read here because core
## names no feature.
static func night_cars() -> bool:
	if LaunchArgs.has("--cars-n39"):
		return LaunchArgs.value("--cars-n39") != "off"
	return LaunchArgs.on("--n39")


static func speed_on() -> bool:
	return block_id() != ""


## `ticks` sim ticks of the speed zoom from a camera.json car row's `speed` block at `speed`
## m/s, starting from `from` px/m on the first call; returns the px/m to draw at.
func follow(block: Dictionary, speed: float, ticks: int, from: float) -> float:
	var rest: float = block.get("ppm_rest", from)
	var top: float = block.get("ppm_top", from)
	var top_mps: float = block.get("top_mps", 28.0)
	var k: float = block.get("zoom_follow", 0.05)
	var rate: float = block.get("max_rate", 6.0)
	if zoom_ppm < 0.0:
		zoom_ppm = from
	var want: float = target_ppm(rest, top, top_mps, speed)
	for i: int in ticks:
		zoom_ppm = approach(zoom_ppm, want, k, rate, SimClock.TICK_DT)
	return zoom_ppm
