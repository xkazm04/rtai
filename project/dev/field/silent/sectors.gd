extends RefCounted
## Three decks of the same cargo tower. The service shaft bypasses the noisy lift.


func assemble() -> Array[SilentDeck06]:
	var roofs: Array[SilentDeck06] = [_apron(), _records(), _pier()]
	for level: SilentDeck06 in roofs:
		level.index_grid()
	return roofs


func _apron() -> SilentDeck06:
	var d := SilentDeck06.new()
	d.entry = Vector2(5.61, 6.54)
	d.solid(SilentCover06.Kind.BUILDING, Vector2(9.92, -13.05), Vector2(9.02, 4.37))
	d.solid(SilentCover06.Kind.DUCT, Vector2(2.612, -14.33), Vector2(5.69, 1.7))
	d.solid(SilentCover06.Kind.COOLER, Vector2(-5.864, -5.794), Vector2(5.245, 8.913))
	d.crates(-6.831, -.417, 2.55, 1.733)
	d.crates(5.197, 4.546, 3.911, 2.486, 2)
	d.crates(6.033, 1.985, 2.469, 2.465, 2)
	d.crates(12.991, -2.686, 2.346, 2.654)
	d.crates(-8.886, 7.335, 2.151, 2.325)
	d.post(SilentMark06.Kind.LIFT, 9.82, -9.907, 64)
	d.post(SilentMark06.Kind.VENT, 3.04, -12.51, 78)
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(-3.21, 5.29),
				Vector2(-4.17, 8.22),
				Vector2(-7.3, 4.6),
				Vector2(-2.7, 1.76),
				Vector2(1.71, 2.14),
				Vector2(1.56, 6.14)
			]
		)
	)
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(.89, -6.53),
				Vector2(-.37, -.67),
				Vector2(3.77, -.27),
				Vector2(9.32, -3.39),
				Vector2(9.06, -8.22),
				Vector2(.97, -9.48)
			]
		)
	)
	return d


func _records() -> SilentDeck06:
	var d := SilentDeck06.new()
	d.entry = Vector2(10.73, 8.82)
	d.alternate = Vector2(-8.27, 2.532)
	d.solid(SilentCover06.Kind.BUILDING, Vector2(2.29, -13.08), Vector2(8.739, 3.338))
	d.solid(SilentCover06.Kind.DESK, Vector2(-7.61, -10.65), Vector2(2.59, 1.341))
	d.solid(SilentCover06.Kind.DESK, Vector2(11.13, -6.15), Vector2(2.59, 1.341))
	d.solid(SilentCover06.Kind.CONVEYOR, Vector2(-2.88, -1.47), Vector2(8.47, 2.15))
	d.solid(SilentCover06.Kind.COOLER, Vector2(5.45, 1.77), Vector2(3.89, 6.19))
	d.crates(-5.06, -6.91, 2.751, 2.36, 2)
	d.crates(.839, -7.23, 3.361, 2.41, 2)
	d.crates(7.425, -7.83, 2.631, 3.12)
	d.crates(10.741, 1.2, 2.59, 3.69, 2)
	d.crates(-7.46, 5.52, 3.18, 2.61)
	d.crates(-1.61, 4.11, 4.26, 2.39, 2)
	d.post(SilentMark06.Kind.TALLY, 11.13, -4.58, 108)
	d.post(SilentMark06.Kind.STRIP, -7.61, -9.19, 108)
	d.post(SilentMark06.Kind.LIFT, 2.29, -10.42, 66)
	d.marks[2].online = false
	_sort_patrols(d)
	return d


func _sort_patrols(d: SilentDeck06) -> void:
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(8.54, -4.28),
				Vector2(8.63, 6.31),
				Vector2(2.33, 7.27),
				Vector2(2.43, -3.41),
				Vector2(11.43, -3.107)
			]
		)
	)
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(-8.78, -8.54),
				Vector2(-8.28, 1.22),
				Vector2(.68, 1.4),
				Vector2(.88, -4.47),
				Vector2(-8.28, -4.54)
			]
		)
	)
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(-2.22, -9.82),
				Vector2(5.23, -9.619),
				Vector2(4.14, -4.051),
				Vector2(-2.22, -4.13)
			]
		)
	)


func _pier() -> SilentDeck06:
	var d := SilentDeck06.new()
	d.entry = Vector2(2.53, 8.42)
	d.solid(SilentCover06.Kind.MAST, Vector2(-6.93, -13.09), Vector2(5.38, 2.94))
	d.solid(SilentCover06.Kind.DESK, Vector2(11.89, 3.18), Vector2(2.598, 1.341))
	d.solid(SilentCover06.Kind.CONVEYOR, Vector2(7.23, -7.912), Vector2(9.78, 2.15))
	d.crates(-7.383, 2.35, 2.935, 4.321, 2)
	d.crates(-2.92, 5.646, 3.6, 2.821)
	d.crates(3.942, 4.94, 3.98, 2.16, 2)
	d.crates(9.39, .443, 3.36, 2.68)
	d.crates(.652, -1.91, 4.435, 3.45, 2)
	d.crates(-5.643, -6., 3.924, 2.375)
	d.crates(3.36, -11.175, 2.54, 2.69, 2)
	d.post(SilentMark06.Kind.BOAT, -6.96, -10.482, 118)
	d.post(SilentMark06.Kind.RELAY, 11.89, 4.603, 75)
	_ramp_patrols(d)
	return d


func _ramp_patrols(d: SilentDeck06) -> void:
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(8.24, 7.51),
				Vector2(6.98, 1.9),
				Vector2(-4.82, 1.37),
				Vector2(-5.78, 7.73),
				Vector2(9.24, 8.6)
			]
		)
	)
	d.patrols.append(
		PackedVector2Array(
			[Vector2(8.73, -5.6), Vector2(-2.31, -4.62), Vector2(-2.81, .67), Vector2(6.62, .36)]
		)
	)
	d.patrols.append(
		PackedVector2Array(
			[
				Vector2(-1.34, -11.838),
				Vector2(-8.738, -9.04),
				Vector2(-8.739, -1.556),
				Vector2(-2.691, -2.956),
				Vector2(-2.663, -9.82)
			]
		)
	)
