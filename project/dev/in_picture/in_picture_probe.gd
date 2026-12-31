extends Node
## n45 in-picture (dev, headless): plays fights as a normal launch plays them and writes, fight by
## fight, every blow a foe started and whether he stood in the picture (PictureWatch).
##   node tools/dev/run.mjs in_picture_probe --pic-out=<abs .json> --pic-mode=<mode>
##     [--pic-seeds=1-10] [--pic-arms=off,on] [--pic-seconds=60] [--pic-wave=1]
## Modes: gauntlet, survival, foot (the free city on foot, wanted 1 to 3; a seed is a street),
## chase (by car, wanted 3), boss (needs the arena's own --boss=king --bot-human ... too),
## prologue (played to its end by its pilot; reads it only).

const KNOWN_FLAGS: PackedStringArray = [
	"--pic-out",
	"--pic-mode",
	"--pic-seeds",
	"--pic-arms",
	"--pic-seconds",
	"--pic-wave",
]
const SWITCH: String = "--in-picture-n45"
const HuntProbe = preload("res://dev/foot_hunt/foot_hunt_probe.gd")
const UnseenGauge = preload("res://dev/unseen_blow/unseen_gauge.gd")
const PROLOGUE: PackedScene = preload("res://boot/prologue/prologue.tscn")
const PrologueBot = preload("res://dev/bots/prologue_bot.gd")
const PROLOGUE_MOST: int = 300 * SimClock.TICK_RATE

var _args: ArenaArgs = null
var _limit: int = 3600


func _ready() -> void:
	_args = ArenaArgs.parse()
	_limit = roundi(_args.number("--pic-seconds", 60.0) * SimClock.TICK_RATE)
	_run.call_deferred()


func _run() -> void:
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var rows: Array[Dictionary] = []
	var ok: bool = false
	for s: int in UnseenGauge.seeds(_args.text("--pic-seeds", "1-10")):
		for arm: String in _args.text("--pic-arms", "off").split(","):
			if LaunchArgs.is_known(SWITCH):
				LaunchArgs.parse(given + PackedStringArray([SWITCH + "=" + arm, "--seed=%d" % s]))
			RunMemory.restore({})
			var row: Dictionary = _fight(s)
			row.merge({"seed": s, "arm": arm})
			rows.append(row)
			var f: FileAccess = FileAccess.open(_args.text("--pic-out"), FileAccess.WRITE)
			ok = f != null and f.store_string(JSON.stringify(rows, "", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _fight(s: int) -> Dictionary:
	match _args.text("--pic-mode", "gauntlet"):
		"boss":
			return _boss(s)
		"foot":
			return _foot(s)
		"chase":
			return _chase(s)
		"prologue":
			return _prologue()
		var mode:
			return _waves(s, StringName(mode))


func _boss(s: int) -> Dictionary:
	var session: ArenaSession = ArenaSession.open(Events, Data, s)
	var watch: PictureWatch = PictureWatch.new()
	var hook: BossHook = TellState.boss_of(session.stage)
	watch.bind(session.stage.arena)
	session.world.loop().set_input(BossBot.new(session.stage, session.actions))
	for tick: int in _limit:
		session.step()
		watch.frame.on_foot(session.stage.arena.rivet.pos, true)
		watch.arena_step(session.stage.arena, hook, tick)
		if hook.defeated_tick >= 0:
			break
	var out: Dictionary = watch.to_dict()
	out.merge({"won": hook.defeated_tick >= 0, "falls": session.stage.deaths})
	out["hash"] = session.world.loop().state_hash()
	session.close()
	return out


func _waves(s: int, mode: StringName) -> Dictionary:
	var case: WaveCase = WaveCase.new()
	case.mode = mode
	case.seed = s
	case.profile = &"average"
	case.start_wave = _args.text("--pic-wave", "1").to_int()
	var hands: GauntletTestPlayer = GauntletTestPlayer.new()
	hands.configure(&"average", &"random", s)
	var play: WavePlay = case.open(Events, Data, hands)
	play.loop().set_input(hands)
	var watch: PictureWatch = PictureWatch.new()
	var stage: ArenaStage = play.session.stage
	watch.bind(stage.arena)
	while play.session.tick() < _limit and not play.over() and stage.arena.rivet.alive():
		play.step()
		var boss: BossHook = TellState.boss_of(stage)
		var lives: bool = boss != null and boss.defeated_tick < 0
		watch.frame.on_foot(stage.arena.rivet.pos, lives)
		watch.arena_step(stage.arena, boss, play.session.tick())
	var out: Dictionary = watch.to_dict()
	out.merge({"waves": play.run.waves.size(), "falls": int(not stage.arena.rivet.alive())})
	out["kills"] = stage.arena.kills
	out["hash"] = play.loop().state_hash()
	play.close()
	return out


## FootHuntProbe's hunt: the average player runs down a street, wanted, and fights who comes.
func _foot(street: int) -> Dictionary:
	var world: World = World.new()
	world.set_process(false)
	world.start(Events, Data, 1 + street * 100)
	add_child(world)
	world._register_features(false)
	var found: FootHuntTally = FootHuntTally.new()
	found.find(world)
	var start: Vector2 = HuntProbe._start(found.city, street)
	HuntProbe._put(found.city, found.stage, start)
	var hand: FootHuntHand = FootHuntHand.new(
		found.stage, found.stage.pilot.actions, &"average", false
	)
	hand.take = "chase"
	hand.way = 1 if street % 2 == 0 else -1
	world.loop().set_input(hand)
	var watch: PictureWatch = PictureWatch.new()
	watch.bind(found.stage.arena)
	for tick: int in _limit:
		if tick == hand.START_TICK:
			HuntProbe._raise(found.heat, found.city, 1 + street % 3)
		world.loop().step()
		watch.frame.in_city(tick, found.stage.arena.rivet.pos, false)
		watch.arena_step(found.stage.arena, null, tick)
		watch.city_step(found.city.sim.snapshot(), found.stage.arena.rivet.pos, tick)
	var out: Dictionary = watch.to_dict()
	out.merge({"falls": found.stage.deaths, "kills": found.stage.arena.kills})
	out.merge({"pockets": found.stage.pocket.opened, "hash": world.loop().state_hash()})
	world.loop().set_input(InputSource.new())
	remove_child(world)
	world.free()
	return out


func _chase(s: int) -> Dictionary:
	var chase: CarChase = CarChase.open(self, s, true)
	var watch: PictureWatch = PictureWatch.new()
	for tick: int in _limit:
		chase.step()
		var seated: bool = chase.cars.driving != null
		watch.ticks += 1
		watch.frame.in_city(tick, chase.city.target, seated)
		watch.city_step(chase.city.sim.snapshot(), chase.city.target, tick)
		if not seated:
			break
	var out: Dictionary = watch.to_dict()
	var all: Dictionary = chase.hands.driver.tally.to_dict()
	out.merge({"hits": chase.cars.night.rounds.hits, "end": all.get("outcome", "")})
	out["hp_lost"] = all.get("hp_lost", 0.0)
	out["hash"] = chase.world.loop().state_hash()
	chase.close()
	return out


## The arena is a new one after each death: it is bound anew.
func _prologue() -> Dictionary:
	var game: PrologueGame = PROLOGUE.instantiate() as PrologueGame
	add_child(game)
	game.boot()
	game.world.set_process(false)
	var loop: SimLoop = game.world.loop()
	loop.set_input(PrologueBot.new(game.stage, game.encounter))
	var watch: PictureWatch = PictureWatch.new()
	var bound: CombatArena = null
	var lowest: float = INF
	while game.encounter.street.end_tick < 0 and game.world.context().clock.tick() < PROLOGUE_MOST:
		loop.step()
		var arena: CombatArena = game.stage.arena
		if arena != bound:
			bound = arena
			watch.bind(arena)
		var boss: BossHook = TellState.boss_of(game.stage)
		watch.frame.on_foot(arena.rivet.pos, boss != null and boss.defeated_tick < 0)
		watch.arena_step(arena, boss, game.world.context().clock.tick())
		lowest = minf(lowest, arena.rivet.hp)
	var result: Dictionary = game.result()
	var out: Dictionary = watch.to_dict()
	out.merge({"ended": result["ended"], "falls": result["deaths"], "min_hp": lowest})
	out["hash"] = loop.state_hash()
	game.release()
	game.free()
	return out
