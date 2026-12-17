extends RefCounted
## Point orders are identical to the ones issued by tapping a deck or a station.
var slot: int = -1
var target: int = -1
var cursor := Vector2.INF
var _study: int = 0
var _deck: int = -1
var _step: int = 0
var _hold: int = 0


func read(s: SilentRun06) -> SilentIntent06:
	var cmd := SilentIntent06.new()
	slot = -1
	target = -1
	cursor = Vector2.INF
	if _deck != s.sector:
		_deck = s.sector
		_step = 0
		_hold = 32 if _deck == 0 else 21
	var rush := _step <= 1 or (_step == 10 and s.runner.at.x < -4.13)
	cmd.quick = _deck == 2 and (rush or s.operating == 1)
	_hold = 116 if s.recall.age == 0 else _hold
	cmd.survey = _survey(s)
	if s.orders.busy() or s.orders.available <= 0.:
		return cmd
	if _hold > 0:
		_hold -= 1
		return cmd
	if s.watch.danger > 0 and s.orders.can_act() and s.orders.shot.nearest(s) >= 0:
		_engage(s, cmd)
		return cmd
	if s.operating >= 0 or not s.runner.route.is_empty() or s.runner.target >= 0:
		return cmd
	match _deck:
		0:
			_apron(cmd)
		1:
			_files(cmd)
		2:
			_crane(cmd)
	return _commit(s, cmd)


func _engage(s: SilentRun06, cmd: SilentIntent06) -> void:
	var plan: int = 36 if s.orders.rounds == s.orders.CLIP else 0
	if _study >= plan + 26:
		_study = 0
		cmd.fire = true
		return
	slot = 4 if _study < plan else 0
	if slot == 0:
		target = s.orders.shot.nearest(s)
	_study += 1


func _survey(s: SilentRun06) -> bool:
	if _deck != 1:
		return false
	if _step in [2, 6] and (s.press >= 64 or s.roof.marks[0 if _step == 2 else 1].done):
		return true
	return (s.age >= 32 and s.age <= 134) or (_step in [3, 7] and s.watch.echo_age > 64)


func _commit(s: SilentRun06, cmd: SilentIntent06) -> SilentIntent06:
	var preview: bool = (
		(_deck == 0 and _step in [0, 3, 4])
		or (_deck == 1 and _step in [1, 2, 3, 6])
		or (_deck == 2 and _step in [1, 2, 6, 8])
	)
	if preview and _study < 31:
		_hold = 0
		_study += 1
		if cmd.ping:
			cursor = cmd.lure_at
			slot = 2
		elif cmd.end_turn:
			slot = 4
		elif cmd.fire or cmd.ambush:
			target = s.orders.shot.nearest(s)
			slot = 1 if cmd.ambush else 0
		else:
			cursor = s.roof.marks[cmd.request].at if cmd.request >= 0 else cmd.walk_to
		var review := SilentIntent06.new()
		review.quick = cmd.quick
		review.survey = cmd.survey
		return review
	if _deck == 1 and cmd.ping:
		cmd.survey = true
	_study = 0
	_step += 1
	return cmd


func _apron(cmd: SilentIntent06) -> void:
	match _step:
		0:
			cmd.walk_to = Vector2(8.57, 5.19)
		1:
			cmd.walk_to = Vector2(8.64, .254)
		2:
			cmd.walk_to = Vector2(6.46, -1.43)
		3:
			cmd.ambush = true
			_hold = 14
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
			cmd.walk_to = Vector2(6.84, 7.44)
		1:
			cmd.fire = true
			_hold = 16
		2:
			cmd.request = 1
		3:
			cmd.walk_to = Vector2(6.39, 3.54)
		4:
			cmd.walk_to = Vector2(-2.75, 2.52)
		5:
			cmd.walk_to = Vector2(-3.17, -2.74)
		6:
			cmd.end_turn = true
		7:
			cmd.ping = true
			cmd.lure_at = Vector2(4.47, -2.963)
			_hold = 29
		8:
			cmd.walk_to = Vector2(-2.58, -8.32)
		_:
			cmd.request = 0
