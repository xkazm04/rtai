extends Node2D
## n45 shell-shadow (dev; no window): fights of Krump or Servo with the boss bot, one seed after
## the other in one engine; every blow that hurt
## Rivet by its reach, and how far it was drawn (ReachWatch).
## Usage: node tools/dev/run.mjs shell_shadow --fixed-fps=60 -- --boss=krump --reach-out=<abs .json>
##   [--reach-seeds=1-10] [--reach-seconds=90] [the arena's boss and bot flags]

const KNOWN_FLAGS: PackedStringArray = ["--reach-out", "--reach-seeds", "--reach-seconds"]
const SCHEMA: String = "gtai.shell-shadow/1"

var _args: ArenaArgs
var _runs: Array[Dictionary] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	_args = ArenaArgs.parse()
	var ends: PackedStringArray = _args.text("--reach-seeds", "1").split("-")
	for s: int in range(ends[0].to_int(), ends[ends.size() - 1].to_int() + 1):
		await _fight(s)
	var f: FileAccess = FileAccess.open(_args.text("--reach-out"), FileAccess.WRITE)
	var text: String = JSON.stringify({"schema": SCHEMA, "runs": _runs}, "", false)
	var ok: bool = f != null and f.store_string(text + "\n")
	get_tree().quit(0 if ok else 1)


func _fight(seed_value: int) -> void:
	RunMemory.restore({})
	var s: ArenaSession = ArenaSession.open(Events, Data, seed_value)
	var watch: ReachWatch = ReachWatch.new()
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			watch.boss = h
	s.stage.hooks.append(watch)
	s.world.loop().set_input(BossBot.new(s.stage, s.actions))
	if watch.boss.fight.moves is ServoMoves:
		watch.rig = _servo(watch.boss)
	var hashes: PackedStringArray = []
	for tick: int in int(_args.number("--reach-seconds", 90.0) * SimClock.TICK_RATE):
		s.step()
		if watch.rig != null:  # his parts are known once he is drawn
			watch.rig.pose(tick)
			await get_tree().process_frame
			watch.drawn()
		if tick % 600 == 0:
			hashes.append_array([s.world.loop().state_hash()])
		if watch.boss.defeated_tick >= 0:
			break
	var row: Dictionary = {"seed": seed_value, "ticks": s.tick(), "deaths": s.stage.deaths}
	row.merge({"won": watch.boss.defeated_tick >= 0, "hashes": hashes, "hurts": watch.rows})
	_runs.append(row)
	Log.info("shell_shadow", "seed %d: %d hurts" % [seed_value, watch.rows.size()])
	if watch.rig != null:
		watch.rig.queue_free()
	s.close()
	await get_tree().process_frame


func _servo(boss: BossHook) -> LookRig:
	var rig: LookRig = LookRig.new()
	rig.px = Ink.PX_PER_M
	rig.fight = boss.fight
	rig.stance = boss.stance
	rig.rack = (boss.fight.moves as ServoMoves).swarm.rack
	add_child(rig)
	return rig
