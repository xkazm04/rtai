class_name ArenaLookPlace
extends Node
## d40 gfx (verdict 2026-12-14, shared call 1): the boss arena draws without the n39 look unless
## `--look-n39=on` names it (LookN39.set_place_off). Under the look the King duel's p99 went
## 10.9 -> 24.9 ms; the city, the gauntlet and every other place keep the look. Mounted first in
## the arena scene, so every shadow and floor made after it takes the answer; leaving the arena
## (the test menu changes scenes in one process) gives the next place its own default back.


## Mounts the rule under the arena's root `game` (before its view is built).
static func attach(game: Node) -> void:
	var p: ArenaLookPlace = ArenaLookPlace.new()
	p.name = "LookPlace"
	game.add_child(p)


func _enter_tree() -> void:
	LookN39.set_place_off(true)


func _exit_tree() -> void:
	LookN39.set_place_off(false)
