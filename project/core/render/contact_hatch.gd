class_name ContactHatch
extends RefCounted
## n39 gfx: the pen-work material of every actor contact shadow (contact_hatch.gdshader): the n31
## soft ink rings become world-locked hatching, the family the prop and car shadows already
## use, so everything on the street stands on the same drawn shadow. One shared material; null when
## the look is off, and a node with a null material draws exactly as before.

const SHADER: String = "res://assets/shaders/contact_hatch.gdshader"
## How much further the shadow slides down-light under the look (x the view's contact slide): the
## poster's shadows sit beside the feet, the n31 rings almost under them.
const SLIDE_K: float = 2.5

static var _mat: ShaderMaterial = null


## The shared material, or null when --look-n39 is off (assign it to a shadow node's `material`).
static func material() -> ShaderMaterial:
	if not LookN39.on() or not ResourceLoader.exists(SHADER):
		return null
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
		_mat.set_shader_parameter(&"grime_tex", GrimeLattice.texture())
	return _mat


## The contact slide's factor: SLIDE_K under the look, 1 otherwise.
static func slide_k() -> float:
	return SLIDE_K if LookN39.on() else 1.0
