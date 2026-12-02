class_name BossIntel
extends RefCounted
## wk 02 CL-04: what the next boss wave holds and which weapons answer it, read only. The roster
## comes from the session's own composer (GauntletWaves.composer()): its per-wave preview has its
## own sequence and never touches the live stream. A weapon's read is TypeHint's rule taken from
## the tables, with no fighter on the field: the type's DamageResist k times the robot's plate on
## that face (front: shield_front_mult, rear: rear_mult), at least its light floor for a light
## round; a type in the row's plate_ignore is EFFECTIVE. "Next" is the wave fought next
## (run.wave + 1), not pick_wave + 1.

const FRONT: StringName = &"front"
const REAR: StringName = &"rear"
const ANY: StringName = &"any"

static var _roster: EnemyRoster


## The boss of the first boss wave in [wave, wave + lookahead - 1], or &"" when none comes.
static func next_boss(composer: GauntletComposer, wave: int, lookahead: int = 1) -> StringName:
	if composer == null or composer.boss_every < 1:
		return &""
	for w: int in range(maxi(wave, 1), maxi(wave, 1) + maxi(lookahead, 1)):
		if w % composer.boss_every != 0:
			continue
		var roster: Array[StringName] = composer.compose(w)
		if not roster.is_empty():
			return roster[0]
	return &""


## The wave number of next_boss's wave (0 when none).
static func boss_wave(composer: GauntletComposer, wave: int, lookahead: int = 1) -> int:
	if next_boss(composer, wave, lookahead) == &"":
		return 0
	for w: int in range(maxi(wave, 1), maxi(wave, 1) + maxi(lookahead, 1)):
		if w % composer.boss_every == 0:
			return w
	return 0


## EFFECTIVE, NORMAL or POOR (TypeHint's constants) for weapon `weapon_id` against row `kind`'s
## `face`; ANY gives the better of the two faces. NORMAL for a row with no resist or plate skip.
static func rate(kind: StringName, weapon_id: StringName, face: StringName = FRONT) -> int:
	if face == ANY:
		return maxi(rate(kind, weapon_id, FRONT), rate(kind, weapon_id, REAR))
	if DamageResist.row_of(kind) == null:
		return TypeHint.NORMAL
	var type: StringName = DamageTypes.resisted_type(weapon_id)
	var skips: bool = DamageResist.ignores_plate(kind, type)
	var plate: float = plate_k(kind, face)
	if skips:
		plate = maxf(plate, 1.0)
	var k: float = plate * DamageResist.k(kind, type)
	return TypeHint.rate(maxf(k, DamageResist.light_floor(kind, weapon_id)), skips)


## The plate multiplier of row `kind` struck on `face`, from the roster table.
static func plate_k(kind: StringName, face: StringName) -> float:
	if _roster == null:
		_roster = EnemyRoster.shipped()
	var arch: EnemyRoster.Archetype = _roster.archetype(kind)
	var wall: bool = arch != null and arch.sig != null and arch.sig.kind == &"wall"
	if arch == null or not (arch.explicit_spawn or wall):
		return 1.0  # FoeArmor.k: only spawned robots and wall signatures carry a plate
	if face == REAR:
		return arch.rear_mult
	if not arch.explicit_spawn and arch.sig.plate_front_mult >= 0.0:
		return arch.sig.plate_front_mult
	return arch.shield_front_mult


## The weapons of `pool` rated EFFECTIVE against `kind` on `face`, in pool order.
static func counters(
	kind: StringName, pool: Array[StringName], face: StringName = FRONT
) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in pool:
		if rate(kind, id, face) == TypeHint.EFFECTIVE:
			out.append(id)
	return out


## The robot (a row with a resist or plate skip) that `roster` holds most of; &"" when none.
## Ties keep roster order.
static func main_robot(roster: Array[StringName]) -> StringName:
	var counts: Dictionary[StringName, int] = {}
	var best: StringName = &""
	for id: StringName in roster:
		if DamageResist.row_of(id) == null:
			continue
		counts[id] = counts.get(id, 0) + 1
		if best == &"" or counts[id] > counts[best]:
			best = id
	return best


## wk 02 CL-06: the damage types EFFECTIVE on row `kind`'s `face` (TypeHint's rule, no light
## floor), in DamageTypes.ALL order.
static func weak_types(kind: StringName, face: StringName = FRONT) -> Array[StringName]:
	var out: Array[StringName] = []
	if DamageResist.row_of(kind) == null:
		return out
	var plate: float = plate_k(kind, face)
	for type: StringName in DamageTypes.ALL:
		var skips: bool = DamageResist.ignores_plate(kind, type)
		var k: float = (maxf(plate, 1.0) if skips else plate) * DamageResist.k(kind, type)
		if TypeHint.rate(k, skips) == TypeHint.EFFECTIVE:
			out.append(type)
	return out


## wk 02 (for area 08's kill-strip warm-up): the distinct enemy kinds of the wave `waves` fights
## next, in roster order, readable before it spawns (the same deterministic preview).
static func next_kinds(waves: GauntletWaves) -> Array[StringName]:
	var out: Array[StringName] = []
	if waves == null or waves.composer() == null:
		return out
	for id: StringName in waves.composer().compose(waves.next_wave()):
		if not out.has(id):
			out.append(id)
	return out
