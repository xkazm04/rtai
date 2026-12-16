extends RefCounted
## Carriage-relative runner simulation, one step per 60 Hz host tick.

const Retrieval := preload("retrieval.gd")
const Route := preload("route.gd")
const Command := preload("command.gd")
const CELLS := 10
const LIFT := 3
const VENT := 76
const PULSE := 13
const STRAFE := 5.26

var link := Retrieval.new()
var rewind := preload("rewind.gd").new()
var course := Route.new()
var tick: int
var meters: float
var aim: Vector2
var direction := Vector3.FORWARD
var speed := 4.85
var slide: float
var eye := Vector3(0, 1.93, 0)
var jump: float
var rise: float
var landing: int
var hurt: int
var tagged: int
var combo: int
var best: int
var hp := 100
var cells := CELLS
var cooldown: int
var vent: int
var beam_end: Vector3
var focus: Route.Flight
var struck: Route.Flight
var pulses: int
var hits: int
var repairs: int
var restored: int
var opened: int
var panel: Route.Gate
var moved: bool
var leaps: int
var bumps: int
var chain_age: int
var outcome: StringName = &""
var _jump_buffer: int


func advance(cmd: Command) -> void:
	tick += 1
	_walk(cmd)
	_jump(cmd)
	course.animate(meters, tick / 60.)
	_gate()
	_track(cmd)
	_magnet(cmd)
	if hp == 0 or meters >= Route.FINISH:
		outcome = &"loss"


func _walk(cmd: Command) -> void:
	speed = move_toward(speed, 4.85 - cmd.motion.y * 1.21, .06)
	meters += speed / 60.
	slide = move_toward(slide, cmd.motion.x * STRAFE, .83)
	eye.x = clampf(eye.x + slide / 60., -1.67, 1.67)


func _jump(cmd: Command) -> void:
	landing = maxi(0, landing - 1)
	_jump_buffer = 8 if cmd.hop else maxi(0, _jump_buffer - 1)
	if jump == 0. and _jump_buffer > 0:
		_jump_buffer = 0
		leaps += 1
		rise = 5.95
	if jump > 0. or rise > 0.:
		jump = maxf(0., jump + rise / 60.)
		rise -= 14.8 / 60.
		if jump == 0.:
			rise = 0.
			landing = 10
	var bob := sin(meters * 2.52) * .021 * (1. - smoothstep(0., .5, jump))
	eye.y = 1.93 + jump + bob - .057 * sin(landing * .314)
	if cmd.calm:
		eye.y = 1.93 + jump


func _gate() -> void:
	hurt = maxi(0, hurt - 1)
	chain_age = maxi(0, chain_age - 1)
	if chain_age == 0:
		combo = 0
	var gate := course.closest_gate()
	if not gate or gate.marker > meters:
		return
	gate.passed = true
	if gate.collides(eye.x, jump):
		hp = maxi(0, hp - 22)
		hurt = 36
		bumps += 1
		combo = 0


func _track(cmd: Command) -> void:
	aim += cmd.aim * (.54 if cmd.stick and focus else 1.)
	aim.x = clampf(aim.x, -1.23, 1.23)
	aim.y = clampf(aim.y, -.67, .88)
	direction = Vector3(sin(aim.x) * cos(aim.y), sin(aim.y), -cos(aim.x) * cos(aim.y))
	focus = course.acquire(eye, direction, .054 if cmd.stick else .027)
	panel = course.panel_lock(eye, direction)


func _magnet(cmd: Command) -> void:
	cooldown = maxi(0, cooldown - 1)
	if link.live:
		var relay := course.flights[-1]
		link.step(eye, direction, relay.position, cmd.pulse)
		focus = relay if link.drawing else null
		panel = null
		if link.progress == Retrieval.TICKS:
			outcome = &"win"
	elif vent > 0:
		vent = rewind.turn(vent, cmd.wind, tick)
		if vent == 0:
			cells = CELLS
	elif cooldown == 0 and (cmd.pulse or (cmd.lift and panel and cells >= LIFT)):
		cooldown = PULSE
		moved = cmd.lift and panel and cells >= LIFT
		rewind.spend(moved)
		if moved:
			_open()
		else:
			cells -= 1
			pulses += 1
			struck = focus
			beam_end = eye + direction * Route.RANGE
			if struck:
				_hit()
		if cells == 0:
			vent = VENT
	elif cells < CELLS:
		cells = rewind.idle(cells)


func _open() -> void:
	cells -= LIFT
	opened += 1
	panel.passed = true
	panel.retract = 20
	beam_end = panel.panel(meters)
	struck = null


func _hit() -> void:
	hits += 1
	struck.blink = 11
	struck.layers = maxi(0, struck.layers - (2 if rewind.amplified else 1))
	beam_end = struck.position
	if struck.layers > 0:
		return
	chain_age = 198
	combo += 1
	best = maxi(best, combo)
	if struck.kind == &"relay":
		if tagged < Route.NEED:
			outcome = &"loss"
		else:
			# An early unlock lowers the final stack to clear the core's path.
			var gate := course.closest_gate()
			if gate and gate == course.gates[-1]:
				gate.passed = true
				gate.retract = 20
			link.live = true
			link.step(eye, direction, struck.position, true)
			vent = 0
	elif struck.kind == &"boost":
		restored = mini(100 - hp, 27)
		hp += restored
		repairs += 1
		cells = CELLS
	else:
		tagged += 1


func report() -> Dictionary:
	return {
		"meters": roundi(meters),
		"health": hp,
		"tags": tagged,
		"chain": best,
		"jumps": leaps,
		"bumps": bumps,
		"pulses": pulses,
		"hits": hits,
		"boosts": repairs,
		"opened": opened,
		"return": link.progress,
		"relay_layers": course.flights[-1].layers
	}
