class_name PictureFrame
extends RefCounted
## n45 in-picture (dev): the ground a normal 16:9 window shows, reckoned as the camera reckons it
## (CameraRig, ViewMode.zoom_of, PrintStage.place), with no window needed. On foot the camera
## stands on Rivet; in a car the rig is stepped here as CityView steps it.

## The 1280 x 800 canvas expands to this in a 16:9 window.
const SIZE_PX: Vector2 = Vector2(1422.2, 800.0)

var ppm: float = 32.0
var pitch_deg: float = 70.0
## The camera's point on the ground (m).
var eye: Vector2 = Vector2.ZERO
var _rig: CameraRig = null
var _view: ViewPitch = ViewPitch.of("combo")


## On foot: `boss` = the pitch the view eases to while a boss lives.
func on_foot(rivet: Vector2, boss: bool) -> void:
	pitch_deg = _view.boss_pitch if boss else _view.play_pitch
	ppm = 32.0
	eye = rivet


## In the city: the rig's own mode, zoom and look-ahead.
func in_city(tick: int, focus: Vector2, seated: bool) -> void:
	if _rig == null:
		_rig = CameraRig.new()
		_rig.snap(&"car" if seated else &"on_foot")
	_rig.set_mode(&"car" if seated else &"on_foot", tick)
	_rig.follow(tick, focus)
	pitch_deg = 70.0
	ppm = _rig.ppm()
	eye = focus + _rig.offset_px(1.0)


func ground_k() -> float:
	return sin(deg_to_rad(pitch_deg))


## Half the picture, in metres of the screen.
func half() -> Vector2:
	return SIZE_PX * 0.5 / ppm


## How much of a body `size` (m of screen, standing on `at`) is in the picture, 0..1.
func share(at: Vector2, size: Vector2) -> float:
	var k: float = ground_k()
	var middle: Vector2 = Vector2(eye.x, eye.y * k)
	var box: Rect2 = Rect2(at.x - size.x * 0.5, at.y * k - size.y, size.x, size.y)
	var seen: Rect2 = Rect2(middle - half(), half() * 2.0).intersection(box)
	return seen.get_area() / box.get_area()
