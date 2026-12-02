class_name GauntletTestPlayer
extends GauntletPilot
## Street owns the session and wave boundaries. The brain owns its private input streams.

const BONUSES: String = "res://data/tables/gauntlet_bonuses.json"

var _bot_seed: int
var _skill: BotProfile
var _carry_pick: BotCarryPick = BotCarryPick.new()
var _picker: BotPick
var _brain: GauntletBot
var _run: GauntletRun
var _stage: ArenaStage


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	super.configure(p_profile, pick_policy, seed)
	var salt: int = LaunchArgs.value("--bot-salt").to_int()
	_bot_seed = (seed ^ (salt * RngRegistry.FNV_PRIME)) & RngRegistry.SEED_MASK
	_skill = BotProfile.shipped(p_profile)
	var table: DataTable = DataTable.open(BONUSES, "gtai.gauntlet_bonuses/1")
	var catalog: Dictionary[StringName, Dictionary] = {}
	for row: Dictionary in table.array(table.raw, "rows"):
		catalog[StringName(table.text(row, "id"))] = row
	_picker = BotPick.new(pick_policy, _skill, RngRegistry.new(_bot_seed), catalog)
	_picker.excluded_prefix = LaunchArgs.value("--pick-filter")


func bind(run: GauntletRun, session: ArenaSession) -> void:
	_run = run
	_stage = session.stage
	var view: BotViewArena = BotViewArena.new(
		session.stage, session.actions, session is GauntletSession
	)
	if session is GauntletSession:
		view.street_layout = (session as GauntletSession).street
	_brain = GauntletBot.new(view, session.actions, _skill, _bot_seed)
	if session is GauntletSession:
		session.stage.hooks.append(BotStreetStats.new(run, view, _brain.counters))
		if _skill.style.id != BotStyle.BRAWL:
			session.stage.hooks.append(BotStyleStats.new(run, _skill.style))
	Log.info(
		"gauntlet", "test player bound: %s, %s picks, seed %d" % [_profile, _pick_policy, _bot_seed]
	)


func sample(tick: int) -> TickInput:
	_carry_pick.observe(_stage.arena, _run.wave)
	return _brain.sample(tick)


## Read after the tick so a roll, raised guard or transformation matches the rig on screen.
func act() -> StringName:
	if _stage == null or not _stage.arena.rivet.alive():
		return &"REST"
	var pilot: StagePilot = _stage.pilot
	if pilot.motion.roll_progress() > 0.0:
		return &"ROLL"
	if pilot.guard != null and pilot.guard.up():
		return &"GUARD"
	if cover_threat() != &"":
		return &"COVER"
	var forms: GhostForms = pilot.ghosts.forms
	if forms.to_id != GhostForms.BASE:
		return StringName(String(forms.to_id).to_upper())
	return _attack_or_travel(pilot)


func cover_threat() -> StringName:
	return _brain.cover_threat if _brain != null else &""


func _attack_or_travel(pilot: StagePilot) -> StringName:
	if pilot.melee.busy() and pilot.melee.weapon_id == PlayerMelee.WEAPON:
		return &"ATTACK CLAW"
	if pilot.melee.busy() or _brain.firing():
		if pilot.carry != null and pilot.carry.current >= 0:
			return StringName("ATTACK %d" % (pilot.carry.current + 1))
		return &"ATTACK PRIMARY"
	return _brain.travel


func pick(offered: Array[StringName]) -> int:
	var carry: StringName = _carry_pick.desired(_stage, _run.wave)
	var intel: Dictionary = _intel() if _pick_policy == &"scout" else {}
	return offered.find(_picker.pick(offered, _run.wave, carry, intel))


## wk 02 CL-10: spend scrap at the rest (BotSpend over test_player.json `spend`).
func spend(waves: GauntletWaves) -> StringName:
	var intel: Dictionary = _intel() if _pick_policy == &"scout" else {}
	var held: Array[StringName] = []
	if _stage.pilot.carry != null:
		held.append_array(_stage.pilot.carry.slots)
	return BotSpend.choose(_picker, _skill.spend_rules, waves, _run.purse, intel, held)


## wk 02 CL-04: the next wave's boss (within scout.lookahead) and main robot, previewed from the
## session's own composer (never a composer built from this bot's private streams).
func _intel() -> Dictionary:
	var composer: GauntletComposer = null
	for hook: ArenaHook in _stage.hooks:
		if hook is GauntletWaves:
			composer = (hook as GauntletWaves).composer()
	if composer == null:
		return {}
	var lookahead: int = _skill.scout().get("lookahead", 1)
	var next: int = _run.wave + 1
	return {
		"boss": BossIntel.next_boss(composer, next, lookahead),
		"robot": BossIntel.main_robot(composer.compose(next)),
	}
