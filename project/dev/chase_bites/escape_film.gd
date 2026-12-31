extends "res://dev/n39_vehicles/chase_probe.gd"
## n45 chase-fair (dev, windowed): chase_probe driven by somebody who knows what aiming officers
## mean (KnowingHands). He acts --chase-react ticks after they took aim (their patience is 160).
## Usage: node tools/dev/run.mjs project/dev/chase_bites/escape_film.tscn --windowed --seed=36
##   --chase-calm=60 --chase-react=120 --n45=on


func _ready() -> void:
	super()
	var hands: KnowingHands = KnowingHands.new(_driver)
	hands.svc = _world.vehicles
	hands.react = roundi(_args.number("--chase-react", 30.0))
	hands.sits = hands.react > VehiclePursuitHalt.HALT_TICKS
	_world.loop().set_input(hands)
