class_name RouteFigures
extends RefCounted
## The foes as they stand on a route card: one cell of each kind's own walk sheet, cut to its ink.
## Read once per kind, while the choice screen holds the world.

const VIEW: String = "res://features/characters/art/view/p70/"
## kind -> sheet, rows in the sheet, the row of the standing pose.
const SHEETS: Dictionary[StringName, Array] = {
	&"patrol_cop": ["cop_patrol_armed_walk.png", 4, 1],
	&"riot_cop": ["cop_riot_armed_walk.png", 4, 1],
	&"swat": ["swat_armed_walk.png", 4, 1],
	&"contractor": ["contractor_armed_walk.png", 4, 1],
	&"rocket_trooper": ["rocket_trooper_armed_walk.png", 4, 1],
	&"robot_thug": ["robot_thug_armed_walk.png", 4, 1],
	&"robot_gunner": ["robot_gunner_armed_walk.png", 4, 1],
	&"shield_robot": ["shield_robot_armed_walk.png", 4, 1],
	&"sentry_turret": ["sentry_turret_attack.png", 4, 0],
	&"war_machine": ["war_machine_armed_walk.png", 4, 1],
}
const NEW_FOE_ROWS: int = 8
## Turned a little to the side: the second of the five facings.
const FACE: int = 1

static var _cut: Dictionary[StringName, Texture2D] = {}


static func of(kind: StringName) -> Texture2D:
	if _cut.has(kind):
		return _cut[kind]
	var out: Texture2D = null
	if SHEETS.has(kind):
		var row: Array = SHEETS[kind]
		var file: String = row[0]
		var rows: int = row[1]
		var at: int = row[2]
		out = _figure(VIEW + file, rows, at)
	elif NewFoes.is_kind(kind):
		out = _figure(NewFoeCard.ART % kind, NEW_FOE_ROWS, 0)
	_cut[kind] = out
	return out


static func _figure(path: String, rows: int, row: int) -> Texture2D:
	var sheet: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	if sheet == null:
		return null
	var cell: Vector2i = Vector2i(sheet.get_size()) / Vector2i(RigHeadCard.FRAMES, rows)
	var image: Image = sheet.get_image()
	if image.is_compressed() and image.decompress() != OK:
		return null
	var part: Image = image.get_region(Rect2i(Vector2i(FACE, row) * cell, cell))
	return ImageTexture.create_from_image(part.get_region(part.get_used_rect()))


## The kinds of `roster`, the biggest groups first, at most `most` of them.
static func line_up(roster: Array[StringName], most: int) -> Array[StringName]:
	var kinds: Array[StringName] = []
	for id: StringName in roster:
		if not kinds.has(id):
			kinds.append(id)
	kinds.sort_custom(
		func(a: StringName, b: StringName) -> bool: return roster.count(a) > roster.count(b)
	)
	return kinds.slice(0, most)
