class_name RoofLift
extends RefCounted
## n39 gfx round 4: roofs and facades print lighter (roof_lift.gdshader). The baked roof plates
## and the gauntlet's fronts are dense engraving, the heaviest tone on the page; the poster's
## roofs are cream with ink lines. The city's `roofs` band (ChunkView) takes the gamma lift; the
## gauntlet's roofs and fronts, drawn in the floor's one canvas item, take a lighter modulate.
## Behind LookN39.asked() (`--look-n39=on` by name, or `--n39=on`): a round-4 addition, not part
## of the look's default. Off: an empty RID and the old modulates, drawn as before. Render only.

const SHADER: String = "res://assets/shaders/roof_lift.gdshader"
## The gauntlet roofs' modulate under the lift (they were drawn at 0.83 / 0.76 grey; over 1
## lifts the art, paper clips at white), and the fronts'.
const ROOF_K: float = 1.15
const FRONT_K: float = 1.35

static var _mat: ShaderMaterial = null


static func on() -> bool:
	return LookN39.asked()


static func material() -> ShaderMaterial:
	if not on() or not ResourceLoader.exists(SHADER):
		return null
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
	return _mat


## The material for a ChunkView band item: the lift on the roofs band, else none.
static func band_rid(roofs: bool) -> RID:
	var mat: ShaderMaterial = material() if roofs else null
	return mat.get_rid() if mat != null else RID()


## A gauntlet roof's grey modulate `grey`, lifted toward white under the lift.
static func roof_grey(grey: float) -> Color:
	var g: float = ROOF_K if on() else grey
	return Color(g, g, g)


## A gauntlet front's modulate.
static func front_tone() -> Color:
	return Color(FRONT_K, FRONT_K, FRONT_K) if on() else Color.WHITE
