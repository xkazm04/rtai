class_name VehicleBurnLook
extends RefCounted
## Night n39 (render only, under CarsN39.on()): a car on its crash fuse reads as burning, and
## counts down on its own body. On a card the shader gets the fuse's spent share (custom.w): a
## burn line crawls from the nose to the tail over the fuse, the body ahead of it charred, the
## line itself the fire, and in the last quarter the paint still unburnt flashes amber. The
## dents under it are the first damage state's, not the second's: the fuse holds the car one
## knock from the wreck, and at that hp the smashed card is so dark that a burning car read as
## a wreck that still drove. Off the flag (or off a fuse) the card is the before, byte for byte.

## Added to a card's wear per step of the burn (above VehicleCards.SOUL): STEPS steps of the
## fuse ride in the wear's high bits (the shader's burn_bit and burn_steps).
const BIT: int = 2 * VehicleCards.SOUL
const STEPS: int = 63


## The share (0..1) of its fuse car `b` has burned; 0 when it is not on one.
static func share(b: VehicleBody) -> float:
	if not CarsN39.on() or b.fire_t < 0.0 or b.state == VehicleBody.State.WRECK:
		return 0.0
	return clampf(b.fire_t / maxf(VehicleFuseLook.fuse_s(), 0.01), 0.0, 1.0)


## The card wear of `b`: its state, seed and siren duty as before, and on a fuse the first
## damage state with the burn's step on top (n45 `dented`: its own state, HisCar draws the dents).
static func wear(b: VehicleBody, dented: bool = false) -> int:
	var duty: int = VehicleCards.duty(b.art, b.speed())
	if not CarsN39.on() or b.fire_t < 0.0 or b.state == VehicleBody.State.WRECK:
		return VehicleCards.wear(b.state, b.id) + duty
	var step: int = maxi(1, roundi(share(b) * STEPS))
	var under: VehicleBody.State = b.state if dented else VehicleBody.State.D1
	return VehicleCards.wear(under, b.id) + duty + BIT * step
