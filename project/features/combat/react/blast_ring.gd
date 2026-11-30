class_name BlastRing
extends RefCounted
## n34 react 03y-c: a rocket's open smoke ring and flung slabs draw at this share of the splash
## radius (damage still reaches the whole splash): at 3.5 m the white spikes and grey shards hid a
## cluster of victims for about 6 frames at 32 px/m. `--blast-ring=off` = the full size.

const K: float = 0.6


## The share of the splash a ring or slab flight draws at.
static func k(rocket: bool) -> float:
	return K if rocket and LaunchArgs.value("--blast-ring") != "off" else 1.0
