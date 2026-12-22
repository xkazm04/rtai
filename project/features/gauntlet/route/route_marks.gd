class_name RouteMarks
extends Node2D
## Marks over the heads a goal is about: a pointer in the objective ink over the caller and the
## guns, and the caller's call itself, police blue arcs, each time a group is on its way.

const HEAD_M: float = 2.25
const GUN_M: float = 2.1
## Over a caller's antenna.
const CALLER_M: float = 3.2
const CALL_TICKS: int = 50

var waves: RouteWaves
var arena: CombatArena


static func mount(parent: Node2D, w: GauntletWaves, p_arena: CombatArena) -> RouteMarks:
	if not w is RouteWaves:
		return null
	var out: RouteMarks = RouteMarks.new()
	out.waves = w as RouteWaves
	out.arena = p_arena
	parent.add_child(out)
	return out


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var wave: RouteLiveWave = waves.newest()
	if wave == null or wave.goal.state != RouteGoal.State.OPEN:
		return
	var goal: RouteGoal = wave.goal
	for foe: Fighter in goal.marked:
		if not foe.alive():
			continue
		var at: Vector2 = over(foe)
		var age: int = arena.tick - goal.last_call
		if goal.rule().id == RouteGoal.CALLER and goal.last_call >= 0 and age < CALL_TICKS:
			SquadMarksView._shout(self, at, float(age) / CALL_TICKS, SquadMarksView.SHOUT_R_N40)
		if goal.rule().id == RouteGoal.CALLER:
			at.y = FoeStunView.px(foe.pos + Vector2.UP * CALLER_M).y
		_pointer(at + Vector2(0, -8 + 3.0 * sin(arena.tick * 0.12)))


## The point over a man's or a gun's head, in this layer's px (the fight's own scale).
static func over(foe: Fighter) -> Vector2:
	return FoeStunView.px(foe.pos + Vector2.UP * (GUN_M if foe.machine else HEAD_M))


## Where `foe` stands on the screen.
func on_screen(foe: Fighter) -> Vector2:
	return get_global_transform_with_canvas() * FoeStunView.px(foe.pos)


func _pointer(tip: Vector2) -> void:
	var body: PackedVector2Array = [tip, tip + Vector2(-17, -25), tip + Vector2(17, -25)]
	draw_colored_polygon(body, PaletteTokens.shared().color(&"vermilion"))
	@warning_ignore("return_value_discarded")
	body.append(tip)
	draw_polyline(body, PaletteTokens.shared().color(&"ink"), 4.0, true)
