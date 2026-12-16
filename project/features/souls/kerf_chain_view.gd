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
var _route: KerfRoute
var _lead: RelayLead = RelayLead.new()
var _stroke: RelayStroke = RelayStroke.new()
var _calm: bool = MotionPolicy.reduced()
var _corner: Vector2
var _bend: int = -1
var _idle: bool = false
var _ready_turn: bool = false
var _target: Fighter = null
var _path: PackedVector2Array = PackedVector2Array()
var _ticks: PackedInt32Array = PackedInt32Array()


func _process(_delta: float) -> void:
	var ghost: GhostDeploy = host.stage.pilot.ghosts.deploy
	var chain: KerfChain = ghost.dump.kerf.chain
	_stroke.reset()
	_route = null
	_idle = false
	_ready_turn = false
	_target = null
	if chain.relay.left > 0:
		_lead.watch(host.stage.arena, host.stage.tick)
	var kerf: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == KerfStage.GHOST
	if kerf and ghost.dump.pending() and ghost.dump.kerf.target != null:
		_target = ghost.dump.kerf.target
		if chain.relay.reserved:
			_target = ghost.dump.kerf.preview(host.stage, ghost.strike.attacks)
			_route = _lead.forecast(ghost, ghost.dump.ticks_left, _target)
		else:
			_route = KerfRoute.new()
		_route.trace(ghost, ghost.origin, _target, chain.relay.reserved)
		if chain.relay.reserved:
			_check_turn(false)
	elif chain.relay.left > 0:
		_forecast(ghost, chain.relay)
	if chain.pending():
		_stroke.wait_for(ghost, _calm)
	_remember(chain)
	visible = (
		chain.relay.left > 0
		or _path.size() >= 2
		or (_route != null and not _route.targets.is_empty())
	)
	queue_redraw()


func _remember(chain: KerfChain) -> void:
	var tick: int = host.stage.tick
	if (
		not chain.cut_ticks.is_empty()
		and tick - chain.cut_ticks[-1] <= STREAK_TICKS
		and (_ticks.is_empty() or _ticks[-1] != chain.cut_ticks[-1])
	):
		_path = chain.path.duplicate()
		_bend = chain.bent_index
		_corner = chain.route.corner
		_ticks = chain.cut_ticks.duplicate()
	if not _ticks.is_empty() and tick - _ticks[-1] > STREAK_TICKS:
		_path = PackedVector2Array()
		_ticks = PackedInt32Array()


## While Kerf is available, show a potential turn before spending the press.
func _forecast(ghost: GhostDeploy, relay: OhmRelay) -> void:
	if relay.left <= 1:
		return
	var pilot: GhostPilot = host.stage.pilot.ghosts
	if ghost.phase != GhostDeploy.Phase.IDLE or ghost.cooldowns.has(KerfStage.GHOST):
		return
	if not pilot.forms.settled() or pilot.forms.current() != GhostForms.BASE:
		return
	var c: PlayerCommand = relay.view_input
	if c == null or c.aim == Vector2.ZERO:
		return
	var reach: float = ghost.strike.attacks.deploy[KerfStage.GHOST].range_m
	if c.aim_m > 0.0:
		reach = minf(reach, c.aim_m)
	var pos: Vector2 = host.stage.arena.rivet.pos
	var cursor: Vector2 = GhostDeploySpot.clip(host.stage, pos, pos + c.aim.normalized() * reach)
	if not relay.crosses(pos, cursor):
		_stroke.miss(relay, pos, cursor)
		return
	_target = GhostDeploySpot.kerf_target(
		host.stage, cursor, c.aim.normalized(), ghost.strike.attacks
	)
	if _target == null:
		return
	var start: Vector2 = KerfDrop.windup(host.stage, pos.direction_to(_target.pos))
	var delay: int = ghost.strike.attacks.deploy[KerfStage.GHOST].charge_ticks + 1
	_route = _lead.forecast(ghost, delay, _target)
	_route.trace(ghost, start, _target, true)
	_check_turn(true)


func _check_turn(idle: bool) -> void:
	if _target == null or not _target.exposed:
		_route = null
		return
	RelaySight.trim(_route, host.stage.pilot.ghosts.deploy, _target)
	_ready_turn = RelaySight.turns(_route)
	_idle = idle and _ready_turn
	if idle and not _ready_turn:
		_route = null


## How strong the streak into victim `i` still is (1 at its cut, 0 after STREAK_TICKS).
static func streak_k(age: int) -> float:
	return clampf(1.0 - float(age) / STREAK_TICKS, 0.0, 1.0)


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	var relay: OhmRelay = host.stage.pilot.ghosts.deploy.dump.kerf.chain.relay
	if relay.left > 0:
		_contact(relay, ppm)
	if _target != null and _route != null and not _route.targets.is_empty():
		_preview(ppm)
	_stroke.draw(self)
	for i: int in range(1, _path.size()):
		var age: int = host.stage.tick - _ticks[i - 1]
		var k: float = streak_k(age)
		if k <= 0.0:
			continue
		var a: Vector2 = _path[i - 1] * ppm
		var b: Vector2 = _path[i] * ppm
		if i == _bend:
			_streak(a, _corner * ppm, k, age)
			a = _corner * ppm
		_streak(a, b, k, age)
		if i == _bend:
			RelayStroke.landed(self, a, b, age)
		if age < FLASH_TICKS:
			_slash(b, a.direction_to(b), ppm)


func _streak(a: Vector2, b: Vector2, k: float, age: int) -> void:
	draw_line(a, b, Color(KerfView.INK, 0.55 * k), 9.0 * k + 2.0, true)
	draw_line(a, b, Color(KerfView.TEAL, 0.9 * k), 5.0 * k + 1.0, true)
	if age < FLASH_TICKS:
		draw_line(a, b, Color(1, 1, 1, 0.9), 2.0, true)


func _contact(relay: OhmRelay, ppm: float) -> void:
	var p: Vector2 = relay.at * ppm
	var d: Vector2 = relay.direction * ppm
	var radius: float = SoulsN39.shipped().circuit_half_m * ppm
	var remain: float = float(relay.left) / SoulsN39.shipped().relay_ticks
	var tint: Color = KerfView.WHITE if _ready_turn else KerfView.TEAL
	draw_circle(p, radius, Color(KerfView.INK, 0.32))
	draw_arc(p, radius, 0.0, TAU, 40, Color(KerfView.INK, 0.8), 5.0, true)
	var angle: float = d.angle()
	draw_arc(p, radius, angle, angle + TAU * remain, 40, tint, 2.8, true)
	if not _ready_turn:
		KerfRedirectMark.draw_streak(self, relay.at, relay.at + relay.direction * 1.55, 1.0)
	draw_circle(p, 0.31 * ppm, KerfView.INK)
	draw_circle(p, 0.22 * ppm, tint)
	draw_circle(p, 0.1 * ppm, KerfView.INK)


func _preview(ppm: float) -> void:
	var from: Vector2 = _target.pos
	var last: Fighter = _route.targets[-1]
	if _route.before >= 0:
		var start: Vector2 = host.stage.arena.rivet.pos if _idle else from
		RelaySight.draw_turn(self, _route, _target, start, _idle)
		return
	var dir: Vector2 = host.stage.pilot.ghosts.deploy.origin.direction_to(from)
	var reach: float = (last.pos - from).dot(dir) + last.radius_m
	var a: Vector2 = (from + dir * _target.radius_m) * ppm
	var b: Vector2 = (from + dir * reach) * ppm
	draw_line(a, b, Color(KerfView.INK, 0.45), 4.0, true)
	draw_line(a, b, Color(KerfView.TEAL, PREVIEW_ALPHA), 2.0, true)
	for foe: Fighter in _route.targets:
		var half: float = (foe.radius_m + 0.12) * ppm
		KerfRedirectMark.draw_brackets(self, foe.pos * ppm, half, dir.angle(), PREVIEW_ALPHA)


## The cut itself: a short white-teal stroke across the line at the victim.
func _slash(at: Vector2, dir: Vector2, ppm: float) -> void:
	var across: Vector2 = dir.rotated(deg_to_rad(KerfView.CUT_DEG)) * SLASH_M * ppm
	draw_line(at - across, at + across, Color(KerfView.INK, 0.6), 6.0, true)
	draw_line(at - across, at + across, Color(KerfView.TEAL, 1.0), 3.5, true)
	draw_line(at - across * 0.8, at + across * 0.8, Color(1, 1, 1, 0.95), 1.5, true)
