extends "res://boot/world.gd"
## The game's World with a master seed handed in, so one engine plays several (n45 draw-order).

static var pick: int = 1


func _seed_from_args() -> int:
	return pick
