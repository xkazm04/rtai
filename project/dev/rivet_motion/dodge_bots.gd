extends Node
## Headless: what a dodge is worth to a bot, many seeds in one process (n44): hits and damage taken,
## deaths, rolls. `--mode=gauntlet` = the average bot over four waves; `--mode=boss` = the bots
## that roll every blow of --boss to one side, 90 s a fight, no swing. Run it once with the dodge's
## flag on, once off: node tools/dev/run.mjs res://dev/rivet_motion/dodge_bots.tscn
## --mode=gauntlet --seeds=20 --out=<abs file.json> --roll-n44=on

const KNOWN_FLAGS: PackedStringArray = ["--mode", "--seeds", "--out"]
const GAUNTLET_TICKS: int = 60 * 420
const BOSS_TICKS: int = 60 * 90
const PLANS: Array[String] = ["left", "right"]

var _rows: Array[Dictionary] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	for seed_value: int in range(1, int(args.number("--seeds", 20)) + 1):
		if args.text("--mode", "gauntlet") == "gauntlet":
			_gauntlet(seed_value)
			continue
		for plan: String in PLANS:
			_boss(plan, seed_value)
	var file: FileAccess = FileAccess.open(args.text("--out"), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(_rows))
	get_tree().quit(0 if ok else 1)


func _gauntlet(seed_value: int) -> void:
	var c: WaveCase = WaveCase.new()
	c.seed = seed_value
	c.waves = 4
	c.profile = &"average"
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(c.profile, &"greedy", seed_value)
	var w: WavePlay = c.open(Events, Data, bot)
	var row: Dictionary = {
		"mode": "gauntlet", "seed": seed_value, "hits": 0, "hurt": 0.0, "rolls": 0
	}
	while not w.over() and w.session.tick() < GAUNTLET_TICKS:
		_step(w.session, row)
	row["wave"] = w.run.wave
	_close(w.session, row)
	w.close()


func _boss(plan: String, seed_value: int) -> void:
	RunMemory.restore({})
	var s: ArenaSession = ArenaSession.open(Events, Data, seed_value)
	var bot: HabitBot = HabitBot.new(s.stage, s.actions, plan, seed_value)
	bot.swings = false
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			bot.hook = h
	s.world.loop().set_input(bot)
	var row: Dictionary = {"mode": plan, "seed": seed_value, "hits": 0, "hurt": 0.0, "rolls": 0}
	for tick: int in BOSS_TICKS:
		_step(s, row)
	_close(s, row)
	s.close()


func _step(s: ArenaSession, row: Dictionary) -> void:
	var me: Fighter = s.stage.arena.rivet
	var hp: float = me.hp
	var rolled: float = s.stage.pilot.motion.roll_progress()
	s.step()
	if me.hp < hp:
		row.hits += 1
		row.hurt += hp - me.hp
	if rolled <= 0.0 and s.stage.pilot.motion.roll_progress() > 0.0:
		row.rolls += 1


func _close(s: ArenaSession, row: Dictionary) -> void:
	row["ticks"] = s.tick()
	row["deaths"] = s.stage.deaths
	row["hash"] = s.world.loop().state_hash()
	_rows.append(row)
