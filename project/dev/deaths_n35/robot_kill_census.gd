extends Node
## n35 deaths (dev only): where robots die in real gauntlet play, to pick a take window. Drives the
## gauntlet entry with the bot (as LastKillRun) for seeds 1..N up to --waves waves and lists every
## machine kill: seed, tick, wave, kind, weapon and its damage type. Run through
## node tools/dev/run.mjs res://dev/deaths_n35/robot_kill_census.tscn -- --out=<abs path, no ext>
## [--seeds=6] [--waves=10]. Writes <out>.json.

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seeds", "--waves"]
const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")
const TICK_CAP: int = 60000

var _rows: Array[Dictionary] = []


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	if not args.values.keys().all(func(k: String) -> bool: return k in KNOWN_FLAGS):
		get_tree().quit(2)
		return
	for seed_id: int in range(1, int(args.number("--seeds", 6)) + 1):
		_play(seed_id, int(args.number("--waves", 10)))
		Log.info("deaths-n35", "seed %d: %d machine kills so far" % [seed_id, _rows.size()])
	var f: FileAccess = FileAccess.open(out + ".json", FileAccess.WRITE)
	@warning_ignore("return_value_discarded")
	f.store_string(JSON.stringify(_rows, "  "))
	f.close()
	get_tree().quit(0)


func _play(seed_id: int, waves_cap: int) -> void:
	var entry: Entry = _open(seed_id, waves_cap)
	if entry == null:
		return
	var arena: CombatArena = entry.session.stage.arena
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(
		func(v: Fighter, w: StringName, _d: Vector2, _a: Vector2, k: StringName) -> void:
			if v.machine:
				(
					_rows
					. append(
						{
							"seed": seed_id,
							"tick": arena.tick,
							"wave": entry.waves.pick_wave(),
							"kind": String(v.archetype),
							"weapon": String(w),
							"type": String(RobotDeathType.of_kill(w, k)),
						}
					)
				)
	)
	while not entry.waves.done and entry.session.tick() < TICK_CAP:
		entry._physics_process(SimClock.TICK_DT)
	entry.pick_view.free()
	entry.session.close()
	entry.free()


func _open(seed_id: int, waves_cap: int) -> Entry:
	RunMemory.restore({})  # what a boss learned in the seed before
	var entry: Entry = Entry.new()
	entry.run.seed = seed_id
	entry.run.profile = &"average"
	entry.pilot = (load(BOT_PATH) as GDScript).new()
	entry.session = GauntletSession.open_street(Events, Data, entry.run, entry.pilot)
	if entry.session == null:
		entry.free()
		return null
	entry.pilot.configure(&"average", &"random", seed_id)
	entry.pilot.bind(entry.run, entry.session)
	entry.waves = GauntletWaves.attach(entry.session, entry.run, entry.pilot, waves_cap)
	entry.waves.manual_picks = true
	var view: GauntletPickView = GauntletPickView.new()
	view.waves = entry.waves
	view.pilot = entry.pilot
	view.hold_ticks = Entry.PICK_HOLD_TICKS
	if view.hold_ticks < 0:
		view.watch_deaths(entry.session)
	add_child(view)
	entry.pick_view = view
	return entry
