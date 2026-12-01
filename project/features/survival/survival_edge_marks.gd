class_name SurvivalEdgeMarks
extends Node2D
## Screen-space bearings from Rivet. Only read minds already assigned by the squad system.

const INSET_PX: float = 10.0
const FADE_PX: float = 28.0

var arena: CombatArena
var floor_view: Node2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var screen: Rect2 = get_viewport_rect()
	var projection: Transform2D = floor_view.get_global_transform_with_canvas()
	var origin: Vector2 = projection * Ink.px(arena.rivet.pos)
	for foe: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
		if mind == null or not threatens(foe, mind.agent, arena.rivet.pos):
			continue
		var at: Vector2 = projection * Ink.px(foe.pos)
		var alpha: float = opacity(screen, at)
		if alpha > 0.0:
			var tip: Vector2 = border_point(screen, origin, at)
			_arrow(tip, origin.direction_to(at), alpha, foe.archetype == GauntletComposer.BOSS)


static func threatens(foe: Fighter, agent: EnemyAgent, rivet: Vector2) -> bool:
	if not foe.alive():
		return false
	var toward: Vector2 = foe.pos.direction_to(rivet)
	if agent.vel.dot(toward) > 0.05:
		return true
	if foe.tell_left > 0 or foe.swing_left > 0 or agent.state == EnemyAgent.State.FIRE:
		return agent.aim.dot(toward) > 0.7
	return (
		agent.sees
		and agent.state == EnemyAgent.State.ENGAGE
		and not agent.arch.weapon.melee
		and foe.facing.dot(toward) > 0.92
	)


static func opacity(screen: Rect2, at: Vector2) -> float:
	var margin: Vector2 = (at - screen.position).min(screen.end - at)
	return 1.0 - smoothstep(0.0, FADE_PX, minf(margin.x, margin.y))


static func border_point(screen: Rect2, origin: Vector2, at: Vector2) -> Vector2:
	var inside: Rect2 = screen.grow(-INSET_PX)
	var start: Vector2 = origin.clamp(inside.position, inside.end)
	var ray: Vector2 = start.direction_to(at)
	var edge: Vector2 = Vector2(
		inside.end.x if ray.x >= 0.0 else inside.position.x,
		inside.end.y if ray.y >= 0.0 else inside.position.y
	)
	var tx: float = (edge.x - start.x) / ray.x if ray.x != 0.0 else INF
	var ty: float = (edge.y - start.y) / ray.y if ray.y != 0.0 else INF
	return start + ray * minf(tx, ty) if ray != Vector2.ZERO else start


func _arrow(tip: Vector2, dir: Vector2, alpha: float, boss: bool) -> void:
	var length: float = 19.0 if boss else 13.0
	var base: Vector2 = tip - dir * length
	var wing: Vector2 = dir.orthogonal() * length * 0.57
	var points: PackedVector2Array = PackedVector2Array([base + wing, tip, base - wing])
	draw_polyline(points, Color(Ink.INK, alpha), 8.0 if boss else 6.0, true)
	draw_polyline(points, Color(Ink.VERMILION, alpha), 4.0 if boss else 2.8, true)
	if boss:
		var tail: PackedVector2Array = PackedVector2Array(
			[base + wing - dir * 8.0, tip - dir * 8.0, base - wing - dir * 8.0]
		)
		draw_polyline(tail, Color(Ink.INK, alpha), 7.0, true)
		draw_polyline(tail, Color(Ink.VERMILION, alpha), 3.0, true)
