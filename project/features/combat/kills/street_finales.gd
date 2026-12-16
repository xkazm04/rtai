class_name StreetFinales
extends Node
## A short presentation pass after both possible owners have posed their parts. The arena
## emits actor_killed with the instigator immediately before the fighter's kill_landed signal.
## No authority over damage, score, sound, replay or how long a fighter stays in the scene.


class Take:
	extends RefCounted
	var cue: FinaleCue
	var owner: Node2D
	var body: FinaleBody
	var serial: int = -1
	var settled: bool


var _arena: CombatArena
var _screen: Node
var _street: GauntletStreet
var _view: KillView
var _host: ArenaRigs
var _credited: int = -1
var _active: Array[Take] = []


static func attach(stage: ArenaStage, view: KillView, screen: Node) -> StreetFinales:
	var arena: CombatArena = stage.arena
	if not arena is GauntletCombat or LaunchArgs.value("--finales-n42") != "on":
		return null
	FinaleRegistration.warm()
	var pass_node: StreetFinales = StreetFinales.new()
	for hook: ArenaHook in stage.hooks:
		if hook is GauntletStreet:
			pass_node._street = hook
			break
	pass_node._arena = arena
	pass_node._view = view
	pass_node._screen = screen
	pass_node.process_priority = 4
	view.add_child(pass_node)
	@warning_ignore("return_value_discarded")
	arena._events.actor_killed.connect(pass_node._credit)
	return pass_node


func _credit(killer_id: int, id: int, _kind: StringName) -> void:
	_credited = id if killer_id == _arena.rivet.id else -1


func offer(h: Fighter, event: KillEvent, host: RigHost) -> void:
	if _credited != h.id or h.kind != Fighter.Kind.GUARD or h.brain_owned:
		return
	if not GauntletCombat.regular_wave(_arena) or _view.reduced_motion or not host is ArenaRigs:
		return
	if ViewMode.shared().art not in ["p55", "p70"]:
		return
	var speed: Vector2 = Vector2.ZERO
	if _arena.squad_ai != null and _arena.squad_ai.minds.has(h.id):
		speed = _arena.squad_ai.minds[h.id].agent.vel
	var cue: FinaleCue = FinaleCue.capture(event, speed, _arena.tick)
	if cue == null or (cue.machine and not RobotDeathType.on()):
		return
	var shot: Take = Take.new()
	shot.cue = cue
	shot.serial = _view.kills.consumed.get(h.id, -1)
	if shot.serial < 0 and not cue.machine:
		return
	_host = host as ArenaRigs
	var rig: CutRig = RobotShutdownFx.rig_for(_host, cue.victim)
	shot.body = FinaleBody.snapshot(
		_card(_host, rig, cue.victim),
		cue,
		_street.rest if _street != null else null,
		_view.kills.table
	)
	if shot.body != null:
		add_child(shot.body)
		_active.append(shot)


func _process(_delta: float) -> void:
	for i: int in range(_active.size() - 1, -1, -1):
		if not _step(_active[i]):
			_active.remove_at(i)


func _step(shot: Take) -> bool:
	var cue: FinaleCue = shot.cue
	var age: int = _arena.tick - cue.at_tick
	if not is_instance_valid(shot.body):
		return false
	if shot.body.get_parent() == self:
		if shot.serial >= 0:
			shot.owner = _view._holders.get(shot.serial)
		elif _host.robots != null:
			shot.owner = _host.robots.deaths.fx_of(cue.victim)
		if not is_instance_valid(shot.owner) or shot.owner.is_queued_for_deletion():
			if age == 0:
				return true
			shot.body.queue_free()
			return false
		shot.owner.set_meta(&"finale_variant", cue.name_of())
		shot.body.mount(shot.owner)
		_clear_damage_number(shot)
		if shot.serial >= 0:
			_replace_parts(shot)
	if not is_instance_valid(shot.owner) or shot.owner.is_queued_for_deletion():
		return false
	var sink: float = _view.body_sink(shot.serial) if shot.serial >= 0 else 1.0
	if not shot.settled:
		shot.body.step(FinaleMotion.sample(cue, age), age, sink)
		if age >= FinaleMotion.SPAN:
			shot.settled = true
	else:
		shot.body.scale = Vector2.ONE * sink
	return age < FinaleMotion.SPAN or (shot.serial >= 0 and _view.wreck_clock != null)


func _replace_parts(shot: Take) -> void:
	var serial: int = shot.serial
	_view.styles.forget(serial)
	_view._clocked[serial] = true
	_view._dry[serial] = true
	for item: Variant in _view._groups[serial]:
		var part: Node2D = item
		if part != null:
			part.queue_free()
	_view._groups[serial] = []
	var ground: KillGround = _view._grounds.get(serial)
	if ground != null:
		ground.position = shot.body.ground - ground.mark.at * _view.ppm


static func _card(host: ArenaRigs, rig: CutRig, id: int) -> Sprite2D:
	var c: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if c == null and rig != null:
		c = rig.head_card
	c = _shown(c)
	if c == null and host._cast != null:
		c = _shown(host._cast.card_for(id))
	if c == null and host.wave_cards != null:
		c = _shown(host.wave_cards.card_for(id))
	return c


static func _shown(c: Sprite2D) -> Sprite2D:
	if not is_instance_valid(c):
		return null
	if c.has_meta(SquadCarPose.CELL):
		var brace: Sprite2D = c.get_meta(SquadCarPose.CELL)
		if is_instance_valid(brace) and brace.is_visible_in_tree() and brace.texture != null:
			return brace
	return c if c.is_visible_in_tree() and c.texture != null else null


func _clear_damage_number(shot: Take) -> void:
	var hud: CombatOverlays = (
		_screen.get_node_or_null(NodePath(String(CombatOverlays.NODE_NAME))) as CombatOverlays
	)
	if hud == null or not hud.numbers.visible:
		return
	var digits: DamageNumbers = hud.numbers
	for n: DamageNumberFeed.Number in digits.feed.live:
		if n.victim_id != shot.cue.victim or not n.kill:
			continue
		FinaleMarks.lift_number(digits, n, _arena)
