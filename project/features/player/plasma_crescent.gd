class_name PlasmaCrescent
extends RefCounted
## The --plasma-wide cut's drawn pieces: bands about the grip, outer edge the blade tip's path.
## One op per chord: its band, amber fill and ink rim (the rim is band[0]-band[1]).


static func steps(a0: float, a1: float, n7: bool) -> int:
	return MeleeSmearView.STEPS if n7 else maxi(2, ceili(absf(a1 - a0) / MeleeSmearView.CHORD_RAD))


static func ops(
	fan_a: PackedFloat32Array, grip: Vector2, len_px: float, fade: float, n7: bool
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var span: float = maxf(absf(fan_a[-1] - fan_a[0]), 0.0001)
	for i: int in range(1, fan_a.size()):
		var n: int = steps(fan_a[i - 1], fan_a[i], n7)
		for j: int in n:
			var a0: float = lerpf(fan_a[i - 1], fan_a[i], float(j) / n)
			var a1: float = lerpf(fan_a[i - 1], fan_a[i], float(j + 1) / n)
			var age: float = absf(fan_a[-1] - (a0 + a1) * 0.5) / span
			var strength: float = lerpf(1.0, MeleeSmearView.PLASMA_TAIL_A, age) * fade
			var amber: Color = MeleeSmearView.PLASMA_AMBER
			(
				out
				. append(
					{
						"band": band(grip, len_px, a0, a1, age),
						"fill": Color(amber, amber.a * strength),
						"rim": Color(Ink.INK, MeleeSmearView.BOLD_RIM_A * strength),
					}
				)
			)
	return out


## Thickness is a share of the blade length, thinning with age.
static func band(g: Vector2, len_px: float, a0: float, a1: float, age: float) -> PackedVector2Array:
	var inner: float = lerpf(MeleeSmearView.PLASMA_IN.x, MeleeSmearView.PLASMA_IN.y, age) * len_px
	var d0: Vector2 = Vector2.from_angle(a0)
	var d1: Vector2 = Vector2.from_angle(a1)
	return PackedVector2Array([g + d0 * len_px, g + d1 * len_px, g + d1 * inner, g + d0 * inner])
