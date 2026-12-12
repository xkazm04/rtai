class_name KerfChainView
extends Node2D
## n39 ghosts: Kerf's chain drawn. Through the wind-up the sight line carries on past the
## locked target to the last body the chain will take, with small corner brackets on each
## (what it will hit, before it hits). After the cuts a teal streak joins every victim in the
## order they fell and fades after the ghost has gone. View only; a child of GhostDeployView.

const STREAK_TICKS: int = 26
const FLASH_TICKS: int = 6
const SLASH_M: float = 0.9
const PREVIEW_ALPHA: float = 0.75

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _planned: Array[Fighter] = []
var _target: Fighter = null
var _path: PackedVector2Array = PackedVector2Array()
var _ticks: PackedInt32Array = PackedInt32Array()


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var chain: KerfChain = ghost.dump.kerf.chain
	_planned.clear()
	_target = null
	var kerf: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == KerfStage.GHOST
	if kerf and ghost.dump.pending() and ghost.dump.kerf.target != null:
		_target = ghost.dump.kerf.target
		_planned = chain.plan(ghost, ghost.origin, _target)
	if chain.path.size() >= 2 and chain.path.size() >= _path.size():
		_path = chain.path.duplicate()
		_ticks = chain.cut_ticks.duplicate()
	if not _ticks.is_empty() and host.stage.tick - _ticks[_ticks.size() - 1] > STREAK_TICKS:
		_path = PackedVector2Array()
		_ticks = PackedInt32Array()
	visible = not _planned.is_empty() or _path.size() >= 2
	queue_redraw()


## How strong the streak into victim `i` still is (1 at its cut, 0 after STREAK_TICKS).
static func streak_k(age: int) -> float:
	return clampf(1.0 - float(age) / STREAK_TICKS, 0.0, 1.0)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	if _target != null and not _planned.is_empty():
		_preview(ppm)
	for i: int in range(1, _path.size()):
		var age: int = host.stage.tick - _ticks[i - 1]
		var k: float = streak_k(age)
		if k <= 0.0:
			continue
		var a: Vector2 = _path[i - 1] * ppm
		var b: Vector2 = _path[i] * ppm
		draw_line(a, b, Color(KerfView.INK, 0.55 * k), 9.0 * k + 2.0, true)
		draw_line(a, b, Color(KerfView.TEAL, 0.9 * k), 5.0 * k + 1.0, true)
		if age < FLASH_TICKS:
			draw_line(a, b, Color(1, 1, 1, 0.9), 2.0, true)
			_slash(b, a.direction_to(b), ppm)


func _preview(ppm: float) -> void:
	var from: Vector2 = _target.pos
	var last: Fighter = _planned[_planned.size() - 1]
	var dir: Vector2 = host.stage.pilot.ghosts.deploy.origin.direction_to(from)
	var reach: float = (last.pos - from).dot(dir) + last.radius_m
	var a: Vector2 = (from + dir * _target.radius_m) * ppm
	var b: Vector2 = (from + dir * reach) * ppm
	draw_line(a, b, Color(KerfView.INK, 0.45), 4.0, true)
	draw_line(a, b, Color(KerfView.TEAL, PREVIEW_ALPHA), 2.0, true)
	for foe: Fighter in _planned:
		var half: float = (foe.radius_m + 0.12) * ppm
		KerfRedirectMark.draw_brackets(self, foe.pos * ppm, half, dir.angle(), PREVIEW_ALPHA)


## The cut itself: a short white-teal stroke across the line at the victim.
func _slash(at: Vector2, dir: Vector2, ppm: float) -> void:
	var across: Vector2 = dir.rotated(deg_to_rad(KerfView.CUT_DEG)) * SLASH_M * ppm
	draw_line(at - across, at + across, Color(KerfView.INK, 0.6), 6.0, true)
	draw_line(at - across, at + across, Color(KerfView.TEAL, 1.0), 3.5, true)
	draw_line(at - across * 0.8, at + across * 0.8, Color(1, 1, 1, 0.95), 1.5, true)
