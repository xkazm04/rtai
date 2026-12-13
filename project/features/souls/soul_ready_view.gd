class_name SoulReadyView
extends Node2D
## n39 ghosts: a soul coming back is seen on Rivet, not only on its HUD chip. On the tick a
## soul's drop cooldown ends a teal ring opens out from him (the paid defence's ring closes in:
## in = the souls took it, out = one is back), with one short tick mark per slot of the soul
## that returned, so two returning together read as two. View only; a child of GhostDeployView.
## Round 4 (the impact lane's ask, approved): a soul brought back by a paid defence's refund opens
## no ring; that tick keeps one teal ring, the paid one closing in ("the souls paid").

const RING_TICKS: int = 22
const RING_TO_M: float = 1.5
const MARK_M: float = 0.28

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _cooling: Dictionary[StringName, bool] = {}
var _back_tick: int = -1
var _slots: PackedInt32Array = PackedInt32Array()
var _seen: int = -1


func _process(_delta: float) -> void:
	var tick: int = host.stage.tick
	if tick != _seen:
		var refund: bool = by_refund(host.stage.pilot.ghosts.answer.paid_tick, _seen, tick)
		_seen = tick
		_watch(host.stage.pilot.ghosts.deploy.cooldowns, tick, refund)
	visible = _back_tick >= 0 and ring_k(tick - _back_tick) > 0.0
	if visible:
		queue_redraw()


## 1 on the tick a soul came back, 0 after RING_TICKS.
static func ring_k(age: int) -> float:
	return clampf(1.0 - float(age) / RING_TICKS, 0.0, 1.0) if age >= 0 else 0.0


## True when a paid defence (its refund) fell in the ticks since the last look (seen, tick].
static func by_refund(paid_tick: int, seen: int, tick: int) -> bool:
	return paid_tick >= 0 and paid_tick > seen and paid_tick <= tick


## The slots (0-3, GhostAttacks.GHOSTS order) whose cooldown ended since the last look.
static func returned(
	was: Dictionary[StringName, bool], cooldowns: Dictionary[StringName, int]
) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for i: int in GhostAttacks.GHOSTS.size():
		var id: StringName = GhostAttacks.GHOSTS[i]
		if was.has(id) and not cooldowns.has(id):
			@warning_ignore("return_value_discarded")
			out.append(i)
	return out


func _watch(cooldowns: Dictionary[StringName, int], tick: int, refund: bool) -> void:
	var back: PackedInt32Array = returned(_cooling, cooldowns)
	if not back.is_empty() and not refund:
		_back_tick = tick
		_slots = back
	_cooling.clear()
	for id: StringName in cooldowns:
		_cooling[id] = true


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var rivet: Fighter = host.stage.arena.rivet
	var k: float = ring_k(host.stage.tick - _back_tick)
	var at: Vector2 = rivet.pos * ppm
	var radius: float = lerpf(RING_TO_M, rivet.radius_m + 0.1, k * k) * ppm
	draw_arc(at, radius, 0.0, TAU, 40, Color(KerfView.INK, 0.45 * k), 6.0, true)
	draw_arc(at, radius, 0.0, TAU, 40, Color(KerfView.TEAL, 0.9 * k), 3.0, true)
	for slot: int in _slots:
		var dir: Vector2 = Vector2.from_angle(-PI * 0.5 + (slot - 1.5) * 0.5)
		var from: Vector2 = at + dir * radius
		var to: Vector2 = at + dir * (radius + MARK_M * ppm)
		draw_line(from, to, Color(KerfView.INK, 0.6 * k), 7.0, true)
		draw_line(from, to, Color(KerfView.TEAL, k), 4.0, true)
