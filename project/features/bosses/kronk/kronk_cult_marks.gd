class_name KronkCultMarks
extends RefCounted
## DO NOT EDIT. Written by tools/art/cultist_parts.py with art/cultist_parts.png: where each piece
## lies on the sheet (BOX, texels) and its own pivot in it (PIVOT): a robe's hem, a boot's sole, an
## arm's shoulder, the first end of a chain. TALL: robe and boots of a standing man.
const TALL: float = 301.0
const BOX: Dictionary[StringName, Rect2] = {
	&"body_0": Rect2(4, 4, 169, 262),
	&"body_1": Rect2(177, 4, 161, 259),
	&"body_2": Rect2(342, 4, 144, 258),
	&"body_3": Rect2(490, 4, 158, 259),
	&"body_4": Rect2(652, 4, 166, 261),
	&"hook": Rect2(4, 270, 216, 84),
	&"fist": Rect2(224, 270, 182, 78),
	&"boot_front": Rect2(410, 270, 79, 81),
	&"boot_side": Rect2(493, 270, 102, 76),
	&"boot_back": Rect2(599, 270, 75, 79),
	&"heap": Rect2(4, 358, 344, 139),
	&"kneel": Rect2(352, 358, 246, 175),
	&"chain": Rect2(602, 358, 86, 46),
	&"leg": Rect2(692, 358, 38, 45),
}
const PIVOT: Dictionary[StringName, Vector2] = {
	&"body_0": Vector2(85.4, 252.7),
	&"body_1": Vector2(81.2, 249.9),
	&"body_2": Vector2(71.4, 249.9),
	&"body_3": Vector2(78.4, 249.9),
	&"body_4": Vector2(83.3, 249.9),
	&"hook": Vector2(37.1, 35.0),
	&"fist": Vector2(37.1, 34.3),
	&"boot_front": Vector2(39.9, 74.2),
	&"boot_side": Vector2(44.1, 69.3),
	&"boot_back": Vector2(37.8, 72.8),
	&"heap": Vector2(173.6, 119.0),
	&"kneel": Vector2(120.4, 159.6),
	&"chain": Vector2(1.4, 22.4),
	&"leg": Vector2(0.0, 22.4),
}
