extends Node
## One duel per process. Same input and arena as numbers.mjs, stepping without a renderer,
## ending at defeat or the same tick cap. The extra hook reads only after the arena's hooks.


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var s: ArenaSession = ArenaSession.open(Events, Data, int(args.number("--seed", 1.0)))
	var bot: BossBot = BossBot.new(s.stage, s.actions)
	s.world.loop().set_input(BossBladeBot.wrap(bot, args))
	var meter: AttentionMeter = AttentionMeter.new()
	for h: ArenaHook in s.stage.hooks:
		if h is BossHook:
			meter.boss = h
	var cap: int = OS.get_environment("GTAI_TRACK_TICKS").to_int()
	if meter.boss == null or meter.boss.fight == null or cap <= 0:
		s.close()
		get_tree().quit(2)
		return
	s.stage.hooks.append(meter)
	for tick: int in cap:
		s.step()
		if meter.boss.defeated_tick >= 0:
			break
	var ok: bool = s.write_telemetry(args.text("--telemetry"))
	s.close()
	get_tree().quit(0 if ok else 1)
