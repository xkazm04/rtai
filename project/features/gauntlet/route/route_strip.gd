class_name RouteStrip
extends Control
## The act on one strip of paper: a column per wave, a row per lane, the boss at the end. The
## road walked so far is inked thick, the blocks in reach stand on paper, the rest wait in grey,
## so the player plans further than the next door.

const SIZE: Vector2 = Vector2(940, 178)
const INK: Color = HudArt.INK
const NODE: float = 19.0
const BOSS: float = 27.0
const LEFT: float = 92.0
const RIGHT: float = 70.0

var map: RouteMap
var ways: Array[RouteBlock] = []
var walked: Array[Dictionary] = []
## The block Rivet stands in.
var here: RouteBlock
## The way under the player's hand (-1: none), drawn as the road he would take.
var aimed: int = -1:
	set(index):
		aimed = index
		queue_redraw()


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func at(block: RouteBlock) -> Vector2:
	var col: int = block.wave - map.first_wave(map.act_of(block.wave))
	var span: float = size.x - LEFT - RIGHT
	var x: float = LEFT + span * col / (map.length() - 1)
	return Vector2(x, lane_y(block))


func lane_y(block: RouteBlock) -> float:
	if map.column(block.wave).size() == 1:
		return size.y * 0.5
	return size.y * (0.2 + 0.3 * block.lane)


func _draw() -> void:
	if map == null or ways.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), UiTheme.PAPER)
	draw_rect(Rect2(Vector2(4, 4), size - Vector2(8, 8)), Color(INK, 0.5), false, 1.5)
	var act: int = map.act_of(ways[0].wave)
	var first: int = map.first_wave(act)
	var taken: Array[RouteBlock] = _taken(act)
	for wave: int in range(first, first + map.length() - 1):
		for from: RouteBlock in map.column(wave):
			var lane: int = -1 if map.column(wave).size() == 1 else from.lane
			for to: RouteBlock in map.reach(wave + 1, lane):
				_road(from, to, taken)
	_start(act)
	for wave: int in range(first, first + map.length()):
		for block: RouteBlock in map.column(wave):
			_node(block, taken)


func _taken(act: int) -> Array[RouteBlock]:
	var out: Array[RouteBlock] = []
	if act == 0:
		out.append(map.column(1)[0])
	for row: Dictionary in walked:
		var wave: int = row["wave"]
		var lane: int = row["lane"]
		if map.act_of(wave) != act:
			continue
		for block: RouteBlock in map.column(wave):
			if block.lane == lane:
				out.append(block)
	return out


## Coming out of the act before, every lane is open: three roads from the paper's edge.
func _start(act: int) -> void:
	if map.act_of(here.wave) == act:
		return
	for i: int in ways.size():
		var from: Vector2 = Vector2(16, size.y * 0.5)
		var ink: float = 6.0 if i == aimed else 2.5
		draw_line(from, at(ways[i]), INK, ink, true)


func _road(from: RouteBlock, to: RouteBlock, taken: Array[RouteBlock]) -> void:
	var a: Vector2 = at(from)
	var b: Vector2 = at(to)
	if taken.has(from) and taken.has(to):
		draw_line(a, b, INK, 6.0, true)
	elif from.wave == here.wave and from.lane == here.lane and ways.has(to):
		draw_line(a, b, INK, 6.0 if ways.find(to) == aimed else 2.5, true)
	elif aimed >= 0 and ways[aimed] == from:  # where that road can lead after it
		draw_dashed_line(a, b, INK, 2.5, 7.0)
	elif from.wave > here.wave:
		draw_dashed_line(a, b, Color(INK, 0.4), 1.5, 7.0)
	else:
		draw_line(a, b, Color(INK, 0.16), 1.5, true)


func _node(block: RouteBlock, taken: Array[RouteBlock]) -> void:
	var p: Vector2 = at(block)
	var r: float = BOSS if block.boss else NODE
	var walked_on: bool = taken.has(block)
	var open: bool = ways.has(block)
	var past: bool = block.wave <= here.wave and not walked_on
	var ink: Color = Color(INK, 0.3) if past else INK
	draw_circle(p, r + 3.0, UiTheme.PAPER, true, -1.0, true)
	if walked_on:
		if block.wave == here.wave:  # Rivet stands here: his collar round the block
			draw_circle(p, r + 8.0, INK, true, -1.0, true)
			draw_circle(p, r + 6.0, PaletteTokens.shared().color(&"vermilion"), true, -1.0, true)
		draw_circle(p, r, INK, true, -1.0, true)
		ink = UiTheme.PAPER
	else:
		draw_arc(p, r, 0.0, TAU, 40, ink, 3.5 if open else 1.5, true)
	if open and ways.find(block) == aimed:
		draw_arc(p, r + 6.0, 0.0, TAU, 40, INK, 3.0, true)
	RouteGlyph.goal(self, RouteBlock.BOSS if block.boss else block.goal.id, p, r * 0.56, ink)
	if open:
		var digit: String = tr("GAUNTLET__SLOT").format({"slot": ways.find(block) + 1})
		# The card's own key: solid, so no line and no ring runs through the number.
		var key: Rect2 = Rect2(p + Vector2(r + 9, -11), Vector2(20, 22))
		draw_rect(key.grow(2.0), UiTheme.PAPER)
		draw_rect(key, INK)
		draw_string(
			ThemeDB.fallback_font,
			key.position + Vector2(0, 17),
			digit,
			HORIZONTAL_ALIGNMENT_CENTER,
			key.size.x,
			17,
			Color.WHITE
		)
