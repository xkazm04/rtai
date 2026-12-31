class_name GhostN32KillLog
extends RefCounted
## n32 ghost call 01 (dev only): one headless gauntlet seed with the shipped test player and all
## four ghosts deployable (each form's unlock id joins GhostLocks.done, the way the n31 play tool
## grants one), recording every kill: the killer weapon and kind the arena's kill_landed carries
## and the signature row the street's BrutalityHook played (`generic` when none).

const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const GENERIC: String = "generic"
const FORMS: Array[StringName] = [&"tonnage", &"ohm", &"dent", &"kerf"]

## "relaxed" swaps the bot's spot scorer for GhostN31BotSpot (Ohm at 3+ bodies, Kerf any target).
var fit: StringName = &"relaxed"
var _kills: Array[Dictionary] = []
## victim id -> the rows the hook played for it, in order (a revived body can die twice).
var _rows: Dictionary[int, Array] = {}
var _tick: int = 0
var _ghosts: GhostPilot = null


func run_seed(seed_id: int, profile: StringName, waves_cap: int, tick_cap: int) -> Dictionary:
	_kills.clear()
	_rows.clear()
	RunMemory.restore({})  # what a boss learned in the seed before
	var run: GauntletRun = GauntletRun.new()
	run.seed = seed_id
	run.profile = profile
	var pilot: GauntletPilot = (load(BOT_PATH) as GDScript).new()
	var session: GauntletSession = GauntletSession.open_street(Events, Data, run, pilot)
	if session == null or session.kills_hook == null:
		return {"seed": seed_id, "opened": false}
	pilot.configure(profile, &"random", seed_id)
	pilot.bind(run, session)
	if fit == &"relaxed" and not GhostN31BotSpot.install(pilot):
		return {"seed": seed_id, "opened": false}
	var waves: GauntletWaves = GauntletWaves.attach(session, run, pilot, waves_cap)
	@warning_ignore("return_value_discarded")
	session.stage.arena.kill_landed.connect(_on_kill_landed)
	@warning_ignore("return_value_discarded")
	session.kills_hook.kills.killed.connect(_on_killed)
	var ghosts: GhostPilot = session.stage.pilot.ghosts
	_ghosts = ghosts
	while not waves.done and session.tick() < tick_cap:
		_grant(ghosts.forms, ghosts.deploy)
		_tick = session.tick()
		session.step()
		if (session.stage.arena as GauntletCombat).report_bot_freeze():
			break
	var row: Dictionary = {
		"seed": seed_id,
		"opened": true,
		"ticks": session.tick(),
		"wave": run.wave,
		"done": waves.done,
		"kills": _resolved(),
	}
	session.close()
	return row


## Every ghost unlocked; the selected one moves to a ready ghost while the deploy is idle, so the
## bot drops each form in turn as their cooldowns allow.
func _grant(forms: GhostForms, deploy: GhostDeploy) -> void:
	if forms.locks.done.size() != FORMS.size():
		forms.locks.done.clear()
		for id: StringName in FORMS:
			var f: GhostFormDef = forms.table.form(id)
			forms.locks.done.append(f.unlock if f != null and f.unlock != &"" else id)
	if deploy.phase != GhostDeploy.Phase.IDLE or not deploy.cooldowns.has(forms.selected):
		return
	var at: int = maxi(0, FORMS.find(forms.selected))
	for i: int in range(1, FORMS.size() + 1):
		var next: StringName = FORMS[(at + i) % FORMS.size()]
		if not deploy.cooldowns.has(next):
			forms.selected = next
			return


func _on_kill_landed(
	victim: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, kind: StringName
) -> void:
	var kind_name: String = str(Fighter.Kind.keys()[victim.kind]).to_lower()
	var k: Dictionary = {"tick": _tick, "victim": victim.id, "victim_kind": kind_name}
	k.weapon = String(weapon)
	k.kind = String(kind)
	k.archetype = String(victim.archetype)
	# Rivet in a ghost form (the hauler Q stomp) vs base with a deploy standing (the dump).
	k.form = String(_ghosts.forms.current())
	k.deploy = str(GhostDeploy.Phase.keys()[_ghosts.deploy.phase]).to_lower()
	k.human = not victim.machine and victim.body_class in [&"", &"human"]  # KillEvent.of_fighter
	_kills.append(k)


func _on_killed(
	victim_id: int, _serial: int, row: SignatureKill, _at: Vector2, _dir: Vector2
) -> void:
	if not _rows.has(victim_id):
		_rows[victim_id] = []
	_rows[victim_id].append(String(row.id))


## Each kill's played row, matched by victim id in order (the hook may emit before or after us).
func _resolved() -> Array[Dictionary]:
	var used: Dictionary[int, int] = {}
	for k: Dictionary in _kills:
		var id: int = k.victim
		var played: Array = _rows.get(id, [])
		var n: int = used.get(id, 0)
		k.row = played[n] if n < played.size() else GENERIC
		used[id] = n + 1
	return _kills.duplicate()
