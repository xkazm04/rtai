class_name MindTake
extends ArenaGame
## The dev arena with a HabitBot at Rivet's controls, to film what a boss does with a read (n43).
## The arena's own args pick the boss (--bot=boss --boss=<id> [--phase=<n>]); GTAI_MIND_PLAN is the
## bot's plan ("count>release@20"), GTAI_MIND_SOFT=1 keeps him from swinging.


func _boss_bot(_args: ArenaArgs) -> InputSource:
	var plan: String = OS.get_environment("GTAI_MIND_PLAN")
	var salt: int = LaunchArgs.value("--seed").to_int()
	var bot: HabitBot = HabitBot.new(
		session.stage, session.actions, plan if plan != "" else "count", salt
	)
	bot.swings = OS.get_environment("GTAI_MIND_SOFT") != "1"
	for h: ArenaHook in session.stage.hooks:
		if h is BossHook:
			bot.hook = h
	return bot
