extends "res://dev/n40_roam/roam_probe.gd"
## n45 souls-feel: Rivet stands in the city as a normal start leaves him, every soul still
## locked, and the keys 2, 3 and 4 go down a second apart. What the game says to that.
##   node tools/dev/run.mjs project/dev/souls_feel/souls_city.tscn --roam-take=still
##     --roam-seconds=6

const FIRST: int = 90
const APART: int = 60


class Keys:
	extends InputSource
	var inner: InputSource
	var actions: PlayerActions

	func sample(tick: int) -> TickInput:
		var word: TickInput = inner.sample(tick)
		@warning_ignore("integer_division")
		var nth: int = (tick - FIRST) / APART
		if tick < FIRST or nth > 2 or (tick - FIRST) % APART > 4:
			return word
		var key: int = 1 << actions.bit(GhostNumberKeys.ACTIONS[nth + 1])
		return TickInput.new(word.buttons | key, word.move_x, word.move_y)


func _ready() -> void:
	super._ready()
	if _stage == null:
		return
	var keys: Keys = Keys.new()
	keys.inner = _input
	keys.actions = _stage.pilot.actions
	_world.loop().set_input(keys)


func _exit_tree() -> void:
	if _stage != null:
		var ghost: GhostDeploy = _stage.pilot.ghosts.deploy
		Log.info("souls-feel", "city: 3 presses, %d said no" % ghost.refusals)
