class_name InPicture
extends RefCounted
## n45 (--in-picture-n45, sim): nobody starts a blow or a shot at Rivet from where the player cannot
## see him. A blow is told by the body, so the body has to be in the picture when it begins; one
## begun there may end anywhere. Who is outside comes in first.
##
## The sim never asks the window. The picture is reckoned from the camera's own settings
## (camera.json, view.json: 32 px/m on foot, tilted to 70 degrees, 55 while a boss lives) for a
## 16:9 window, and from where Rivet stands: up and down the screen it is far shorter than across.

const FLAG: String = "--in-picture-n45"
## Half a 16:9 window: the 1280 x 800 canvas expands to 1422 x 800.
const HALF_PX: Vector2 = Vector2(711.0, 400.0)
const PPM: float = 32.0
## A metre of ground up the screen: sin of the pitch.
const PLAY_K: float = 0.9397
const BOSS_K: float = 0.8192
## A man is 1.9 m tall on the screen. At the upper edge he is in the picture once his raised arms
## are, at the lower one while no more than his feet are cut off.
const HEAD_M: float = 1.6
const FEET_M: float = 0.4
const SIDE_M: float = 0.4
## A boss is drawn this much of his height tall, and this share of him has to show.
const TALL_K: float = 0.8
const SHOWS: float = 0.6

## Where a man on foot may stand to begin, from Rivet (m).
var foot: Rect2 = ground(PPM, PLAY_K, HEAD_M, FEET_M)


## Null with the flag off: every hook is `if shown != null`.
static func shipped() -> InPicture:
	return InPicture.new() if LaunchArgs.on(FLAG) else null


## The ground the picture shows round its middle at `ppm`, for a body that needs `head` metres of
## the screen above its feet and may lose `feet` of them below.
static func ground(ppm: float, k: float, head: float, feet: float) -> Rect2:
	var half: Vector2 = HALF_PX / ppm
	var north: float = (half.y - head) / k
	var south: float = (half.y + feet) / k
	return Rect2(SIDE_M - half.x, -north, (half.x - SIDE_M) * 2.0, north + south)


func shows(at: Vector2, rivet: Vector2) -> bool:
	return foot.has_point(at - rivet)


## A boss at `off` from Rivet, drawn `height_m` tall.
static func shows_boss(off: Vector2, height_m: float) -> bool:
	return ground(PPM, BOSS_K, height_m * TALL_K * SHOWS, FEET_M).has_point(off)
