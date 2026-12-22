class_name FuzzRules
extends RefCounted
## What must hold on every tick of a waves run, whoever plays. Each rule reads the session after
## the tick and never writes to it, so a watched run and an unwatched one stay the same run. A
## signature is reported once per run (the first tick it broke).

const MAX_SHOTS: int = 400
const ROLL_STUCK_TICKS: int = 120
const FORM_STUCK_TICKS: int = 600
const SPAWN_STALL_TICKS: int = 900
const FIGHT_DEAD_TICKS: int = 45 * SimClock.TICK_RATE

var faults: Array[FuzzFault] = []
var coverage: FuzzCoverage = FuzzCoverage.new()
var _play: WavePlay
var _bodies: FuzzBodyRules
var _fair: FuzzFairRules
var _errors: FuzzErrors
var _held: Array[FuzzFault] = []
var _seen: Dictionary[String, bool] = {}
var _killed: Dictionary[int, bool] = {}
var _phase_since: int = 0
var _phase: PlayerMotion.Phase = PlayerMotion.Phase.FREE
var _form_since: int = 0
var _empty_since: int = -1
var _last_damage: int = 0
var _picks: int = 0
var _dead_since: int = -1


func _init(play: WavePlay, errors: FuzzErrors) -> void:
	_play = play
	_errors = errors
	_bodies = FuzzBodyRules.new(play, note, coverage.saw)
	_fair = FuzzFairRules.new(play, hold, coverage.saw)
	@warning_ignore("return_value_discarded")
	play.session.world.context().events.actor_killed.connect(_on_killed)
	@warning_ignore("return_value_discarded")
	play.session.stage.arena.damaged.connect(_on_damaged.unbind(5))


func note(rule: StringName, subject: String, detail: String) -> void:
	var fault: FuzzFault = FuzzFault.new(rule, subject, _tick(), detail)
	if not _seen.has(fault.signature()):
		_seen[fault.signature()] = true
		faults.append(fault)


## A fault seen from inside a step (a signal): it gets its tick once the step is over.
func hold(rule: StringName, subject: String, detail: String) -> void:
	_held.append(FuzzFault.new(rule, subject, 0, detail))


## After tick `tick` ran with input `word`.
func check(word: int) -> void:
	for fault: FuzzFault in _held:
		note(fault.rule, fault.subject, fault.detail)
	_held.clear()
	for row: Array in _errors.drain():
		note(&"error", str(row[0]), str(row[1]))
	_bodies.check(word)
	_fair.check()
	_check_rivet()
	_check_run()
	_check_picks()


func _tick() -> int:
	return _play.session.tick() - 1


func _on_damaged() -> void:
	_last_damage = _tick() + 1


func _on_killed(_killer: int, victim: int, kind: StringName) -> void:
	coverage.saw(&"killed_twice")
	if _killed.has(victim):
		hold(&"killed_twice", String(kind), "fighter %d died again" % victim)
	_killed[victim] = true


func _check_rivet() -> void:
	var pilot: StagePilot = _play.session.stage.pilot
	var tick: int = _tick()
	if pilot.motion.phase != _phase or _phase == PlayerMotion.Phase.FREE:
		_phase = pilot.motion.phase
		_phase_since = tick
	elif tick - _phase_since > ROLL_STUCK_TICKS:
		var name: String = PlayerMotion.Phase.keys()[_phase]
		note(&"rivet_stuck", name.to_lower(), "in one move for %d ticks" % (tick - _phase_since))
	if _phase != PlayerMotion.Phase.FREE:
		coverage.saw(&"rivet_stuck")
	var forms: GhostForms = pilot.ghosts.forms
	if not forms.settled():
		coverage.saw(&"form_stuck")
	if forms.settled():
		_form_since = tick
	elif tick - _form_since > FORM_STUCK_TICKS:
		note(
			&"form_stuck", String(forms.to_id), "%s for %d ticks" % [forms.phase, FORM_STUCK_TICKS]
		)
	for text: String in forms.check():
		note(&"form_state", String(forms.to_id), text)
	var gun: GunHand = _play.session.stage.arena.gun
	if gun != null:
		coverage.saw(&"ammo")
		var full: int = maxi(gun.trigger.spec.magazine, 0)
		if gun.trigger.ammo < 0 or gun.trigger.ammo > full:
			var id: String = String(gun.trigger.spec.id)
			note(&"ammo", id, "%d rounds in a magazine of %d" % [gun.trigger.ammo, full])


func _check_run() -> void:
	var arena: GauntletCombat = _play.session.stage.arena as GauntletCombat
	var tick: int = _tick()
	if arena.shots.size() > MAX_SHOTS:
		note(&"shots", "leak", "%d rounds in flight" % arena.shots.size())
	if not arena.rivet.alive():
		_dead_since = tick if _dead_since < 0 else _dead_since
		if tick - _dead_since > 2 and not _play.over():
			note(&"run_end", "rivet", "down for %d ticks, the run goes on" % (tick - _dead_since))
		return
	var alive: int = arena.hostiles_alive()
	if not arena.wave_live or alive > 0:
		_empty_since = tick
	elif tick - _empty_since > SPAWN_STALL_TICKS:
		note(&"spawn_stall", String(_play.waves.encounter), "wave %d has nobody" % _play.run.wave)
	if arena.wave_live and alive > 0:
		coverage.saw(&"fight_dead")
	if not arena.wave_live or alive == 0:
		_last_damage = tick
	elif tick - _last_damage > FIGHT_DEAD_TICKS:
		note(&"fight_dead", _bodies.kinds_alive(), "no hit by anyone for 45 s")
	if _play.run.purse != null:
		coverage.saw(&"purse")
	if _play.run.purse != null and _play.run.purse.left() < 0:
		note(&"purse", "negative", str(_play.run.purse.left()))


func _check_picks() -> void:
	var picks: Array[Dictionary] = _play.run.picks
	while _picks < picks.size():
		var row: Dictionary = picks[_picks]
		var taken: StringName = row["taken"]
		if _picks > 0:
			coverage.saw(&"pick_twice")
		for i: int in _picks:
			if picks[i]["taken"] == taken:
				note(&"pick_twice", String(taken), "taken at picks %d and %d" % [i, _picks])
		_picks += 1
