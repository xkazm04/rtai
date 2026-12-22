class_name RouteGoalHud
extends Control
## The block's goal over the fight: its sign, its name and what is left of it, on one paper slip
## at the top of the screen. It comes in large as the wave starts and settles small; the moment
## the goal is met or missed it says so. An arrow at the edge points at a caller or a gun that is
## out of the picture.

const INK: Color = HudArt.INK
const TOP: float = 18.0
const PLATE: float = 68.0
const LINE: float = 38.0
const TITLE_PX: int = 24
const SMALL_PX: int = 20
const EDGE: float = 46.0
const SAY_TICKS: int = 130

var waves: RouteWaves
var arena: CombatArena
var marks: RouteMarks  # knows the fight's camera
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
	if not under_boss_bar(waves, goal):
		_plate(wave, goal)
	if goal.state == RouteGoal.State.OPEN:
		for foe: Fighter in goal.marked:
			if foe.alive():
				_point(marks.on_screen(foe))


## A real boss (--gauntlet-boss) hangs his own bar where the slip would be: it says enough.
static func under_boss_bar(w: RouteWaves, goal: RouteGoal) -> bool:
	return goal.block.boss and w.bosses != null


## Large with the goal's name while the wave comes in and when it is met or missed; in between only
## the sign and what is left.
func _plate(wave: RouteLiveWave, goal: RouteGoal) -> void:
	var tall: float = _call_out(wave)
	var late: bool = goal.state == RouteGoal.State.LATE
	var ink: Color = UiTheme.PAPER if late else INK
	var words: String = status(wave, arena.tick)
	var key: String = "BOSS" if goal.block.boss else String(goal.rule().id).to_upper()
	var title: String = tr("ROUTE__GOAL__%s" % key)
	var small: float = 64.0 + _width(words, SMALL_PX)
	var wide: float = maxf(small, 82.0 + _width(title, TITLE_PX))
	var box: Vector2 = Vector2(lerpf(small, wide, tall), lerpf(LINE, PLATE, tall))
	draw_set_transform(Vector2(size.x * 0.5, TOP), 0.0, Vector2.ONE * (1.0 + 0.22 * tall))
	var plate: Rect2 = Rect2(Vector2(-box.x * 0.5, 0), box)
	draw_rect(plate.grow(3.0), INK)
	draw_rect(plate, INK if late else UiTheme.PAPER)
	var sign_id: StringName = RouteBlock.BOSS if goal.block.boss else goal.rule().id
	RouteGlyph.goal(
		self, sign_id, plate.position + Vector2(27, box.y * 0.5), 13.0 + 4.0 * tall, ink
	)
	if tall > 0.5:
		_say(plate.position + Vector2(56, 29), title, TITLE_PX, ink)
	_say(plate.position + Vector2(50 + 6 * tall, box.y - 12), words, SMALL_PX, ink)
	var share: float = _share(wave, goal)
	if share >= 0.0 and goal.state == RouteGoal.State.OPEN:
		var bar: Vector2 = Vector2(box.x * share, 5)
		draw_rect(
			Rect2(plate.position + Vector2(0, box.y - 5), bar),
			PaletteTokens.shared().color(&"vermilion")
		)
	draw_set_transform(Vector2.ZERO)


## 1 while the slip calls out (the wave's start, the goal met or missed), then down to 0.
func _call_out(wave: RouteLiveWave) -> float:
	var since: int = mini(arena.tick - wave.start_tick, arena.tick - _said_tick)
	return 1.0 - smoothstep(SAY_TICKS - 20, SAY_TICKS, since)


func _width(words: String, px: int) -> float:
	return ThemeDB.fallback_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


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
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)


## The arrow on the edge of the picture toward a mark that stands outside it.
func _point(at: Vector2) -> void:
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
