extends RefCounted
const Case = preload("res://dev/field/minutes/case.gd")


## Optional direct navigation keeps every existing hit target reachable with a pad.
static func next_point(c: Case, p: Vector2, direction: int) -> Vector2:
	var choices: Array[Vector2] = []
	if c.room == "office":
		for rect: Rect2 in Case.SPOTS.values():
			if not c.hit(rect.get_center()).is_empty():
				choices.append(rect.get_center())
		for i: int in c.bag.size():
			choices.append(Case.Clues.slot(i).get_center())
	else:
		for i: int in 3:
			var rect: Rect2 = Case.option(i) if c.room in ["clerk", "audit"] else Case.lever(i)
			if c.room == "playback":
				rect = Case.Clues.channel(i)
			if not c.hit(rect.get_center()).is_empty():
				choices.append(rect.get_center())
		choices.append(Case.SUBMIT.get_center())
		choices.append(Case.EXIT.get_center())
	var current: int = -1
	for i: int in choices.size():
		if c.hit(choices[i]) == c.hit(p):
			current = i
			break
	if current == -1:
		return choices[0] if direction > 0 else choices[-1]
	return choices[posmod(current + direction, choices.size())]
