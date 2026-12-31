extends Node
## n45 boss-krump (dev; no window): whole fights of Krump, one seed after the other in one engine,
## stepped as fast as they go, his body view asked after each tick what it draws (KrumpLookMeter).
## Usage: node tools/dev/run.mjs project/dev/krump_look/krump_look.tscn --fixed-fps=60 --
##   --boss=krump --boss-brain=on --duel-kit=on --stance=on --bot=boss --look-out=<abs .json>
##   [--look-seeds=1-10] [--look-ticks=9000] and the boss bot's own flags (--bot-human, --bot-style)

const KNOWN_FLAGS: PackedStringArray = ["--look-out", "--look-seeds", "--look-ticks"]
const SCHEMA: String = "gtai.krump-look/1"

var _args: ArenaArgs
var _runs: Array[Dictionary] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_args = ArenaArgs.parse()
	var ends: PackedStringArray = _args.text("--look-seeds", "1").split("-")
	for s: int in range(ends[0].to_int(), ends[ends.size() - 1].to_int() + 1):
		_fight(s)
		await get_tree().process_frame
	var f: FileAccess = FileAccess.open(_args.text("--look-out"), FileAccess.WRITE)
	var text: String = JSON.stringify({"schema": SCHEMA, "runs": _runs}, " ", false)
	var ok: bool = f != null and f.store_string(text + "\n")
	get_tree().quit(0 if ok else 1)


func _fight(seed_value: int) -> void:
	RunMemory.restore({})  # what a boss learned in the seed before
	var events: EventBus = EventBus.new()
	add_child(events)
	var s: ArenaSession = ArenaSession.open(events, Data, seed_value)
	s.world.loop().set_input(BossBladeBot.wrap(BossBot.new(s.stage, s.actions), _args))
	var hook: BossHook = null
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			hook = h
	var view: KrumpBodyView = BossView.make(&"krump") as KrumpBodyView
	view.fight = hook.fight
	view.stance = hook.stance
	view.arena = s.stage.arena
	add_child(view)
	view.set_process(false)
	var meter: KrumpLookMeter = KrumpLookMeter.new(view, s.stage)
	var hashes: PackedStringArray = []
	for tick: int in int(_args.number("--look-ticks", 9000.0)):
		s.step()
		view._process(0.0)
		meter.see()
		if tick % 600 == 0:
			hashes.append_array([s.world.loop().state_hash()])
		if hook.defeated_tick >= 0:
			break
	var row: Dictionary = {"seed": seed_value, "ticks": s.tick(), "down": hook.defeated_tick}
	row["hashes"] = hashes
	row.merge(meter.telemetry())
	_runs.append(row)
	Log.info("krump_look", "seed %d: %s" % [seed_value, JSON.stringify(row["counts"])])
	view.queue_free()
	s.close()
	events.queue_free()
