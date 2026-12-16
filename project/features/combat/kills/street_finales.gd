class_name StreetFinales
extends Node
## A short presentation pass after both possible owners have posed their parts. The arena
## emits actor_killed with the instigator immediately before the fighter's kill_landed signal.
## No authority over damage, score, sound, replay or how long a fighter stays in the scene.


class Take:
	extends RefCounted
	var cue: FinaleCue
	var owner: Node2D
	var base: Transform2D
	var serial: int = -1


var _arena: CombatArena
var _view: KillView
var _host: ArenaRigs
var _credited: int = -1
var _active: Array[Take] = []


static func attach(arena: CombatArena, view: KillView) -> StreetFinales:
	if not arena is GauntletCombat or LaunchArgs.value("--finales-n42") != "on":
		return null
	var pass_node: StreetFinales = StreetFinales.new()
	pass_node._arena = arena
	pass_node._view = view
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
	var speed: Vector2 = Vector2.ZERO
	if _arena.squad_ai != null and _arena.squad_ai.minds.has(h.id):
		speed = _arena.squad_ai.minds[h.id].agent.vel
	var cue: FinaleCue = FinaleCue.capture(event, speed, _arena.tick)
	if cue == null:
		return
	var shot: Take = Take.new()
	shot.cue = cue
	shot.serial = _view.kills.consumed.get(h.id, -1)
	if shot.serial < 0 and not cue.machine:
		return
	_host = host as ArenaRigs
	_active.append(shot)


func _process(_delta: float) -> void:
	for i: int in range(_active.size() - 1, -1, -1):
		if not _step(_active[i]):
			_active.remove_at(i)


func _step(shot: Take) -> bool:
	var cue: FinaleCue = shot.cue
	var age: int = _arena.tick - cue.at_tick
	if shot.owner == null and age <= 1:
		if shot.serial >= 0:
			shot.owner = _view._holders.get(shot.serial)
		elif _host.robots != null:
			shot.owner = _host.robots.deaths.fx_of(cue.victim)
		if shot.owner == null:
			return age == 0
		shot.base = shot.owner.transform
		shot.owner.set_meta(&"finale_variant", cue.name_of())
	if not is_instance_valid(shot.owner) or shot.owner.is_queued_for_deletion():
		return false
	var around: Transform2D = Transform2D(0.0, cue.origin)
	var pose: Transform2D = FinaleAccent.pose(cue, age)
	shot.owner.transform = around * pose * around.affine_inverse() * shot.base
	return age < FinaleAccent.SPAN
