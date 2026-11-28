extends "res://dev/foes_n33/kind_probe.gd"
## Observe the ordinary average-bot run after each simulation tick.

var living: int = 0
var placed: int = 0
var screened: Dictionary[int, bool] = {}
var placement_by_wave: Dictionary[int, int] = {}
var spans: Dictionary[int, Array] = {}  # first tick, last tick, first wave, screened ticks


func _run_headless() -> void:
	_tally = Tally.new(run, false)
	var arena: CombatArena = session.stage.arena
	if arena.struck.connect(_tally.on_struck) != OK:
		get_tree().quit(1)
		return
	if arena.kill_landed.connect(_tally.on_kill_landed) != OK:
		get_tree().quit(1)
		return
	if Events.actor_killed.connect(_tally.on_killed) != OK:
		get_tree().quit(1)
		return
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_tally.observe(session.stage)
		_observe(arena)
		if (arena as GauntletCombat).report_bot_freeze():
			get_tree().quit(1)
			return
	Events.actor_killed.disconnect(_tally.on_killed)
	var counts: Dictionary = _tally.to_dict()
	var kinds: Dictionary = counts["kinds"]
	var shield: Dictionary = kinds.get("shield_robot", {})
	var lifetimes: Array[int] = []
	for foe: Dictionary in _tally.track_foes():
		var id: int = foe["uid"]
		var death: int = foe["death"]
		var spawn: int = foe["spawn"]
		if screened.has(id) and _tally._killer.has(id) and death >= 0:
			lifetimes.append(death - spawn)
	var tally_ticks: int = shield.get("alive_ticks", 0)
	var consistent: bool = living == tally_ticks
	_write(_kinds_path, {
		"seed": run.seed, "signature": LaunchArgs.value("--foe-sig"), "wave": run.wave,
		"robots": shield.get("n", 0), "living": living, "placed": placed,
		"damage": shield.get("damage_to_rivet", 0), "screened_allies": screened.size(),
		"completed_lives_ticks": lifetimes, "placed_by_wave": placement_by_wave,
		"robot_spans": spans
	})
	var done: bool = waves.done and consistent
	var written: bool = _finish()
	get_tree().quit(0 if done and written else 1)


func _observe(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null:
		return
	for robot: Fighter in squad.shield_cover.carriers:
		if not robot.alive() or not squad.minds.has(robot.id):
			continue
		living += 1
		if not spans.has(robot.id):
			spans[robot.id] = [arena.tick, arena.tick, run.wave, 0]
		spans[robot.id][1] = arena.tick
		var between: bool = false
		for ally: Fighter in arena.hostiles:
			if not ally.alive() or not squad.minds.has(ally.id):
				continue
			var mate: EnemyAgent = squad.minds[ally.id].agent
			if mate.melee() or mate.squad != squad.minds[robot.id].agent.squad:
				continue
			var offset: Vector2 = robot.pos - ally.pos
			if offset.dot(robot.facing) <= 0.0:
				continue
			var axis: Vector2 = arena.rivet.pos - ally.pos
			var along: float = offset.dot(axis.normalized())
			if along <= 0.0 or along >= axis.length() or offset.length_squared() > 9.0:
				continue
			if absf(offset.angle_to(axis)) <= deg_to_rad(30):
				screened[ally.id] = true
				between = true
		if between:
			placed += 1
			spans[robot.id][3] += 1
			placement_by_wave[run.wave] = placement_by_wave.get(run.wave, 0) + 1
