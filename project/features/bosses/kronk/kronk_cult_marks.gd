class_name KronkCultMarks
extends RefCounted
## DO NOT EDIT. Written by tools/art/cultist_parts.py with art/cultist_parts.png: where each piece
## lies on the sheet (BOX, texels) and its own pivot in it (PIVOT): a robe's hem, a boot's sole, an
## arm's shoulder, the first end of a chain. TALL: robe and boots of a standing man.
const TALL: float = 210.7
const BOX: Dictionary[StringName, Rect2] = {
	&"body_0": Rect2(4, 4, 124, 189),
	&"body_1": Rect2(132, 4, 119, 187),
	&"body_2": Rect2(255, 4, 106, 186),
	&"body_3": Rect2(365, 4, 116, 187),
	&"body_4": Rect2(485, 4, 122, 189),
	&"hook": Rect2(4, 197, 157, 65),
	&"fist": Rect2(165, 197, 133, 60),
	&"boot_front": Rect2(302, 197, 61, 63),
	&"boot_side": Rect2(367, 197, 77, 59),
	&"boot_back": Rect2(448, 197, 58, 61),
	&"heap": Rect2(510, 197, 246, 103),
	&"kneel": Rect2(4, 304, 178, 128),
	&"chain": Rect2(186, 304, 66, 38),
	&"leg": Rect2(256, 304, 32, 37),
}
const PIVOT: Dictionary[StringName, Vector2] = {
	&"body_0": Vector2(62.7, 179.8),
	&"body_1": Vector2(59.8, 177.9),
	&"body_2": Vector2(52.9, 177.9),
	&"body_3": Vector2(57.8, 177.9),
	&"body_4": Vector2(61.2, 177.9),
	&"hook": Vector2(28.9, 27.4),
	&"fist": Vector2(28.9, 26.9),
	&"boot_front": Vector2(30.9, 54.9),
	&"boot_side": Vector2(33.8, 51.4),
	&"boot_back": Vector2(29.4, 53.9),
	&"heap": Vector2(124.5, 86.2),
	&"kneel": Vector2(87.2, 114.7),
	&"chain": Vector2(3.9, 18.6),
	&"leg": Vector2(2.9, 18.6),
}
