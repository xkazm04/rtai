class_name ImpactN40
extends RefCounted
## n40 impact: is tonight's hits-and-deaths pass on? `--impact-n40=on`, or the night's umbrella
## `--n40=on` unless `--impact-n40=off` says otherwise. View only: nothing here is read by the sim.

const FLAG: String = "--impact-n40"
const UMBRELLA: String = "--n40"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flags


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)


## The King's perfect-parry beat, decluttered (n40 brief item 2): one flare (ClashArt's flare and
## sparks), one deflect (Rivet's own blade sweep), one star (BossParryFlash's) and one teal ring
## (the soul's chain round the boss). The two white rings that also left the contact go: the
## impact row's double ring and BossParryFlash's ring round the star. Boss perfect parries only;
## a plain parry and the street keep their rings.
static func quiet_ring(row_id: StringName) -> bool:
	return row_id == &"perfect" and on()


## BossParryFlash draws its ring round the star: not for a perfect parry with the pass on.
static func parry_ring(perfect: bool) -> bool:
	return not (perfect and on())


## The answer takes the beat over (n40 still-weak from n39 r4): when an answer lands after a boss
## perfect parry, the perfect flare still burning (9 ticks) stops, so the answer's flare is the one
## star on screen instead of two stacked over Rivet's knees; and the answer draws no ring (its cream
## ring at his feet with the soul's teal stroke through it read as a dial). Sparks, focus lines and
## the held frame stay. A street answer is untouched. Returns `b` for the caller to keep.
static func over(bursts: Array[ClashBurst], b: ClashBurst) -> ClashBurst:
	if b.row.id != &"answer" or not on():
		return b
	for old: ClashBurst in bursts:
		if old.row.id == &"perfect":
			b.ring_cut = true
			if old.cut_tick < 0:
				old.cut_tick = b.tick
	return b
