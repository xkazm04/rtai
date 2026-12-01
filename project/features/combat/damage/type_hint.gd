class_name TypeHint
extends RefCounted
## n35 types2 Y3: which carried weapon works on the robot Rivet aims at. The target is the nearest
## living robot (an enemies.json row with a resist or plate skip) inside his aim cone, or one
## within CLOSE_M whatever the aim. A weapon's read against that robot's FRONT: its type's
## DamageResist k times the front plate (FoeArmor.k from straight ahead), unless the type skips the
## plate. EFFECTIVE when the type skips the plate or that figure is >= EFFECTIVE_K, POOR when it is
## <= POOR_K, else NORMAL. Read only (no sim change); drawn by TypeHintPip on the weapon wheel's
## readout and the HUD weapon slot. `--type-hint=off` is the before (no pips); none with
## `--damage-types=off`.

const FLAG: String = "--type-hint"
const EFFECTIVE_K: float = 1.5
const POOR_K: float = 0.5
const RANGE_M: float = 14.0
## cos(55 degrees): the aim cone's half-angle.
const CONE_COS: float = 0.574
const CLOSE_M: float = 2.5
const POOR: int = -1
const NORMAL: int = 0
const EFFECTIVE: int = 1

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag


static func on() -> bool:
	var want: bool = mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) != "off"
	return want and DamageResist.on()


## The robot the hint reads against (null: none, or the hint is off).
static func target(arena: CombatArena) -> Fighter:
	if arena == null or not on():
		return null
	var rivet: Fighter = arena.rivet
	var best: Fighter = null
	var best_d: float = INF
	for h: Fighter in arena.hostiles:
		if not h.alive() or DamageResist.row_of(h.archetype) == null:
			continue
		var off: Vector2 = h.pos - rivet.pos
		var d: float = off.length()
		var aimed: bool = d <= RANGE_M and rivet.facing.dot(off / maxf(d, 0.001)) >= CONE_COS
		if (aimed or d <= CLOSE_M) and d < best_d:
			best = h
			best_d = d
	return best


## The damage type wheel slot `id` deals (hands = the claw).
static func type_of(id: StringName) -> StringName:
	return DamageTypes.resisted_type(MeleeTable.CLAW if id == RivetWheel.HANDS else id)


## EFFECTIVE / NORMAL / POOR for wheel slot `id` against `h`'s front (`squad` gives the plate).
## n36 soften: a light round reads at least the robot's light floor (DamageResist.light_floor).
static func read(h: Fighter, id: StringName, squad: ArenaSquad) -> int:
	var type: StringName = type_of(id)
	var weapon: StringName = MeleeTable.CLAW if id == RivetWheel.HANDS else id
	var k: float = maxf(front_k(h, type, squad), DamageResist.light_floor(h.archetype, weapon))
	return rate(k, DamageResist.ignores_plate(h.archetype, type))


## The read of a front figure `k` (resist x plate); a type that skips the plate is effective.
static func rate(k: float, skips_plate: bool) -> int:
	if skips_plate or k >= EFFECTIVE_K:
		return EFFECTIVE
	return POOR if k <= POOR_K else NORMAL


## `type`'s multiplier on `h` struck from straight ahead: resist x front plate (1 when skipped).
static func front_k(h: Fighter, type: StringName, squad: ArenaSquad) -> float:
	var plate: float = FoeArmor.k(h, -h.facing, &"shot", squad)
	if DamageResist.ignores_plate(h.archetype, type):
		plate = maxf(plate, 1.0)
	return plate * DamageResist.k(h.archetype, type)
