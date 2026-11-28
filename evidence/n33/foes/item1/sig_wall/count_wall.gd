extends "res://dev/foes_n33/kind_probe.gd"
## Read-only replay. --kinds-out receives counts, --result the normal gauntlet result.

var eligible: int = 0
var placed: int = 0
var unassigned: int = 0
var claw: Dictionary[String, int] = {"front": 0, "side": 0, "rear": 0, "coincident": 0}
var wave_peaks: Dictionary[int, int] = {}


func _run_headless() -> void:
	var arena: CombatArena = session.stage.arena
	if arena.kill_landed.connect(_on_kill) != OK:
		get_tree().quit(1)
		return
	while not waves.done and session.tick() < RUN_TICKS:
		session.step()
		_count(arena)
		if (arena as GauntletCombat).report_bot_freeze():
			get_tree().quit(1)
			return
	_write(
		_kinds_path,
		{
			"seed": run.seed,
			"eligible": eligible,
			"within_1m": placed,
			"without_slot": unassigned,
			"claw": claw,
			"wave_peak_live_riot": wave_peaks
		}
	)
	var written: bool = _finish()
	get_tree().quit(0 if waves.done and written else 1)


func _count(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	var alive: Array[Fighter] = []
	for h: Fighter in arena.hostiles:
		if h.alive() and h.archetype == &"riot_cop" and squad.owns(h):
			alive.append(h)
	if not wave_peaks.has(run.wave) or alive.size() > wave_peaks[run.wave]:
		wave_peaks[run.wave] = alive.size()
	if alive.size() < 2:
		return
	var pit: EnemyPit = squad.pit
	var line: FoeSigWall.Line = (
		pit.get_meta(FoeSigWall.LINE) if pit.has_meta(FoeSigWall.LINE) else null
	)
	for h: Fighter in alive:
		var mind: SquadMind = squad.minds.get(h.id)
		if h.swing_left > 0 or (mind != null and mind.agent.state == EnemyAgent.State.FIRE):
			continue
		eligible += 1
		if line == null or line.tick != arena.tick or not line.slots.has(h.id):
			unassigned += 1
		elif h.pos.distance_to(line.slots[h.id]) <= 1.0:
			placed += 1


func _on_kill(
	h: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, _kind: StringName
) -> void:
	if h.archetype != &"riot_cop" or weapon != &"claw":
		return
	var source: Vector2 = h.pos.direction_to(session.stage.arena.rivet.pos)
	if source.is_zero_approx():
		claw["coincident"] += 1
		return
	var bearing: float = h.facing.dot(source)
	var arch: EnemyRoster.Archetype = session.stage.arena.squad_ai.pit.roster.archetype(h.archetype)
	if bearing >= arch.shield_cos:
		claw["front"] += 1
	elif bearing <= FoeArmor.REAR_COS:
		claw["rear"] += 1
	else:
		claw["side"] += 1
