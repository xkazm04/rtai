extends RefCounted
## Point orders are identical to the ones issued by tapping a deck or a station.
var _deck: int = -1
var _step: int = 0
var _hold: int = 0


func read(s: SilentRun06) -> SilentIntent06:
	var cmd := SilentIntent06.new()
	if _deck != s.sector:
		_deck = s.sector
		_step = 0
		_hold = 62 if _deck == 0 else 21
	cmd.quick = _deck == 2 and _step == 7 and s.runner.at.x < -4.13
	if _deck == 2 and s.operating == 1:
		cmd.quick = true
	if s.recall.age == 0:
		_hold = 116
	cmd.survey = _deck == 1 and s.age >= 32 and s.age <= 134
	if _hold > 0:
		_hold -= 1
		return cmd
	if s.operating >= 0 or not s.runner.route.is_empty():
		return cmd
	match _deck:
		0:
			_apron(cmd)
		1:
			_files(cmd)
		2:
			_crane(cmd)
	_step += 1
	return cmd


func _apron(cmd: SilentIntent06) -> void:
	match _step:
		0:
			cmd.walk_to = Vector2(8.57, 5.19)
		1:
			cmd.walk_to = Vector2(8.64, .254)
		2:
			cmd.ping = true
			cmd.lure_at = Vector2(-1.88, -4.41)
			_hold = 38
		_:
			cmd.request = 0


func _files(cmd: SilentIntent06) -> void:
	match _step:
		0:
			cmd.walk_to = Vector2(12.99, 4.09)
		1:
			cmd.request = 0
		2:
			cmd.ping = true
			cmd.lure_at = Vector2(2.54, 5.71)
			_hold = 34
		3:
			cmd.walk_to = Vector2(3.9, -4.24)
		4:
			cmd.walk_to = Vector2(-2.39, -3.64)
		5:
			cmd.request = 1
		6:
			cmd.ping = true
			cmd.lure_at = Vector2(-5.41, -3.61)
			_hold = 31
		7:
			cmd.walk_to = Vector2(-4.65, -11.99)
		_:
			cmd.request = 2


func _crane(cmd: SilentIntent06) -> void:
	match _step:
		0:
			cmd.request = 1
		1:
			cmd.walk_to = Vector2(6.39, 3.54)
		2:
			cmd.walk_to = Vector2(-2.75, 2.52)
		3:
			cmd.walk_to = Vector2(-3.17, -2.74)
		4:
			cmd.ping = true
			cmd.lure_at = Vector2(4.47, -2.963)
			_hold = 29
		5:
			cmd.walk_to = Vector2(-2.58, -8.32)
		_:
			cmd.request = 0
