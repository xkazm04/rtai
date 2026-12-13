class_name BossDefenceView
extends Node2D
## Ink and paper, anchored above the shoulders. The closed shield splits at contact, leaving
## the centre clear until the follow-up lands. A missed window shuts without a second flash.

const PX: float = BossView.INK_PX_PER_M
const INK: Color = BossView.INK_INK
const PAPER: Color = BossView.INK_CREAM
const BURST: int = 12
const SNAP: int = 6
const CLOSING: int = 18

var fight: BossFight
var defence: BossDefence
var camera: Callable
var _rivet: Fighter
var _seen: int = BossDefence.NEVER


static func mount(body: BossView, cam: Callable) -> void:
	if body.stance.defence == null:
		return
	var v: BossDefenceView = BossDefenceView.new()
	v.fight = body.fight
	v.defence = body.stance.defence
	v.camera = cam
	v._rivet = body.arena.rivet if body.arena != null else null
	# In print the shield must clear vehicles too. Use the same world transform as the rig.
	var layer: CanvasLayer = body.get_parent() as CanvasLayer
	if layer != null:
		v.transform = body.transform
		v.z_index = RenderLayers.z(&"fx")
		layer.add_child(v)
	else:
		v.z_index = BossParryFlash.OVER_RIGS + 1
		body.add_child(v)


## A brace stays ink even on impact. Only an earned opening splits and turns to paper.
## Snap open, then give 0.3 seconds of warning before the boss stands up.
static func opening(age: int, left: int) -> float:
	var spread: float = minf(float(age) / SNAP, float(left) / CLOSING)
	return 0.5 + 0.5 * clampf(spread, 0.0, 1.0)


static func compression(age: int) -> float:
	return 0.8 + 0.2 * clampf(float(age) / SNAP, 0.0, 1.0)


## The gap shows time left. Its spark says a swing here can reach the exposed boss.
static func lit(rivet: Fighter, boss: Fighter, committed: bool) -> bool:
	if rivet == null or not rivet.alive():
		return false
	return committed or BossFinish.in_reach(rivet, boss)


func _process(_delta: float) -> void:
	var latest: int = maxi(_earned(), defence.struck)
	if latest > _seen:
		_seen = latest
		var cam: FeelCam = camera.call()
		if cam != null:
			var dir: Vector2 = -fight.aim if latest == defence.struck else fight.aim
			@warning_ignore("return_value_discarded")
			cam.hit(&"", &"melee_heavy", dir, false, fight.now())
	queue_redraw()


func _draw() -> void:
	if fight.state in [BossFight.State.DEFEATED, BossFight.State.TRANSITION]:
		return
	var at: Vector2 = fight.body.pos * PX
	var above: Vector2 = _marker(at)
	at.y -= PX * (1.3 + fight.body.radius_m * 0.4)
	var now: int = fight.now()
	var age: int = now - _earned()
	if defence.braced:
		var since: int = now - maxi(defence.raised, defence.glanced)
		_shield(above, 0.0, compression(since))
	elif defence.riposte or age < BURST:
		var split: float = opening(age, defence.row.opening_ticks - age)
		_shield(above, split, 1.0)
		if lit(_rivet, fight.body, fight.brain.finish.active()):
			_spark(above, split * (0.42 + 0.08 * cos(age * 0.27)))
		_burst(at, age)
	elif now - defence.released < BURST:
		var left: float = 1.0 - float(now - defence.released) / BURST
		_spark(above, 0.45 * left)
	_burst(at, now - defence.struck)


## The tick the shared opening was earned. A boss who answers a perfect parry himself
## (n39 --duel-stack) is never laid open by it: no split shield, no burst, no kick from here.
func _earned() -> int:
	return BossDefence.NEVER if BossDefenceOwn.answers(defence) else defence.earned


## Keep the body tell clear. At the top of the frame move beside the shoulder, below the HUD.
func _marker(at: Vector2) -> Vector2:
	var radius: float = fight.body.radius_m
	var above: Vector2 = at + Vector2.UP * PX * (3.4 + 2.0 * radius)
	var canvas: Transform2D = get_global_transform_with_canvas()
	if (canvas * above).y >= BossBar.TOP + BossBar.BAR_H + 72.0:
		return above
	var inward: float = 1.0 if (canvas * at).x < get_viewport_rect().size.x * 0.5 else -1.0
	return at + Vector2(inward * (radius + 1.7), -radius) * PX


func _shield(at: Vector2, gap: float, height: float) -> void:
	for side: int in [-1, 1]:
		var shift: Vector2 = Vector2.RIGHT * side * PX * gap * 0.55
		var half: PackedVector2Array = PackedVector2Array()
		for p: Vector2 in [
			Vector2(0, -0.5), Vector2(0.5, -0.4), Vector2(0.4, 0.2), Vector2(0, 0.6)
		]:
			@warning_ignore("return_value_discarded")
			half.append(at + shift + Vector2(side * p.x, p.y * height) * PX)
		draw_colored_polygon(half, PAPER if gap > 0.0 else INK)
		@warning_ignore("return_value_discarded")
		half.append(half[0])
		draw_polyline(half, INK, PX * 0.16, true)
		draw_polyline(half, PAPER, PX * 0.065, true)


func _spark(at: Vector2, length: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 8:
		var reach: float = length if i % 2 == 0 else length * 0.32
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2.from_angle(i * TAU / 8.0) * PX * reach)
	draw_colored_polygon(pts, PAPER)
	@warning_ignore("return_value_discarded")
	pts.append(pts[0])
	draw_polyline(pts, INK, PX * 0.06, true)


func _burst(at: Vector2, age: int) -> void:
	if age < 0 or age >= BURST:
		return
	var left: float = 1.0 - float(age) / BURST
	var r: float = (fight.body.radius_m + 1.35 - left * 0.55) * PX
	for i: int in 8:
		var ray: Vector2 = Vector2.from_angle((i + 0.5) * TAU / 8.0)
		var a: Vector2 = at + ray * r
		var b: Vector2 = a + ray * (1.2 * PX * left)
		draw_line(a, b, INK, PX * 0.22 * left, true)
		draw_line(a, b, PAPER, PX * 0.11 * left, true)
