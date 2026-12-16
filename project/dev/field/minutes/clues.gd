extends RefCounted

const Evidence = preload("res://dev/field/evidence.gd")


static func trace(dossier: Evidence, id: String) -> void:
	match id:
		"hand":
			dossier.record(&"wrist")
		"stub":
			dossier.record(&"receipt")
		"board":
			dossier.record(&"order")


## Room clues are found in any order. Geometric controls are shared with the pilot.
static func channel(i: int) -> Rect2:
	return Rect2(737 + i * 165, 494, 144, 76)


static func guide(awake: bool, bag: Array[String], heard: bool, corrected: bool) -> String:
	if not awake:
		return "hint_bell"
	if "key" not in bag:
		return "hint_key"
	for item: String in ["stub", "tape", "wire", "gear"]:
		if item not in bag:
			return "hint_" + item
	if not heard:
		return "hint_drawer"
	return "hint_clerk" if corrected else "hint_clock"


static func hit(p: Vector2, c: String) -> String:
	for i: int in 3:
		if c == "playback" and channel(i).has_point(p):
			return str(i)
	return ""


static func slot(i: int) -> Rect2:
	return Rect2(227 + i * 198, 911, 182, 116)


static func hotspot(p: Vector2, bag: Array[String], spots: Dictionary[String,Rect2]) -> String:
	for i: int in bag.size():
		if slot(i).has_point(p):
			return bag[i]
	for id: String in spots:
		if id in bag and id in ["gear", "stub"]:
			continue
		if spots[id].has_point(p):
			return id
	return ""
