extends RefCounted
## Show the actual branch below each marker. The two pins can be closer
## together than a single pixel, so use separate stems to keep both visible.
const BLACK := Color("160916")
const GOLD := Color("ffbf30")
const LIME := Color("bbfd33")
const PINK := Color("fc176c")
const CYAN := Color("43dcff")
const LEFT := Vector2(94., 751.)
const WIDTH := 167.
const LIFT := 6.4


func draw(screen: Control, race: ExitChase04, label: Font) -> void:
	var ratio: float = clampf(race.s / ExitRoad04.FINISH, .0, 1.)
	var pct := "%d%%" % floori(100. * ratio)
	screen.draw_string(label, Vector2(37., 757.), pct, HORIZONTAL_ALIGNMENT_CENTER, 55., 17, GOLD)
	var here := _at(race.s, race.route)
	_route(screen, race, here)
	for i: int in 2:
		_pin(screen, race, i)
	var mark: PackedVector2Array = [
		here + Vector2(-6, -7), here + Vector2(7, 0), here + Vector2(-6, 7)
	]
	screen.draw_colored_polygon(mark, LIME)
	@warning_ignore("return_value_discarded")
	mark.append(mark[0])
	screen.draw_polyline(mark, BLACK, 1.8, true)


func _route(screen: Control, race: ExitChase04, here: Vector2) -> void:
	var split := _at(ExitRoad04.FORK)
	var merge := _at(ExitRoad04.JOIN)
	var right := _at(ExitRoad04.FINISH)
	var old := Color("8c596b")
	screen.draw_line(LEFT, split, old, 3., true)
	screen.draw_line(merge, right, old, 3., true)
	screen.draw_line(LEFT, Vector2(minf(here.x, split.x), LEFT.y), GOLD, 3., true)
	var selected: int = race.route
	if race.s >= ExitRoad04.JOIN:
		selected = 1 if race.bridge == &"sidings" else -1
	for i: int in [-1, 1]:
		var color: Color = GOLD if selected == i else old
		var d := Vector2(6., LIFT * i)
		var fork: PackedVector2Array = [split, split + d, merge + d - Vector2(12., 0.), merge]
		screen.draw_polyline(fork, color, 2.3, true)
	if here.x > merge.x:
		screen.draw_line(merge, here, GOLD, 3., true)


func _pin(screen: Control, race: ExitChase04, i: int) -> void:
	var branch: int = race.rivals.route(i)
	var end := _at(race.rivals.dist(i), branch)
	var dir: int = -1 if i == 0 else 1
	var other: int = race.rivals.route(1 - i)
	if branch != other:
		dir = branch if branch else -other
	var p := Vector2(end.x, LEFT.y + dir * (13.7 if branch else 11.6))
	var tint := PINK if i == 0 else CYAN
	screen.draw_line(p, end + Vector2(0, dir * 2), tint, 1.5, true)
	screen.draw_circle(p, 5., BLACK, true, -1., true)
	screen.draw_circle(p, 3.8, tint, true, -1., true)


func _at(s: float, branch: int = 0) -> Vector2:
	var p := LEFT + Vector2.RIGHT * WIDTH * clampf(s / ExitRoad04.FINISH, 0., 1.)
	var near: float = minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s)
	p.y += LIFT * branch * clampf(near * WIDTH / (6. * ExitRoad04.FINISH), 0., 1.)
	return p
