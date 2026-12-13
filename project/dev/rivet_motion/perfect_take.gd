extends "res://dev/test_player/gauntlet_bot_film.gd"
## n39 rivet: the gauntlet bot film with a count of what the guard did (PerfectTakeLog), and
## --guard-bot=hold|mash|tap to put the bot's guard hand on a blind pattern (GuardPatternBot):
## the measure that the street's perfect parry cannot be farmed and that a reading bot gets some.

const KNOWN: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--waves",
	"--result",
	"--pick-view",
	"--wave-timeout",
	"--guard-bot",
]

var _guard_bot: StringName = &""


func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--guard-bot"):
		_guard_bot = StringName(args.text("--guard-bot"))
		@warning_ignore("return_value_discarded")
		args.values.erase("--guard-bot")
		if _guard_bot not in GuardPatternBot.PATTERNS:
			return "--guard-bot=" + _guard_bot
	return super._invalid_arg(args)


func _bot() -> GauntletPilot:
	if _guard_bot == &"":
		return super._bot()
	var bot: GuardPatternBot = GuardPatternBot.new()
	bot.pattern = _guard_bot
	return bot


func _open_street(args: ArenaArgs) -> GauntletSession:
	var opened: GauntletSession = super._open_street(args)
	if opened != null:
		opened.stage.hooks.append(PerfectTakeLog.new())
	return opened
