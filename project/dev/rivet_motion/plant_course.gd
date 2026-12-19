extends ArenaGame
## Standard pad, no weapon. Follow a figure eight, stop, reverse and roll to guard.

var _first: int = -1


func _ready() -> void:
	super._ready()
	session.stage.arena.gun = null
	session.stage.arena.rivet.weapon = &""
	session.world.loop().set_input(Course.new(session.actions))


func _process(_delta: float) -> void:
	super._process(0.0)
	if session.stage.pilot.guard != null and session.stage.pilot.guard.up() and _first < 0:
		_first = session.tick()
		Log.info("plant", "guard active at %d" % _first)
	if session.tick() > 425:
		_quit()


class Course:
	extends InputSource
	var actions: PlayerActions

	func _init(p_actions: PlayerActions) -> void:
		actions = p_actions

	func sample(tick: int) -> TickInput:
		var t: float = tick * TAU / 198.0
		var dir: Vector2 = Vector2(cos(t), cos(t * 2.0)).normalized()
		var speed: float = 0.68
		if tick >= 198:
			dir = Vector2(1, 1).normalized() if tick < 270 else Vector2(-1, -1).normalized()
			speed = 0.0 if tick >= 248 and tick < 270 else 1.0
		if tick >= 308:
			dir = Vector2(-1, 1).normalized() if tick < 344 else Vector2(1, -1).normalized()
		var bits: int = PlayerCommand.pack_aim(dir, actions, 8.0)
		if tick >= 198 and tick < 366 and speed > 0.0:
			bits |= 1 << actions.bit(&"sprint")
		if tick == 366:
			bits |= 1 << actions.bit(&"roll")
		if tick >= 380:
			bits |= 1 << actions.bit(&"guard")
			speed = 0.0
		var move: Vector2 = dir * speed * TickInput.AXIS_MAX
		return TickInput.new(bits, roundi(move.x), roundi(move.y))
