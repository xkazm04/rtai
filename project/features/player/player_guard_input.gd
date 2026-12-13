class_name PlayerGuardInput
extends RefCounted
## Apply the stance to this tick's decoded command before the pilot moves or starts an attack.


static func prepare(pilot: StagePilot, stage: CollectCallStage, c: PlayerCommand) -> void:
	var arena: CombatArena = stage.arena
	var g: PlayerGuard = pilot.guard
	arena.guard = g
	DuelParry.arm(arena, g)
	var roll: bool = pilot.motion.can_roll() and c.was_pressed(pilot.actions, &"roll")
	var free: bool = available(pilot, arena) and not roll and not _finishes(pilot, arena, c)
	free = free and not _strikes(pilot, c)
	g.step(c.is_held(pilot.actions, &"guard"), free)
	if not g.blocks_attack():
		return
	stage.intent.fire_at = Vector2.INF
	var mask: int = (
		(1 << pilot.actions.bit(&"sprint"))
		| (1 << pilot.actions.bit(&"melee"))
		| (1 << pilot.actions.bit(&"fire"))
	)
	c.held &= ~mask
	c.pressed &= ~mask
	pilot.melee.combo.cancel()
	pilot.shock.shock.held = false
	pilot.shock.shock.charge = 0
	pilot.throw.wound = -1
	if g.up() and c.aim == Vector2.ZERO:
		c.aim = arena.rivet.facing


## Weekend lab: a melee press on a broken enemy goes straight from the guard into the finisher, and
## the guard stays down until that blow has landed.
static func _finishes(pilot: StagePilot, arena: CombatArena, c: PlayerCommand) -> bool:
	var f: StanceFinish = pilot.melee.finish
	if f == null:
		return false
	if f.playing(pilot.melee.combo):
		return pilot.melee.combo.phase() != MeleeCombo.Phase.RECOVERY
	var aim: Vector2 = c.aim if c.aim != Vector2.ZERO else arena.rivet.facing
	return _melee_press(pilot, c) and StanceFinish.pick(arena, aim) != null


## n39 (--rivet-feel): a melee press under the raised guard is a swing, not a lost input. The
## guard gives way to it and stays down while its button is only held; he blocks again on a new
## guard press (which cuts the swing short, as a guard press always did).
static func _strikes(pilot: StagePilot, c: PlayerCommand) -> bool:
	var g: PlayerGuard = pilot.guard
	var held: bool = c.is_held(pilot.actions, &"guard")
	if not held or c.was_pressed(pilot.actions, &"guard") or not RivetBeats.strikes():
		g.struck = false
	elif g.up() and _melee_press(pilot, c):
		g.struck = true
	return g.struck


static func _melee_press(pilot: StagePilot, c: PlayerCommand) -> bool:
	var press: bool = c.was_pressed(pilot.actions, &"melee")
	if pilot.wheel != null and pilot.wheel.melee_selected():
		press = press or c.was_pressed(pilot.actions, &"fire")
	return press


static func available(pilot: StagePilot, arena: CombatArena) -> bool:
	return (
		arena.rivet.alive()
		and pilot.motion.phase not in [PlayerMotion.Phase.ROLL, PlayerMotion.Phase.VAULT]
		and pilot.motion.cover.spot == null
		and (
			pilot.ghosts == null
			or (pilot.ghosts.forms.settled() and pilot.ghosts.forms.current() == GhostForms.BASE)
		)
	)
