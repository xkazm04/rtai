class_name FinaleMarks
extends Node2D
## Short accents on an already complete body track. Borrow the street's existing ink,
## never an independent emitter, screen flash, light or clock. At most one node per fall.

const END: int = 48

var _cue: FinaleCue
var _art: RobotDeathArt
var _age: int
var _impact: int
var _at: Vector2
var _baked: bool


static func make(cue: FinaleCue, full: bool) -> FinaleMarks:
	if not full or not cue.machine and cue.family in [&"impact", &"blade", &"energy"]:
		return null
	var mark: FinaleMarks = FinaleMarks.new()
	mark._cue = cue
	mark._art = RobotDeathArt.on(mark, SimConst.PX_PER_M, cue.victim)
	mark._baked = cue.weapon == &"molotov" and FinaleBody.COPS.has(cue.actor)
	return mark


func set_frame(m: FinaleMotion, age: int, centre: Vector2) -> void:
	if age >= END:
		hide()
		return
	_age = age
	_impact = m.landed
	_at = centre
	modulate.a = 1.0 - smoothstep(32.0, float(END), float(age))
	queue_redraw()


func _draw() -> void:
	if _age < 1:
		return
	var angle: Vector2 = -_cue.forward
	match _cue.family:
		&"heavy":
			if _cue.machine:
				_art.sparks(_at, angle, _age - 1, 4)
			if not _cue.fixed:
				_art.dust(Vector2.ZERO, _age - _impact, 0.6)
		&"fire":
			var cool: float = 1.0 - smoothstep(11.0, 38.0, float(_age))
			if not _baked:
				_art.flames(_at, _age, 0.86, cool * 0.84, 0.32)
			_art.smoke(_at, _age, 3, 0.12, 32)
		&"electric":
			var light: float = 1.0 - smoothstep(3.0, 15.0, float(_age))
			if light > 0.0:
				RobotShutdownFx.crackle(self, _at, 24.0, _age, light * 0.5)
			if _cue.machine:
				_art.pale = 0.55
				_art.smoke(_at, _age - 9, 2, 0.10, 28)
		&"claw":
			if not _cue.fixed:
				_art.dust(Vector2.ZERO, _age - 15, 0.38)
		&"energy":
			_art.pale = 0.65
			_art.smoke(_at, _age, 3, 0.12, 29)
		_:
			_art.sparks(_at, angle, _age - 1, 3)
