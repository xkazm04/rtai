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
]


## --soul-eager: the bot deploys its soul on any body in reach (the parent's list lacks it).
func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--soul-eager"):
		@warning_ignore("return_value_discarded")
		args.values.erase("--soul-eager")
		GhostDeployBot.eager = true
	return super._invalid_arg(args)


func _open_street(args: ArenaArgs) -> GauntletSession:
	var opened: GauntletSession = super._open_street(args)
	if opened != null:
		opened.stage.hooks.append(SoulTakeLog.new())
	return opened
