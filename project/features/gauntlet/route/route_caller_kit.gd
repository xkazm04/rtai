class_name RouteCallerKit
extends Node2D
## What makes a caller a caller from his body alone (n43 run): while he stands at his post he
## holds a radio to his mouth where the others aim (the strike sheet's first drawing, a fist beside
## the face), and he carries the set: a pale pack on his back and a whip antenna with a pennant
## that stands over every head round him.

const FX: StringName = &"actors"
## Over every part of a rig (RivetHeldView's own step).
const OVER: int = 60
const STILL_MPS: float = 0.35
const SHOULDER_M: float = 0.98
const BACK_M: float = 0.24
const PACK_M: Vector2 = Vector2(0.56, 0.52)
const PACK_SIDE_M: float = 0.32
const WHIP_M: float = 1.75
const PENNANT_M: Vector2 = Vector2(0.52, 0.34)

var waves: RouteWaves
var arena: CombatArena
var rigs: CharacterRigs
var _held: CutRig = null


static func mount(parent: Node2D, w: RouteWaves, cast: ArenaRigs) -> RouteCallerKit:
	var out: RouteCallerKit = RouteCallerKit.new()
	out.waves = w
	out.arena = cast.stage.arena
	out.rigs = cast.rigs
	out.z_as_relative = false
	parent.add_child(out)
	return out


## The living caller of the newest wave, or null.
func caller() -> Fighter:
	var wave: RouteLiveWave = waves.newest()
	if wave == null or wave.goal.block.goal.id != RouteGoal.CALLER:
		return null
	for foe: Fighter in wave.goal.marked:
		if foe.alive() and arena.hostiles.has(foe):
			return foe
	return null


func _process(_delta: float) -> void:
	var foe: Fighter = caller()
	_hold(foe)
	if foe != null:
		var behind: bool = foe.facing.y > 0.35  # he looks our way: the pack is behind him
		z_index = RenderLayers.z(FX) + (-1 if behind else OVER)
	queue_redraw()


func _hold(foe: Fighter) -> void:
	var rig: CutRig = rigs.rig_for(foe.id) if foe != null and talking(foe) else null
	if _held != null and _held != rig:
		if is_instance_valid(_held) and RiotAttackCard.held(_held):
			_held.clips.strike_t = INF  # the clip ends itself on its next sample
		_held = null
	if rig != null and rig.clips.strike_t < 0.0:
		rig.clips.strike(rig, RiotAttackCard.HELD_S * 2.0, 0.0, 0.0, 0)
	if rig != null and RiotAttackCard.held(rig):
		_held = rig


## At his post and left alone: he talks. Rivet on him, a blow or a walk, and he does not.
func talking(foe: Fighter) -> bool:
	var orders: RouteOrders = RouteOrders.of(arena)
	if orders == null or not orders.posts.has(foe.id):
		return false
	var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
	if mind == null or arena.tick < mind.stun_until or mind.agent.vel.length() > STILL_MPS:
		return false
	return foe.pos.distance_to(arena.rivet.pos) >= RouteOrders.FIGHT_M


func _draw() -> void:
	var foe: Fighter = caller()
	if foe == null:
		return
	var ink: Color = PaletteTokens.shared().color(&"ink")
	var back: Vector2 = -foe.facing * Vector2(BACK_M, BACK_M * 0.35)
	var mid: Vector2 = foe.pos + Vector2.UP * SHOULDER_M + back
	var wide: float = lerpf(PACK_M.x, PACK_SIDE_M, absf(foe.facing.x))
	var size: Vector2 = Vector2(wide, PACK_M.y)
	var pack: Rect2 = Rect2(FoeStunView.px(mid - size * 0.5), FoeStunView.px(size))
	draw_rect(pack.grow(3.0), ink)
	draw_rect(pack, UiTheme.PAPER)
	for k: int in 3:
		var y: float = pack.position.y + pack.size.y * (0.42 + 0.18 * k)
		draw_line(Vector2(pack.position.x + 4, y), Vector2(pack.end.x - 4, y), ink, 2.0)
	_whip(pack.position + Vector2(pack.size.x * 0.5, 0.0), ink)


## The antenna bends with the wind, the pennant with it.
func _whip(foot: Vector2, ink: Color) -> void:
	var sway: float = sin(arena.tick * 0.06)
	var up: float = FoeStunView.px(Vector2(0, WHIP_M)).y
	var tip: Vector2 = foot + Vector2(5.0 * sway, -up)
	var mid: Vector2 = foot + Vector2(0.5 * sway, -up * 0.5)
	var line: PackedVector2Array = [foot, mid, tip]
	draw_polyline(line, ink, 6.0, true)
	draw_polyline(line, UiTheme.PAPER, 2.0, true)
	var flag: Vector2 = FoeStunView.px(PENNANT_M)
	var cloth: PackedVector2Array = [
		tip, tip + Vector2(flag.x, flag.y * (0.5 + 0.12 * sway)), tip + Vector2(0.0, flag.y)
	]
	draw_colored_polygon(cloth, PaletteTokens.shared().color(&"vermilion"))
	@warning_ignore("return_value_discarded")
	cloth.append(tip)
	draw_polyline(cloth, ink, 3.0, true)
