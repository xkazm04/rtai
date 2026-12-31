class_name VehicleOneMore
extends RefCounted
## n45 (sim, --one-more-touch-n45, free roam only): one more touch after an arrest. His car has
## about a quarter of its health left when the officers stop it, and one touch on the way out used
## to end the escape. Once they have stopped him (VehiclePursuitHalt) and he drives off, the first
## touch that would wreck his car leaves it a sliver instead (VehicleFuse lights no fuse); the next
## one counts in full. For that car, while he is in it; one that stands among them has nothing.
## A touch is one contact, not one tick: two cars that meet hit each other for some ticks. And a car
## on its sliver has had its touch: another stop gives it none, or it could be stopped and rammed
## for ever. Health, damage and fuse are as before. No draws: a replay reproduces it.

const FLAG: String = "--one-more-touch-n45"
## From this speed on he drives: under it the halt itself takes him for standing.
const DRIVES_MPS: float = VehiclePursuitHalt.STILL_MPS
## As long as one touch lasts, whatever hits him in it (0.2 s, as KingCars.APART_TICKS).
const TOUCH_TICKS: int = 12
## Health up to here is the sliver (VehicleFuse leaves 0.01).
const SLIVER_HP: float = 0.02

## Touches spared so far (evidence and tests).
var spared: int = 0
var _car: int = -1  ## the id of the car they stopped, until its touch is over
var _drives: bool = false
var _left: int = 0  ## ticks the touch he survives still lasts


static func fitted() -> VehicleOneMore:
	return VehicleOneMore.new() if LaunchArgs.on(FLAG) else null


## The officers have stopped him in car `b`, which has `hp_left`.
func stopped(b: VehicleBody, hp_left: float) -> void:
	if hp_left <= SLIVER_HP:
		return
	_car = b.id
	_drives = false
	_left = 0


## Before the cars step: whether he drives by now, has left the car, or the touch is over.
func begin(driving: VehicleBody) -> void:
	var over: bool = _left == 1
	_left = maxi(_left - 1, 0)
	if over or driving == null or driving.id != _car:
		_car = -1
		return
	_drives = _drives or driving.speed() >= DRIVES_MPS


## True when this hit, which would wreck `b`, belongs to the touch he survives.
func takes(b: VehicleBody) -> bool:
	if b.id != _car or not _drives:
		return false
	if _left == 0:
		_left = TOUCH_TICKS
		spared += 1
	return true


func write_state(out: StreamPeerBuffer) -> void:
	for n: int in [_car, int(_drives), _left, spared]:
		out.put_32(n)
