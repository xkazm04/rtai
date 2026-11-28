class_name MoveContacts
extends RefCounted
## All measurements use stage ticks. Signal positions preserve bodies killed or relocated by
## the end of the tick. Keep target IDs so a neighbouring victim cannot clear a whiff.

var swings: Array[Dictionary] = []
var _session: GauntletSession
var _cast: ArenaRigs
var _view: GauntletView
var _held: RivetHeldView
var _swipe: RivetSwipeView
var _prior: PlayerMelee
var _start_count: int = -1
var _tick: int = -1
var _events: Array[Dictionary] = []
var _react: HitFeel
var _current: Dictionary
var _last_span: Vector2
var _struck: Dictionary[int, bool] = {}


func bind(s: GauntletSession, cast: ArenaRigs, view: GauntletView) -> void:
	_session = s
	_cast = cast
	_view = view
	for node: Node in cast.rigs.get_parent().get_children():
		if node is RivetHeldView:
			_held = node
	for node: Node in _held.get_children():
		if node is RivetSwipeView:
			_swipe = node
	var arena: CombatArena = s.stage.arena
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_wound)
	@warning_ignore("return_value_discarded")
	ClawGraze.of(arena).grazed.connect(_graze)
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(_kill)
	@warning_ignore("return_value_discarded")
	(arena as GauntletCombat).rivet_contact.connect(_contact)


func _event(f: Fighter, kind: StringName, at: Vector2) -> void:
	var event: Dictionary = {
		"id": f.id,
		"kind": f.archetype,
		"event": kind,
		"at": MoveReading.vec(at),
		"r": f.radius_m,
		"tick": _session.stage.tick,
	}
	_events.append(event)


func _wound(f: Fighter, by: StringName) -> void:
	if by == _session.pilot.melee.weapon_id or by == MeleeLethal.BLOCK:
		_event(f, by, f.pos)


func _graze(f: Fighter, _dir: Vector2) -> void:
	_event(f, &"graze", f.pos)


func _kill(f: Fighter, by: StringName, _dir: Vector2, at: Vector2, _kind: StringName) -> void:
	if by == _session.pilot.melee.weapon_id:
		_event(f, &"kill", at)


func _contact(f: Fighter, counter: StringName) -> void:
	if counter == &"hits_melee":
		_event(f, counter, f.pos)


func _reaction(id: int, kind: StringName, _dir: Vector2, _ticks: int) -> void:
	for f: Fighter in _session.stage.arena.hostiles:
		if f.id == id and kind != &"none":
			_event(f, StringName("reaction_" + String(kind)), f.pos)
			return


func sample() -> void:
	if _react == null and _view.feel_cam != null:
		_react = _view.feel_cam.feel
		@warning_ignore("return_value_discarded")
		_react.reaction.connect(_reaction)
	if _tick == _session.stage.tick:
		return
	_tick = _session.stage.tick
	var m: PlayerMelee = _session.pilot.melee
	if m.busy() and (_prior != m or _start_count != m.starts):
		_struck.clear()
		var arena: GauntletCombat = _session.stage.arena as GauntletCombat
		_current = {
			"start": _tick,
			"weapon": m.weapon_id,
			"wave": arena.run.wave,
			"frames": [],
			"events": [],
			"land_ticks": []
		}
		swings.append(_current)
	_prior = m
	_start_count = m.starts
	_observe(m, m.combo)
	_events.clear()


func _observe(m: PlayerMelee, c: MeleeCombo) -> void:
	var rig: CutRig = _cast.rigs.rig_for(_session.stage.arena.rivet.id)
	if not _current.is_empty():
		for foe: Fighter in _session.stage.arena.hostiles:
			if m._sweep.struck.has(foe.id) and not _struck.has(foe.id):
				_struck[foe.id] = true
				# Silent direct overloads may emit neither a wound nor a kill.
				if foe.alive():
					_event(foe, &"sweep_struck", foe.pos)
		var recorded: Array = _current.events
		recorded.append_array(_events)
		if m.last_land_tick == _session.stage.arena.tick - 1:
			var lands: Array = _current.land_ticks
			lands.append([_tick, m.last_land_tick])
		if (
			rig != null
			and (m.busy() or rig.clips.strike_t >= 0.0 or MoveShape.trail_on(_swipe, _held))
		):
			_frame(rig, c)
		else:
			_current = {}


func _frame(rig: CutRig, c: MeleeCombo) -> void:
	var arena: CombatArena = _session.stage.arena
	var h: MeleeHit = c.current()
	if h != null:
		_last_span = MeleeSweep.span(c, h)
	var targets: Array[Array] = []
	var reactions: Dictionary[int, Array] = {}
	for f: Fighter in arena.hostiles:
		if f.alive() and arena.rivet.pos.distance_to(f.pos) < 8.0:
			targets.append([f.id, f.archetype, f.radius_m, MoveReading.vec(f.pos)])
			var body: CutRig = _cast.rigs.rig_for(f.id)
			if body != null and body.react != null and body.react.active():
				reactions[f.id] = [body.react.kind, body.react.t]
	var frame: Dictionary = {
		"tick": _tick,
		"rivet": MoveReading.vec(arena.rivet.pos),
		"targets": targets,
		"reactions": reactions,
		"yaw": arena.rivet.facing.angle(),
		"span": MoveReading.vec(_last_span),
		"lift": MoveReading.vec(ShotLift.up_m()),
		"combo_tick": c.tick_in,
		"active": h != null,
		"cut": h != null and MeleeSweep.cuts(h, c.tick_in),
		"layers": MoveShape.layers(rig, _swipe, _held),
	}
	var frames: Array = _current.frames
	frames.append(frame)
