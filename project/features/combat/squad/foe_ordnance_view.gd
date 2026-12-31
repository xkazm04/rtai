class_name FoeOrdnanceView
extends Node2D
## Draws the hostile rounds in flight and the machines that launch them.

var arena: CombatArena
var _launchers: FoeLauncherView


static func attach(parent: Node2D, fight: CombatArena) -> void:
	if fight.squad_ai == null:
		return
	var view: FoeOrdnanceView = FoeOrdnanceView.new()
	view.arena = fight
	parent.add_child(view)
	WarStompDust.attach(parent, fight)  # n45


func _process(_delta: float) -> void:
	queue_redraw()
	if _launchers != null:
		_launchers.queue_redraw()


func _draw() -> void:
	for shot: Shot in arena.shots:
		if shot is FoeRocketFlight.Round:
			var shell: FoeRocketFlight.Round = shot
			if WarStomp.on() and WarShell.is_shell(shell):  # n45: no ring, a shell and its shadow
				WarShell.fly(self, shell, arena)
				continue
			if shell.weapon == &"war_cannon" and not shell.from_rivet:
				FoeWalkerView.danger_ring(self, shell.target, shell.radius_m)
			FightAreasArt._rocket(
				self, shot, shot.vel.normalized(), shot.origin.distance_to(shot.pos), arena.tick
			)
	for h: Fighter in arena.hostiles:
		var stunned: bool = h.alive() and OhmShortCircuit.held(arena.squad_ai, h)
		if h.archetype == &"rocket_trooper" and _launchers == null:
			_mount_launchers()
		elif h.archetype == &"sentry_turret" and (h.alive() or arena.tick - h.hurt_tick < 90):
			FoeTurretView.draw_mount(self, h, _heat(h), stunned)
		elif h.archetype == &"war_machine" and h.alive():
			var mind: SquadMind = arena.squad_ai.minds.get(h.id)
			if mind != null:
				FoeWalkerView.draw_machine(self, h, mind, arena)
				if WarStomp.on():
					WarShell.smoke(self, h, mind, arena.tick)
		elif h.archetype == &"shield_robot" and h.alive():
			var mind: SquadMind = arena.squad_ai.minds.get(h.id)
			FoeShieldView.draw_plate(self, h, mind, arena.tick)
		if stunned:
			FoeStunView.arcs(self, h, arena.squad_ai.minds[h.id], arena.tick)
	MoveCarryView.paint(self, arena)
	SquadMarksView.paint(self, arena)  # n39 --squad-tactics: a fallback's and a search's mark


func _mount_launchers() -> void:
	_launchers = FoeLauncherView.new()
	_launchers.arena = arena
	# Draw under the cop's helmet and hands, including in the compressed kneel.
	_launchers.z_as_relative = false
	_launchers.z_index = RenderLayers.z(&"actors") - 1
	add_child.call_deferred(_launchers)


func _heat(h: Fighter) -> float:
	var mind: SquadMind = arena.squad_ai.minds.get(h.id)
	if mind == null or mind.turret.phase != FoeTurret.Phase.COOL:
		return 0.0
	return float(h.cooldown) / mind.agent.arch.weapon.cooldown_ticks
