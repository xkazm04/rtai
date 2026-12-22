extends Node
## Headless: HabitBot against one boss in the arena, seeds and plans in one process, each exchange
## judged from outside the boss's own model (so the flag off is measured the same way).
## The arena's own args pick the boss (--boss, --phase); GTAI_MIND_LAB is a JSON object: plans,
## seeds, s (seconds), retries (more fights that keep the memory), arm ("weights" = no bets), soft
## (he never swings: a long fight), out (a JSON file). Run by tools/bosses/mind.mjs.

var _cfg: Dictionary = {}


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var given: Variant = JSON.parse_string(OS.get_environment("GTAI_MIND_LAB"))
	if given is Dictionary:
		_cfg = given
	BossMind.betting = str(_cfg.get("arm", "")) != "weights"
	var rows: Array[Dictionary] = []
	for plan: Variant in _list("plans"):
		for salt: Variant in _list("seeds"):
			RunMemory.restore({})
			for retry: int in 1 + _whole("retries", 0):
				rows.append(_fight(str(plan), int(str(salt)), retry))
	var file: FileAccess = FileAccess.open(str(_cfg.get("out", "")), FileAccess.WRITE)
	var ok: bool = file != null and file.store_string(JSON.stringify(rows))
	get_tree().quit(0 if ok else 1)


func _list(key: String) -> Array:
	var v: Variant = _cfg.get(key, [])
	return v if v is Array else []


func _whole(key: String, fallback: int) -> int:
	var v: Variant = _cfg.get(key)
	if not v is float:
		return fallback
	var n: float = v
	return roundi(n)


func _fight(plan: String, salt: int, retry: int) -> Dictionary:
	var s: ArenaSession = ArenaSession.open(Events, Data, salt * 100 + retry)
	var bot: HabitBot = HabitBot.new(s.stage, s.actions, plan, salt * 100 + retry)
	bot.swings = _cfg.get("soft", false) != true
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			bot.hook = h
	var watch: MindWatch = MindWatch.new()
	watch.boss = bot.hook
	s.stage.hooks.append(watch)
	s.world.loop().set_input(bot)
	var died: Array[int] = []
	for tick: int in _whole("s", 120) * 60:
		s.step()
		if s.stage.deaths > died.size():
			died.append(s.tick())
		if bot.hook.defeated_tick >= 0:
			break
	var out: Dictionary = {
		"plan": plan,
		"seed": salt,
		"retry": retry,
		"ticks": s.tick(),
		"deaths": s.stage.deaths,
		"died": died,
		"hp": bot.hook.fight.hp_frac(),
		"hash": s.world.loop().state_hash(),
		"log": watch.lines,
		"brain": bot.hook.fight.brain.telemetry() if bot.hook.fight.brain != null else {},
	}
	s.close()
	return out
