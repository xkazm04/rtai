class_name RouteGoalHud
extends Control
## The block's goal over the fight: its sign, its name and what is left of it, on one paper slip
## at the top of the screen. It comes in large as the wave starts and settles small; the moment
## the goal is met or missed it says so. An arrow at the edge points at a caller or a gun that is
## out of the picture.

const INK: Color = HudArt.INK
const TOP: float = 18.0
const PLATE: Vector2 = Vector2(392, 62)
const EDGE: float = 46.0
const GROW_TICKS: int = 100
const SAY_TICKS: int = 90

var waves: RouteWaves
var arena: CombatArena
var _said_tick: int = -10000
var _seen: RouteGoal = null
var _state: RouteGoal.State = RouteGoal.State.OPEN


static func mount(hud: CanvasLayer, w: GauntletWaves, p_arena: CombatArena) -> RouteGoalHud:
	if not w is RouteWaves:
		return null
	var out: RouteGoalHud = RouteGoalHud.new()
	out.waves = w as RouteWaves
	out.arena = p_arena
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(out)
	return out


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var wave: RouteLiveWave = waves.newest()
	if wave == null or waves.choosing():
		return
	var goal: RouteGoal = wave.goal
	if goal != _seen:
		_seen = goal
		_state = goal.state
		_said_tick = -10000
	if goal.state != _state:
		_state = goal.state
		_said_tick = arena.tick
	_plate(wave, goal)
	if goal.state == RouteGoal.State.OPEN:
		for foe: Fighter in goal.marked:
			if foe.alive():
				_point(foe.pos)


func _plate(wave: RouteLiveWave, goal: RouteGoal) -> void:
	var age: int = arena.tick - wave.start_tick
	var said: int = arena.tick - _said_tick
	var k: float = 1.0
	if age < GROW_TICKS:
		k = 1.0 + 0.3 * smoothstep(GROW_TICKS, GROW_TICKS - 24, age)
	elif said < SAY_TICKS:
		k = 1.0 + 0.22 * smoothstep(SAY_TICKS, SAY_TICKS - 24, said)
	draw_set_transform(Vector2(size.x * 0.5, TOP), 0.0, Vector2.ONE * k)
	var plate: Rect2 = Rect2(Vector2(-PLATE.x * 0.5, 0), PLATE)
	var met: bool = goal.state == RouteGoal.State.MET
	var paper: Color = INK if goal.state == RouteGoal.State.LATE else UiTheme.PAPER
	var ink: Color = UiTheme.PAPER if goal.state == RouteGoal.State.LATE else INK
	draw_rect(plate.grow(3.0), INK)
	draw_rect(plate, paper)
	var sign_id: StringName = RouteBlock.BOSS if goal.block.boss else goal.rule().id
	RouteGlyph.goal(self, sign_id, plate.position + Vector2(33, 31), 17.0, ink)
	var left: float = plate.position.x + 64.0
	var name_key: String = "BOSS" if goal.block.boss else String(goal.rule().id).to_upper()
	_say(Vector2(left, 27), tr("ROUTE__GOAL__%s" % name_key), 23, ink)
	_say(Vector2(left, 50), status(wave, arena.tick), 19, ink)
	var share: float = _share(wave, goal)
	if share >= 0.0 and not met:
		var bar: Rect2 = Rect2(
			plate.position + Vector2(0, PLATE.y - 6), Vector2(PLATE.x * share, 6)
		)
		draw_rect(bar, PaletteTokens.shared().color(&"vermilion"))
	draw_set_transform(Vector2.ZERO)


## What is left of the goal, in words.
static func status(wave: RouteLiveWave, tick: int) -> String:
	var goal: RouteGoal = wave.goal
	var left: int = RouteGoal.standing(wave) + wave.remaining()
	var seconds: int = ceili(goal.seconds_left(wave, tick))
	if goal.state == RouteGoal.State.MET:
		return TranslationServer.translate("ROUTE__HUD__MET")
	if goal.state == RouteGoal.State.LATE:
		return TranslationServer.translate("ROUTE__HUD__LATE")
	var key: String = String(goal.rule().id).to_upper()
	if goal.rule().id == RouteGoal.GUNS:
		left = goal.marks_left()
	elif goal.rule().id == RouteGoal.CALLER and goal.marked.is_empty():
		key = "CALLER_DUE"
	return TranslationServer.translate("ROUTE__HUD__%s" % key).format(
		{"left": left, "seconds": seconds}
	)


## How much of a timed goal is left (-1: no clock).
func _share(wave: RouteLiveWave, goal: RouteGoal) -> float:
	var left: float = goal.seconds_left(wave, arena.tick)
	return left / goal.rule().seconds if left >= 0.0 else -1.0


func _say(at: Vector2, words: String, px: int, ink: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, PLATE.x - 72, px, ink)


## The arrow on the edge of the picture toward a mark that stands outside it.
func _point(at_m: Vector2) -> void:
	var at: Vector2 = get_viewport().get_canvas_transform() * (at_m * SimConst.PX_PER_M)
	var frame: Rect2 = Rect2(Vector2.ZERO, size).grow(-EDGE)
	frame = frame.grow_side(SIDE_TOP, -70.0)
	if frame.has_point(at):
		return
	var edge: Vector2 = at.clamp(frame.position, frame.end)
	var dir: Vector2 = (at - edge).normalized()
	var side: Vector2 = dir.orthogonal()
	var nudge: float = 5.0 * sin(arena.tick * 0.14)
	var tip: Vector2 = edge + dir * (20.0 + nudge)
	var head: PackedVector2Array = [tip, tip - dir * 30 + side * 19, tip - dir * 30 - side * 19]
	draw_colored_polygon(head, PaletteTokens.shared().color(&"vermilion"))
	@warning_ignore("return_value_discarded")
	head.append(tip)
	draw_polyline(head, INK, 4.0, true)
