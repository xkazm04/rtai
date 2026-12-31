class_name HisCar
extends RefCounted
## n45 (render only, --his-car-n45): the car Rivet drives is told from the four sedans like it, and
## a bump looks like a bump. `look()` once a drawn frame: the car he drives wears his own paper
## keyline; it stays while he stands by it and goes when he walks FAR_M away. `wear()` packs the
## share of its hp a car has lost, so the card's dents grow with the damage instead of turning
## black at the second state, and a burning car keeps them. What the sim reads (hp, state) is not
## touched. Off: the card's wear and custom data are the before, number for number.

const FLAG: String = "--his-car-n45"
## Packed above the wear and the burn's steps (VehicleBurnLook: 6 bits from BIT on).
const MARK: int = 64 * VehicleBurnLook.BIT
const MARK_STEPS: int = 7
const HURT: int = (MARK_STEPS + 1) * MARK
const HURT_STEPS: int = 15
const FAR_M: float = 9.0
const FADE_FRAMES: float = 24.0

var live: bool = LaunchArgs.on(FLAG)
var _car: VehicleBody = null
var _shown: float = 0.0
var _hp: float = 100.0


## Which car is his now, and how much of the line shows.
func look(svc: VehicleService) -> void:
	if not live:
		return
	_hp = svc.rules.hp
	var by: bool = true
	if svc.driving != null and svc.driving != _car:
		_car = svc.driving
		_shown = 0.0
	elif svc.driving == null and _car != null:
		by = _car.pos.distance_to(svc.world.player_pos()) < FAR_M
	_shown = clampf(_shown + (1.0 if by else -1.0) / FADE_FRAMES, 0.0, 1.0)
	if _shown == 0.0 or (_car != null and _car.state == VehicleBody.State.WRECK):
		_car = null


## The card's wear of one of the service's cars.
func wear(b: VehicleBody) -> int:
	if not live or b.state == VehicleBody.State.WRECK:
		return VehicleBurnLook.wear(b)
	var mark: int = roundi(_shown * MARK_STEPS) if b == _car else 0
	return VehicleBurnLook.wear(b, true) + mark * MARK + hurt(b.hp_lost)


## The wear of the city's own car in `slot`, shown in state `st` (its damage is in the book).
func wear_of(book: VehicleTraffic, slot: int, st: int) -> int:
	var lost: float = book.lost_of(slot) if live and book != null else 0.0
	return VehicleCards.wear(st, slot) + hurt(lost)


## The packed share of its hp a car has lost: any loss shows, all of it is HURT_STEPS.
func hurt(lost: float) -> int:
	if not live or lost <= 0.0:
		return 0
	return clampi(ceili(lost / _hp * HURT_STEPS), 1, HURT_STEPS) * HURT


## The instance's custom data: cell, mirrored view, wear, and what is packed above it. The engine
## keeps these as half floats (whole numbers up to 2048), so a burn step above the wear costs it
## its dents; a car packed here carries the step beside the mirror flag instead.
static func custom(cell: float, mirror: float, worn: int) -> Color:
	if worn < MARK:
		return Color(cell, mirror, float(worn), 0.0)
	@warning_ignore_start("integer_division")
	var burn: int = worn / VehicleBurnLook.BIT % (VehicleBurnLook.STEPS + 1)
	var above: int = worn / MARK
	@warning_ignore_restore("integer_division")
	return Color(cell, mirror + 2.0 * burn, float(worn % VehicleBurnLook.BIT), float(above))
