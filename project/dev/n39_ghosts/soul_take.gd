extends "res://dev/test_player/gauntlet_bot_film.gd"
## n39 ghosts: the gauntlet bot film with a soul log (SoulTakeLog). Give it one soul with
## --start-loadout=ghost_<id> and --pick-filter=ghost so the bot plays that soul alone.

const KNOWN: PackedStringArray = [
	"--seed",
	"--bot",
	"--pick",
	"--waves",
	"--result",
	"--pick-view",
	"--wave-timeout",
	"--soul-eager",
	"--guard-bot",
]

## --guard-bot=mash|hold|timed: the bot's guard hand follows that pattern (SoulGuardBot).
var _guard_bot: StringName = &""


## --soul-eager: the bot deploys its soul on any body in reach (the parent's list lacks it).
func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--soul-eager"):
		@warning_ignore("return_value_discarded")
		args.values.erase("--soul-eager")
		GhostDeployBot.eager = true
	if args.has("--guard-bot"):
		_guard_bot = StringName(args.text("--guard-bot"))
		@warning_ignore("return_value_discarded")
		args.values.erase("--guard-bot")
		if _guard_bot not in [&"mash", &"hold", &"timed"]:
			return "--guard-bot=" + _guard_bot
	return super._invalid_arg(args)


func _bot() -> GauntletPilot:
	if _guard_bot == &"":
		return super._bot()
	var bot: SoulGuardBot = SoulGuardBot.new()
	bot.pattern = _guard_bot
	return bot


func _open_street(args: ArenaArgs) -> GauntletSession:
	var opened: GauntletSession = super._open_street(args)
	if opened != null:
		opened.stage.hooks.append(SoulTakeLog.new())
	return opened
