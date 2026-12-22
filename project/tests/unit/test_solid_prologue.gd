extends GutTest
## --solid-n44 in the prologue: its stages keep the old contact unless the flag says `all`, and with
## the new one a retry of the ranged fight never starts across the yard from the pistol.

var _had: Dictionary[StringName, bool] = {}


func before_all() -> void:
	for id: StringName in InputMap.get_actions():
		_had[id] = true


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _had.has(id):
			InputMap.erase_action(id)


func _prologue() -> PrologueGame:
	var game: PrologueGame = (
		(load("res://boot/prologue/prologue.tscn") as PackedScene).instantiate() as PrologueGame
	)
	add_child(game)
	game.boot()
	return game


## Where a retry of the ranged fight puts him, the pistol lying at `gun`.
func _retry(flag_value: String, gun: Vector2) -> Array[Vector2]:
	LaunchArgs.parse(["--solid-n44=" + flag_value])
	var game: PrologueGame = _prologue()
	var battle: PrologueBattle = game.encounter.battle
	var from: Vector2 = Vector2(41.0, 31.0)
	game.stage.arena.rivet.pos = from
	battle.enter(game.stage, game.encounter.patrol, 1)
	battle.set("_pistol_at", gun)
	battle.pistol.mark(game.stage.pilot.carry, gun, 2)
	battle.enter(game.stage, game.encounter.patrol, 3)
	var out: Array[Vector2] = [from, game.stage.arena.rivet.pos]
	game.release()
	game.free()
	LaunchArgs.parse()
	return out


func test_a_retry_never_starts_him_across_the_yard_from_the_pistol() -> void:
	var gun: Vector2 = Vector2(32.45, 21.0)
	var solid: Array[Vector2] = _retry("all", gun)
	assert_lt(solid[1].distance_to(gun), PrologueBattle.FAR_GUN_M, "far: beside the pistol")
	var near: Array[Vector2] = _retry("all", Vector2(38.0, 30.0))
	assert_eq(near[1], near[0], "near: where he stood")
	var old: Array[Vector2] = _retry("on", gun)
	assert_eq(old[1], old[0], "the old contact keeps the old start")


func _prologue_solid(flags: PackedStringArray) -> bool:
	LaunchArgs.parse(flags)
	var game: PrologueGame = _prologue()
	var solid: bool = game.stage.arena.solid != null
	game.release()
	game.free()
	LaunchArgs.parse()
	return solid


func test_the_prologue_keeps_the_old_contact_unless_the_flag_says_all() -> void:
	assert_false(_prologue_solid(["--solid-n44=on"]), "on: street fights only")
	assert_true(_prologue_solid(["--solid-n44=all"]), "all: there too")
	assert_false(_prologue_solid(["--solid-n44=off"]))
	LaunchArgs.parse(["--solid-n44=on"])
	assert_not_null(SolidBodies.make(), "a street fight")
	LaunchArgs.parse(["--solid-n44=all"])
	assert_not_null(SolidBodies.make(), "all is on in a street fight too")
	LaunchArgs.parse()
