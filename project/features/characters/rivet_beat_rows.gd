class_name RivetBeatRows
extends RefCounted
## n39 rivet: which drawn row a RivetBeats beat puts on the figure (PlayerGuardPose.Phase as
## int). Rows 0-3 are the guard sheet's (lift, crouch, cross-block, arms flung); rows 4-7 are
## the four the parts could not make (rivet_beat.png, generated, tools/art/rivet_beat.py): arms
## thrown open for a perfect parry, a heavy hit from the front, and the two cells of his fall.

const REST: int = -1
const CROUCH: int = 1
const CROSS: int = 2
const FLUNG: int = 3
const DEFLECT: int = 4
const HIT: int = 5
const FALL: int = 6
const LAND: int = 7
## A blow at least this heavy (RivetBeats.weight) shows on the whole figure for STAGGER_TICKS.
const HEAVY: float = 0.75
const STAGGER_TICKS: int = 10
## The fall: FALL_TICKS toppling, then LAND_TICKS on his back, then the sprawl cell he keeps.
const FALL_TICKS: int = 5
const LAND_TICKS: int = 7


static func row(f: RivetBeats, base: int) -> int:
	if f.beat == RivetBeats.Beat.DEATH:
		if f.age < FALL_TICKS:
			return FALL
		return LAND if f.age < FALL_TICKS + LAND_TICKS else base
	if f.swinging and not f.bracing():
		return REST  # a swing's cells are his, and a guard row over them could draw him twice
	if f.beat == RivetBeats.Beat.PERFECT:
		return DEFLECT  # the blow beaten aside: arms thrown open, not the block
	if f.beat in [RivetBeats.Beat.BLOCK, RivetBeats.Beat.PARRY]:
		return CROSS  # the cross-block, at once, however late the guard came up
	if f.beat == RivetBeats.Beat.READY and f.posed:
		return CROUCH
	if f.beat == RivetBeats.Beat.HURT and f.weight >= HEAVY and f.age < STAGGER_TICKS:
		return REST if f.armed else HIT  # the rows have no gun or blade: armed, the lean carries it
	return base


## The facing a row is drawn in (an octant, 0 = right, 2 = toward the camera): his own, or for a
## hit and the fall the one that faces where the blow came from (the cells bend away from it).
static func oct(f: RivetBeats, phase: int, own: int) -> int:
	return f.blow_oct if phase >= HIT and f.blow_oct >= 0 else own


## A HIT cell only when the blow came from his front half; struck from behind he keeps his own
## facing and his arms fly (turning him round for ten ticks would read as a spin).
static func fitted(f: RivetBeats, phase: int, own: int) -> int:
	if phase != HIT or f.blow_oct < 0:
		return phase
	var off: int = absi(posmod(f.blow_oct - own + 4, 8) - 4)
	return HIT if off <= 2 else FLUNG


## The octant that looks back along `along` (ground axes: the way a blow travelled); -1 = none.
static func facing(along: Vector2) -> int:
	if along.length_squared() < 0.000001:
		return -1
	return posmod(roundi((-along).angle() / (PI / 4.0)), 8)
