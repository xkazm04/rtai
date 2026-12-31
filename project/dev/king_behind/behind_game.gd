class_name BehindGame
extends ArenaGame
## The arena with a seed of its own, whatever the command line says (behind_count.gd).

var pick: int = 1


func _open(args: ArenaArgs) -> void:
	args.values["--seed"] = str(pick)
	super(args)
