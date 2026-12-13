class_name CardKeyline
extends RefCounted
## n39 gfx round 4: the one-pixel paper keyline round a whole-figure actor card
## (card_keyline.gdshader), the thin version of the cream sticker rim the owner approved to try
## (verdict 2026-12-13, mock `r2/mock_keyline.png`; the cut rigs' rim, halved on 2026-11-03, is not
## touched). One shared material, handed out through `CastFarCard.tint_of(false)`: every card view
## that already swaps to the hit flash and back gets the keyline in the "back" state.
## `--keyline-n39=on`, also on under the umbrella `--n39=on` unless `--keyline-n39=off`.
## Null when off: a null material draws as before.

const FLAG: String = "--keyline-n39"
const SHADER: String = "res://assets/shaders/card_keyline.gdshader"

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1
static var _read: int = -1
static var _mat: ShaderMaterial = null


static func on() -> bool:
	if forced >= 0:
		return forced == 1
	if _read < 0:
		var own: bool = LaunchArgs.on(FLAG)
		var umbrella: bool = LaunchArgs.on(LookN39.UMBRELLA)
		_read = int(LookN39.decide(own, umbrella, LaunchArgs.has(FLAG), LaunchArgs.value(FLAG)))
	return _read == 1


## The shared keyline material, or null when the keyline is off.
static func material() -> ShaderMaterial:
	if not on() or not ResourceLoader.exists(SHADER):
		return null
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
		_mat.set_shader_parameter(&"paper", PaletteTokens.shared().color(&"paper"))
	return _mat
