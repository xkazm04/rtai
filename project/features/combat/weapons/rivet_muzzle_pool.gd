class_name RivetMuzzlePool
extends RefCounted
## n39 gfx round 2 (--look-n39): the one muzzle light a second the photosensitivity budget allows
## (FlashBudget.spend_light) is the PLAYER's when he is shooting. In a wave of a dozen cops the
## enemies' rounds took the budget nearly every second and Rivet's own gun never lit the street.
## Under the look an enemy round yields the light for YIELD_TICKS after a round of Rivet's, and
## Rivet's pool is its own kind: a wider three-band fan, two ticks longer than the base one, laid
## under the muzzle and printed into the ground (GroundLight). The budget itself is untouched:
## still at most one light a second.

const KIND: StringName = &"rivet_muzzle_pool"
const BASE: StringName = &"muzzle_flash"
## How long after a round of Rivet's the enemies' rounds leave the light to him (ticks).
const YIELD_TICKS: int = 90
const RADIUS_M: float = 2.4
const LIFE_TICKS: int = 6
## Three bands and a wide fan: lit ground under the muzzle and to both sides, not a wedge ahead.
const STEPS: int = 3
const CONE_DEG: float = 100.0


## Adds Rivet's kind to `kinds` (a copy of the base fan, wider and longer); nothing when off.
static func install(kinds: Dictionary[StringName, Dictionary]) -> void:
	if not LookN39.on() or not kinds.has(BASE):
		return
	var row: Dictionary = kinds[BASE].duplicate()
	row["radius_m"] = RADIUS_M
	row["life_ticks"] = LIFE_TICKS
	row["steps"] = STEPS
	row["cone_deg"] = CONE_DEG
	kinds[KIND] = row


## The light kind for a round of Rivet's: his own pool under the look, the base fan otherwise.
static func kind_of(kinds: Dictionary[StringName, Dictionary]) -> StringName:
	return KIND if kinds.has(KIND) else BASE


## Where the pool lies for a round first seen at `pos` (m) flying at `vel` (m/s): under the
## muzzle it left a tick ago, not a tick's flight ahead of the gun.
static func origin(pos: Vector2, vel: Vector2) -> Vector2:
	return pos - vel * SimClock.TICK_DT


## True when an enemy round at `tick` leaves the light to Rivet, who last fired at `rivet_tick`.
static func yields(tick: int, rivet_tick: int) -> bool:
	return LookN39.on() and rivet_tick >= 0 and tick - rivet_tick < YIELD_TICKS
