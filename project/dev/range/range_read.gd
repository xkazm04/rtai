class_name RangeRead
extends RefCounted
## n36 shooting range (dev only): the read of one real hit, in the n35 TypeHint terms
## (effective / normal / poor), and the readout's text. TypeHint reads a weapon against a robot's
## front; here the plate is the one the hit actually met (FoeArmor.k along its direction), a blast
## skips it as FoeArmor.impact does, and a human row with no resist reads its plate alone (the riot
## shield from the front is poor). With `--damage-types=off` only the plate counts.

const SIDE_COS: float = 0.5

static var _blast: Dictionary[StringName, bool] = {}


## TypeHint.EFFECTIVE / NORMAL / POOR for `weapon` hitting `h` along `dir`.
static func rate(h: Fighter, weapon: StringName, dir: Vector2, squad: ArenaSquad) -> int:
	return TypeHint.rate(k(h, weapon, dir, squad), skips(h, weapon))


## The hit's multiplier: plate met along `dir` (1 for a blast or a skipped plate) x resist.
static func k(h: Fighter, weapon: StringName, dir: Vector2, squad: ArenaSquad) -> float:
	var type: StringName = DamageTypes.resisted_type(weapon)
	var plate: float = 1.0 if blast(weapon) else FoeArmor.k(h, dir, &"shot", squad)
	if not DamageResist.on():
		return plate
	if DamageResist.ignores_plate(h.archetype, type):
		plate = maxf(plate, 1.0)
	return plate * DamageResist.k(h.archetype, type)


static func skips(h: Fighter, weapon: StringName) -> bool:
	return (
		DamageResist.on()
		and DamageResist.ignores_plate(h.archetype, DamageTypes.resisted_type(weapon))
	)


## True for a gun whose round bursts (weapons.json splash radius): it skips the plate.
static func blast(weapon: StringName) -> bool:
	if _blast.is_empty():
		for w: WeaponSpec in WeaponTable.shipped().weapons.values():
			_blast[w.id] = w.splash_radius_m > 0.0
	return _blast.get(weapon, false)


static func rating_key(rating: int) -> StringName:
	if rating == TypeHint.EFFECTIVE:
		return &"RANGE__EFFECTIVE"
	return &"RANGE__POOR" if rating == TypeHint.POOR else &"RANGE__NORMAL"


## FRONT / SIDE / REAR of a hit's bearing (1 = straight into the face).
static func side_key(bearing: float) -> StringName:
	if bearing >= SIDE_COS:
		return &"RANGE__FRONT"
	return &"RANGE__REAR" if bearing <= FoeArmor.REAR_COS else &"RANGE__SIDE"


static func type_key(type: StringName) -> StringName:
	return StringName("RANGE__TYPE__" + (String(type).to_upper() if type != &"" else "NONE"))


static func kind_key(kind: StringName) -> StringName:
	return StringName("RANGE__KIND__" + String(kind).to_upper())


## The post's readout lines (translated): its name, the last hit, its read, the last kill.
static func lines(post: RangePost) -> PackedStringArray:
	var out: Array[String] = [t(kind_key(post.kind))]
	if post.rear:
		out[0] += "  " + t(&"RANGE__BACK_TURNED")
	if post.last_damage == RangePost.NONE:
		return PackedStringArray(out)
	var hit: Dictionary = {
		"damage": ("%.2f" % post.last_damage) + ("+" if post.last_lethal else ""),
		"type": t(type_key(post.last_type)),
		"side": t(side_key(post.last_bearing)),
	}
	out.append(t(&"RANGE__HIT").format(hit))
	out.append(t(rating_key(post.last_rating)))
	if post.last_ttk_s != RangePost.NONE:
		var kill: Dictionary = {"seconds": "%.2f" % post.last_ttk_s, "hits": post.last_kill_hits}
		var key: StringName = &"RANGE__TTK_ONE" if post.last_kill_hits == 1 else &"RANGE__TTK"
		out.append(t(key).format(kill))
	return PackedStringArray(out)


static func t(key: StringName) -> String:
	return String(TranslationServer.translate(key))
