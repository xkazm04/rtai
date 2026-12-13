class_name SoulDuelView
extends Node2D
## n39 ghosts, round 2: the soul's hold on a boss (SoulDuel), drawn on the boss. From the paid
## parry the riding soul leaves Rivet as a teal streak (CLOSE_TICKS), a chain of teal links
## closes round the boss, stays shut while his recovery clock is held, and springs open and
## fades (OPEN_TICKS) when the hold is spent or lost. No soul body stands in a duel: it would
## cover the boss, and his body is what the player reads (filmed: Tonnage hid both fighters).
## Drawn over the rigs. Teal only. View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)
const LINKS: int = 10
const CLOSE_TICKS: int = 6
const OPEN_TICKS: int = 12
const GAP_M: float = 0.45
## A boss's drawn body is wider than its hit circle: the chain goes round at least this (m).
const BODY_M: float = 1.15

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _began: int = -1
var _ended: int = -1


func _ready() -> void:
	z_index = RenderLayers.z(&"actors") + GhostFormView.Z_OVER_RIGS


func _process(_delta: float) -> void:
	var duel: SoulDuel = host.stage.pilot.ghosts.answer.duel
	var tick: int = host.stage.tick
	if duel.left > 0 and _began != duel.began:
		_began = duel.began
		_ended = -1
	elif duel.left <= 0 and _began >= 0 and _ended < 0:
		_ended = tick
	var live: bool = _began >= 0 and (_ended < 0 or tick - _ended < OPEN_TICKS)
	visible = live and _boss() != null
	if visible:
		queue_redraw()
	elif not live:
		_began = -1


## The boss's body in the running fight (null = none).
func _boss() -> Fighter:
	var f: BossFight = SoulDuel.fight_of(host.stage.pilot.ghosts)
	return f.body if f != null else null


## How far the chain stands off the body (0 = shut on him, 1 = a GAP_M wider) and how solid it
## is, `since` ticks after it began and `gone` ticks after it ended (-1 = still holding).
static func chain(since: int, gone: int) -> Vector2:
	if gone >= 0:
		var k: float = clampf(float(gone) / OPEN_TICKS, 0.0, 1.0)
		return Vector2(k * 2.0, 1.0 - k)
	return Vector2(1.0 - clampf(float(since) / CLOSE_TICKS, 0.0, 1.0), 1.0)


func _draw() -> void:
	var boss: Fighter = _boss()
	if boss == null or _began < 0:
		return
	var ppm: float = SimConst.PX_PER_M
	var tick: int = host.stage.tick
	var state: Vector2 = chain(tick - _began, tick - _ended if _ended >= 0 else -1)
	var r: float = (maxf(boss.radius_m, BODY_M) + 0.3 + GAP_M * state.x) * ppm
	var span: float = TAU / LINKS
	var turn: float = 0.0 if host.reduced_motion else tick * 0.02
	var out: float = float(tick - _began) / CLOSE_TICKS
	if out <= 1.0 and _ended < 0:  # the soul on its way from Rivet to him
		var duel: SoulDuel = host.stage.pilot.ghosts.answer.duel
		var head: Vector2 = duel.from.lerp(boss.pos, out) * ppm
		var tail: Vector2 = duel.from.lerp(boss.pos, maxf(out - 0.5, 0.0)) * ppm
		draw_line(tail, head, Color(INK, 0.5), 8.0, true)
		draw_line(tail, head, TEAL, 4.0, true)
		draw_circle(head, 5.0, Color(1.0, 1.0, 1.0, 0.9))
	for i: int in LINKS:
		var from: float = turn + span * i + span * 0.12
		var to: float = turn + span * (i + 1) - span * 0.12
		draw_arc(boss.pos * ppm, r, from, to, 6, Color(INK, 0.7 * state.y), 11.0, true)
		draw_arc(boss.pos * ppm, r, from, to, 6, Color(TEAL, state.y), 5.0, true)
