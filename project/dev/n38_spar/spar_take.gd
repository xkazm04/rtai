extends "res://dev/n37_torque/torque_take.gd"
## Reuse the arena movie probe unchanged after attaching the dev scene. Extract stills
## from the 60 Hz recording by frame (a hit stop can hold a single tick for many frames).


func _ready() -> void:
	process_priority = 60
	var scene: PackedScene = load("res://dev/n38_spar/spar.tscn")
	game = scene.instantiate() as ArenaGame
	add_child(game)
	for h: ArenaHook in game.session.stage.hooks:
		if h is SparHook:
			hook = h
