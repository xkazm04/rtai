class_name WaveCase
extends RefCounted
## One gauntlet or survival run as data: what to open, before any input. A tape carries it in its
## header (`run`), so `open()` on the loaded tape rebuilds the same world without the scene that
## recorded it. The dev entries record through it, the fuzzer plays through it.

const OPTION_KEY: String = "run"
const MODES: Array[StringName] = [&"gauntlet", &"survival"]

var mode: StringName = &"gauntlet"
var seed: int = 0
## Waves until the run ends (0 = until Rivet falls).
var waves: int = 0
var controls: StringName = &"wheel"
## Who played: "human" keeps a player's trigger rules (GauntletBonusApply), anything else a bot's.
var profile: StringName = &"fuzz"
var wave_timeout_s: int = 0
var breather: bool = true
## RunLoadout ids granted before the first wave ("weapon_katana,ghost_ohm").
var loadout: String = ""
## The first wave fought (1 = from the start). A later one is dealt every card the skipped waves
## would have paid, on tick 0, so a tape of wave 8 is a minute long and not twenty.
var start_wave: int = 1
## A fault put in on purpose (tests only; it is not in the tape). Stateless: every replay shares it.
var planted: ArenaHook = null


## Deals the skipped waves' cards inside tick 0, before the waves' own first step.
class SkippedWaves:
	extends ArenaHook

	func step(stage: ArenaStage, tick: int) -> void:
		if tick != 0:
			return
		for hook: ArenaHook in stage.hooks:
			if hook is GauntletWaves:
				(hook as GauntletWaves)._clear_block()


static func from_dict(d: Dictionary) -> WaveCase:
	var c: WaveCase = WaveCase.new()
	c.mode = StringName(str(d.get("mode", "gauntlet")))
	c.seed = str(d.get("seed", 0)).to_int()
	c.waves = str(d.get("waves", 0)).to_int()
	c.controls = StringName(str(d.get("controls", "wheel")))
	c.wave_timeout_s = str(d.get("wave_timeout_s", 0)).to_int()
	c.breather = d.get("breather", true) == true
	c.loadout = str(d.get("loadout", ""))
	c.profile = StringName(str(d.get("profile", "fuzz")))
	c.start_wave = maxi(1, str(d.get("start_wave", 1)).to_int())
	return c if c.mode in MODES else null


## The case of a dev entry's launch line.
static func from_args(p_mode: StringName, run: GauntletRun, args: ArenaArgs) -> WaveCase:
	var c: WaveCase = WaveCase.new()
	c.mode = p_mode
	c.seed = run.seed
	c.waves = args.text("--waves", "0").to_int()
	c.controls = run.controls
	c.profile = run.profile
	c.wave_timeout_s = run.wave_timeout_s
	c.breather = args.text("--breather", "on") == "on"
	c.loadout = args.text("--start-loadout")
	return c


func to_dict() -> Dictionary:
	return {
		"mode": String(mode),
		"seed": seed,
		"waves": waves,
		"controls": String(controls),
		"wave_timeout_s": wave_timeout_s,
		"breather": breather,
		"loadout": loadout,
		"profile": String(profile),
		"start_wave": start_wave,
	}


## The same world the dev entry builds, with no view; `pilot` feeds it (null = the session's own
## live tape). null when the street or yard cannot be built.
func open(events: EventBus, data: DataStore, pilot: GauntletPilot = null) -> WavePlay:
	var w: WavePlay = WavePlay.new()
	w.run.seed = seed
	w.run.controls = controls
	w.run.wave_timeout_s = wave_timeout_s
	w.run.profile = profile
	var yard: SurvivalYard = null
	if mode == &"survival":
		yard = SurvivalYard.create(events, data, w.run, pilot)
		w.session = yard
	else:
		w.session = GauntletSession.open_street(events, data, w.run, pilot)
	if w.session == null:
		return null
	if yard == null and wave_timeout_s > 0:
		w.session.street.override_timeout(wave_timeout_s)
	RivetKeepAlive.attach(w.session.stage.arena.rivet)
	var picker: GauntletPilot = pilot if pilot != null else GauntletPilot.new()
	picker.bind(w.run, w.session)
	var own: SurvivalWaves = SurvivalWaves.new(yard, breather) if yard != null else null
	w.waves = GauntletWaves.attach(w.session, w.run, picker, waves, own)
	RunMeta.open_run(w.session, w.run, w.waves, loadout)
	skip_waves(w.session.stage, w.run)
	if planted != null:
		w.session.stage.hooks.append(planted)
	tag(w.session.world.loop(), w.session.actions)
	return w


## Starts `run` at start_wave; before the first step of a stage that already has its waves.
func skip_waves(stage: ArenaStage, run: GauntletRun) -> void:
	if start_wave > 1:
		run.wave = start_wave - 1
		stage.hooks.push_front(SkippedWaves.new())


## Puts the case, the controls and the sim flags in the header of what `loop` records.
func tag(loop: SimLoop, actions: PlayerActions) -> void:
	ControlsReplay.bind(loop, actions)
	var current: Dictionary = loop.get_meta(&"record_options", {})
	var options: Dictionary = current.duplicate()
	options[OPTION_KEY] = to_dict()
	loop.set_record_options(options)


## The case a loaded tape names; null when it is not a waves tape.
static func of_log(log: ReplayLog) -> WaveCase:
	var options: Dictionary = log.get_meta(&"record_options", {})
	var raw: Variant = options.get(OPTION_KEY)
	var row: Dictionary = raw if raw is Dictionary else {}
	return from_dict(row) if not row.is_empty() else null
