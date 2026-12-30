class_name KingTemper
extends RefCounted
## n45 (`--kings-men-n45`, render only): King's decree on the bodies of his guards while its buff
## lasts, where the shipped fight burns a ring under each: they run hot. The fists are red-hot iron
## in amber, the visor burns, flames stand up behind the head (KingBlaze), and he walks with his
## chest out and both fists low and wide. No arm goes up: a raised fist is the blow's own tell.

const RISE: int = 14
const COOL: int = 26
const FIST: Color = Color(4.6, 2.3, 0.6)
const ARM: Color = Color(2.1, 1.35, 0.7)
## How far his body goes to the hot walk's pose.
const BEARING: float = 0.85

## 0 = cold .. 1 = in full blaze.
var heat: float = 0.0
var _puppet: GangPuppet = GangPuppet.new()
var _blazes: Dictionary[int, KingBlaze] = {}


## `steps` ticks of the decree: lit, or going out.
func step(lit: bool, steps: int) -> void:
	heat = clampf(heat + float(steps) / (RISE if lit else -COOL), 0.0, 1.0)


## A guard after his rig's step and his pose: `now` moves the flames.
func wear(rig: CutRig, f: BossFight, now: int) -> void:
	var k: float = heat if f.state != BossFight.State.DEFEATED else 0.0
	for side: RigLimbs in rig.sides:
		_glow(side.upper, ARM, k)
		_glow(side.fore, FIST, k)
		_glow(side.hand, FIST, k)
	_burn(rig, f.body.id, now, k)
	if k <= 0.0 or f.state != BossFight.State.IDLE:
		return
	var x: float = Vector2.from_angle(rig.facing).x
	var pump: float = sin(float(now) * 0.35) * 0.07
	var near: float = 1.0 if GangPuppet.fist_side(Vector2.from_angle(rig.facing)).x >= 0.0 else -1.0
	var pose: Array[float] = [
		near * 0.84, 0.56 + pump, -near * 0.84, 0.56 - pump, 0.12, -x * 0.1, 0.0, 0.0, BEARING * k
	]
	_puppet.lay(rig, PackedFloat32Array(pose), false)


static func _glow(part: Sprite2D, hot: Color, k: float) -> void:
	if part != null:
		part.self_modulate = Color.WHITE.lerp(hot, k)


## The flames and the eyes hang on his head card; a card built anew gets new ones.
func _burn(rig: CutRig, id: int, now: int, k: float) -> void:
	var blaze: KingBlaze = _blazes.get(id) if is_instance_valid(_blazes.get(id)) else null
	if blaze == null and k > 0.0 and rig.head_card != null:
		blaze = KingBlaze.on(rig.head_card)
		_blazes[id] = blaze
	if blaze != null:
		blaze.burn(k, now + id * 7)
