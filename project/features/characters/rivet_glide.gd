class_name RivetGlide
extends RefCounted
## n45 guns-all (`--guns-all-n45`): Rivet does not hop when a blow or a reload goes from standing to
## running or back. A whole cell stands on his ground point; the same cell on running legs sits on
## their hips (RivetHalves.join), up to 0.7 m lower at the boss camera, and a bot's or a player's
## stop and go changed between the two within a tick; so does the step from the walk's legs to the
## run's. What the change moves him by is paid out over the next ticks, the whole figure together,
## so the two halves never part. Render only: the rig, his place and what he hits are not touched.

const FLAG: String = "--guns-all-n45"
const META: StringName = &"rivet_glide"
## The share of what is left that is kept from tick to tick.
const KEEP: float = 0.68
## Less than this (px) is paid at once; more than this is no step of his.
const LEAST: float = 0.5
const MOST: float = 40.0
## Cells whose lowest drawn thing is not his boots: the flame he throws at the camera reaches so
## many texels below them, and he stood on its tip, half his height over the ground.
const FLOATS: Dictionary[String, float] = {
	"p70/rivet_eq_flamethrower.png:6": 141.0,
	"p55/rivet_eq_flamethrower.png:6": 97.0,
}

var _rest: Vector2 = Vector2.ZERO
var _shift: Vector2 = Vector2.ZERO
var _acts: bool = false
var _legs: String = ""
var _at: float = -1.0


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## Sets a FLOATS cell down on his boots; the strip's other cells keep its own foot line.
static func land(card: Sprite2D) -> void:
	var on_card: String = str(card.get_meta(RivetFrames.ON, ""))
	if not on() or not on_card.ends_with("/rivet_eq_flamethrower.png"):
		return
	var cell: String = "%s:%d" % [on_card.trim_prefix(RivetStrips.DIR), card.frame]
	var high: float = card.texture.get_height() / float(card.vframes)
	card.offset.y = RivetStrips.foot_px(on_card) - high + FLOATS.get(cell, 0.0)


## The last step of RivetHalves.join. `acts`: the card shows an action's cell; `legs`: the
## sheet of the legs it rides on, "" for a whole cell; `shift`: what put it there (global px).
static func carry(rig: CutRig, card: Sprite2D, acts: bool, legs: String, shift: Vector2) -> void:
	if not on():
		return
	var glide: RivetGlide = rig.get_meta(META) if rig.has_meta(META) else null
	if glide == null:
		glide = RivetGlide.new()
		rig.set_meta(META, glide)
	card.global_position += glide._step(rig.t_alive, acts, legs, shift)


func _step(now: float, acts: bool, legs: String, shift: Vector2) -> Vector2:
	var ticks: int = roundi((now - _at) / SimClock.TICK_DT)
	if ticks < 0 or ticks > 3:
		_rest = Vector2.ZERO
		_acts = false
	if acts and _acts and legs != _legs:
		_rest += _shift - shift
	if ticks != 0:  # posed twice in one tick: the same place twice
		_rest *= pow(KEEP, clampi(ticks, 1, 3))
	if _rest.length() < LEAST or _rest.length() > MOST:
		_rest = Vector2.ZERO
	_at = now
	_acts = acts
	_legs = legs
	_shift = shift
	return _rest
