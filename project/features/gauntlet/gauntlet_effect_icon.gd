class_name GauntletEffectIcon
extends RefCounted
## n34 chores C2: the picture on a gauntlet pick card of kind "effect" (a weapon-effect upgrade such
## as Overkill Carry). Cut as a flat cream silhouette with an ink outline, like the weapon icons.
## A rank 2 ref ("overkill_carry_2") shows its rank 1 picture, so one file serves the line.

const DIR: String = "res://features/gauntlet/art/"
const PREFIX: String = "effect_"

static var _cache: Dictionary[StringName, Texture2D] = {}


## The icon of effect `ref`, or null when no file is cut for it.
static func icon(ref: StringName) -> Texture2D:
	if not _cache.has(ref):
		var path: String = path_of(ref)
		_cache[ref] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _cache[ref]


## The file an effect ref resolves to: `effect_<ref without a trailing _<rank>>.png`.
static func path_of(ref: StringName) -> String:
	return DIR + PREFIX + base_of(ref) + ".png"


## `overkill_carry_2` -> `overkill_carry`; a ref with no rank suffix is unchanged.
static func base_of(ref: StringName) -> String:
	var text: String = String(ref)
	var cut: int = text.rfind("_")
	if cut > 0 and text.substr(cut + 1).is_valid_int():
		return text.substr(0, cut)
	return text
