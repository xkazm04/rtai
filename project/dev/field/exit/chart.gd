extends RefCounted
## A short ticker for progress through both fixed forks. Flags track distance,
## with a distinct marker for each driver.
const BLACK := Color("180911")
const GOLD := Color("ffbf30")
const LIME := Color("bbfd33")
const PINK := Color("fc176c")
const CYAN := Color("43dcff")
const LEFT := Vector2(38., 758.)
const WIDTH := 222.


func draw(screen: Control, race: ExitChase04) -> void:
	var pos: Vector2 = LEFT + Vector2.RIGHT * WIDTH
	screen.draw_line(LEFT, pos, BLACK, 13., true)
	screen.draw_line(LEFT, pos, Color("713145"), 4., true)
	screen.draw_line(LEFT, _at(race.s), GOLD, 4., true)
	for at: float in [ExitRoad04.FORK, ExitRoad04.JOIN]:
		var place: Vector2 = _at(at)
		screen.draw_line(place - Vector2(0, 5), place + Vector2(0, 5), BLACK, 4., true)
	for i: int in 2:
		var point: Vector2 = _at(race.rivals.dist(i))
		var dir: int = -1 if i == 0 else 1
		screen.draw_circle(point + Vector2(0, dir * 8), 4.6, BLACK, true, -1., true)
		screen.draw_circle(
			point + Vector2(0, dir * 8), 3.2, PINK if i == 0 else CYAN, true, -1., true
		)
	var p: Vector2 = _at(race.s)
	screen.draw_colored_polygon([p + Vector2(-6, -7), p + Vector2(8, 0), p + Vector2(-6, 7)], LIME)
	screen.draw_line(pos + Vector2(0, 7), pos - Vector2(0, 23), BLACK, 4., true)
	for i: int in 4:
		for j: int in 3:
			var ink: Color = Color.WHITE if (i + j) % 2 == 0 else BLACK
			screen.draw_rect(Rect2(pos + Vector2(i * 5, j * 5 - 22), Vector2(5., 5.)), ink)


func _at(s: float) -> Vector2:
	return LEFT + Vector2.RIGHT * clampf(s / ExitRoad04.FINISH, 0., 1.) * WIDTH
