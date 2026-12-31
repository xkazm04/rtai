class_name SoulPressView
extends Node2D
## n45 souls-feel: what became of a soul key that brought no soul, said on Rivet, where the player
## looks, and not only on a chip in the corner. A ring round him: with the part of the clock that
## has run in teal (he is not back yet), all ink with a padlock over it (he is not Rivet's yet), or
## an arc where Kerf's reach ends (nobody stands inside it). A press that is kept wears the marks
## of its soul until he comes. View only; a child of GhostDeployView.

enum Say { NOTHING, CLOCK, LOCKED, NOBODY, NEXT }

const SAY_TICKS: int = 30
const RING_M: float = 0.95
const MARK_M: float = 0.24
## Over Rivet's helmet (px).
const HEAD_PX: float = 84.0
const PAPER: Color = Color("e9dcc3")

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var say: Say = Say.NOTHING
var _refusals: int = -1
var _at: int = -SAY_TICKS
var _slot: int = 0
var _share: float = 0.0
var _aim: Vector2 = Vector2.RIGHT


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var tick: int = host.stage.tick
	if _refusals < 0:
		_refusals = ghost.refusals
	if ghost.refusals != _refusals:
		_refusals = ghost.refusals
		_hear(ghost, tick)
	elif ghost.early.form != &"":
		say = Say.NEXT
		_at = tick
		_slot = _key_of(ghost.early.form)
	elif say == Say.NEXT:
		say = Say.NOTHING
	visible = say != Say.NOTHING and tick - _at < SAY_TICKS
	if visible:
		queue_redraw()


func _hear(ghost: GhostDeploy, tick: int) -> void:
	_at = tick
	_slot = _key_of(ghost.refused_form)
	_aim = host.stage.arena.rivet.facing
	say = reason(ghost.last_refusal)
	_share = share(ghost, host.stage.pilot.ghosts.forms)


## The number of the soul's key, 1 to 4.
func _key_of(id: StringName) -> int:
	return host.stage.pilot.ghosts.forms.table.deploy_slots.find(id) + 1


static func reason(why: StringName) -> Say:
	match why:
		&"cooldown", &"busy":
			return Say.CLOCK
		&"locked", &"disabled":
			return Say.LOCKED
		&"no_target", &"":  # "" = Kerf set out and the foe was gone (KerfDrop.whiff)
			return Say.NOBODY
	return Say.NOTHING


## How much of the wait is over, 0 to 1. While Rivet wears a full form no soul can come at all:
## then it is the form's own time, and not the clock of a soul who may long be back.
static func share(ghost: GhostDeploy, forms: GhostForms) -> float:
	if ghost.last_refusal == &"busy" and ghost.phase != GhostDeploy.Phase.ACTIVE:
		return 1.0 - forms.powers.left_k()
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy.get(ghost.refused_form)
	var left: int = ghost.cooldowns.get(ghost.refused_form, 0)
	return back_share(left, row.cooldown_ticks) if row != null else 0.0


## The part of a soul's clock that has run, 0 to 1.
static func back_share(left: int, whole: int) -> float:
	return clampf(1.0 - float(left) / maxi(1, whole), 0.0, 1.0)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var rivet: Fighter = host.stage.arena.rivet
	var k: float = 1.0 - clampf(float(host.stage.tick - _at) / SAY_TICKS, 0.0, 1.0)
	var fade: float = minf(1.0, k * 2.0)
	var at: Vector2 = rivet.pos * ppm
	if say == Say.NOBODY:
		_reach(at, fade)
		return
	var r: float = RING_M * ppm
	draw_arc(at, r, 0.0, TAU, 40, Color(KerfView.INK, 0.6 * fade), 6.0, true)
	if say != Say.NEXT:
		draw_arc(at, r, 0.0, TAU, 40, Color(PAPER, 0.5 * fade), 2.5, true)
	if say == Say.CLOCK:
		var end: float = -PI * 0.5 + TAU * _share
		draw_arc(at, r, -PI * 0.5, end, 40, Color(KerfView.TEAL, fade), 4.0, true)
	elif say == Say.NEXT:
		draw_arc(at, r, 0.0, TAU, 40, Color(KerfView.TEAL, 0.8), 2.5, true)
	elif say == Say.LOCKED:
		_padlock(at + Vector2(0.0, -HEAD_PX), fade)
	_marks(at, r, fade)


## As many marks as the soul's key says.
func _marks(at: Vector2, r: float, fade: float) -> void:
	var col: Color = KerfView.TEAL if say != Say.LOCKED else PAPER
	for i: int in _slot:
		var dir: Vector2 = Vector2.from_angle(PI * 0.5 + (i - (_slot - 1) * 0.5) * 0.3)
		var to: Vector2 = at + dir * (r + MARK_M * SimConst.PX_PER_M)
		draw_line(at + dir * r, to, Color(KerfView.INK, 0.7 * fade), 7.0, true)
		draw_line(at + dir * r, to, Color(col, fade), 4.0, true)


## Where Kerf's reach ends, across the cone he looks for a foe in.
func _reach(at: Vector2, fade: float) -> void:
	var attacks: GhostAttacks = host.stage.pilot.ghosts.deploy.strike.attacks
	var r: float = attacks.deploy[KerfStage.GHOST].range_m * SimConst.PX_PER_M
	var half: float = deg_to_rad(attacks.num(KerfStage.GHOST, &"cone_deg"))
	var mid: float = _aim.angle()
	for i: int in 7:  # dashes: a reach, not a wall
		var a: float = mid - half + (i + 0.2) * half * 2.0 / 7.0
		var b: float = a + half * 1.2 / 7.0
		draw_arc(at, r, a, b, 6, Color(KerfView.INK, 0.6 * fade), 6.0, true)
		draw_arc(at, r, a, b, 6, Color(KerfView.TEAL, 0.9 * fade), 3.0, true)


func _padlock(at: Vector2, fade: float) -> void:
	var ink: Color = Color(KerfView.INK, fade)
	var paper: Color = Color(PAPER, fade)
	draw_arc(at + Vector2(0.0, -5.0), 7.0, PI, TAU, 14, ink, 7.0, true)
	draw_arc(at + Vector2(0.0, -5.0), 7.0, PI, TAU, 14, paper, 3.0, true)
	draw_rect(Rect2(at + Vector2(-12.0, -5.0), Vector2(24.0, 18.0)), ink)
	draw_rect(Rect2(at + Vector2(-9.5, -2.5), Vector2(19.0, 13.0)), paper)
	draw_circle(at + Vector2(0.0, 4.0), 2.5, ink)
