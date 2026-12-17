class_name SilentRun06
extends RefCounted
## The mission stops only at the departure crane, on contact, or at lockdown.
var roofs: Array[SilentDeck06]
var sector: int = 0
var roof: SilentDeck06
var tick: int = 0
var age: int = 0
var total: int = 0
var papers: int = 0
var orders := SilentOrders06.new()
var runner := SilentMotion06.new()
var watch := SilentWatch06.new()
var recall := SilentRecall06.new()
var via_vent: bool = false
var relayed: bool = false
var operating: int = -1
var press: int = 0
var outcome: StringName = &""
var sound: StringName = &""
var cover_ticks: int = 0
var noise: int = 0
var scanned: int = 0
var survey: bool = false


func _init(decks: Array[SilentDeck06] = []) -> void:
	roofs = decks
	if roofs.is_empty():
		roofs = preload("res://dev/field/silent/sectors.gd").new().assemble()
	_arrive()


func _arrive() -> void:
	roof = roofs[sector]
	age = 0
	var vent: bool = sector == 1 and via_vent
	runner.spawn(roof.alternate if vent else roof.entry)
	runner.tucked = roof.screened(runner.at)
	watch.prepare(roof)
	orders.arrive()
	if sector == 1 and not vent:
		watch.divert(roof, runner.at, 14.06)


func objective() -> int:
	if sector == 1:
		if papers == 2:
			return 2
		if papers == 0:
			return 1 if via_vent else 0
		return 1 if roof.marks[0].done else 0
	return 0


func advance(cmd: SilentIntent06) -> void:
	if not outcome.is_empty():
		return
	tick += 1
	age += 1
	sound = &"impact_wreck_thud" if recall.advance() else &""
	survey = cmd.survey
	if orders.busy() or orders.available <= 0.:
		if cmd.stop and orders.patrol > 0:
			runner.cancel()
		_patrol()
		return
	if cmd.stop:
		_stop()
	if operating < 0 and orders.opening(self, cmd):
		return
	var chimed: bool = _chime(cmd)
	var distance: float = runner.travelled
	runner.advance(roof, cmd, orders.available * orders.pace(cmd.quick))
	orders.walk(runner.travelled - distance, cmd.quick)
	var use: bool = runner.target >= 0 and runner.route.is_empty()
	if runner.speed > .0 or operating >= 0 or use or cmd.use or chimed:
		_scan(false)
	if outcome.is_empty() and watch.danger == 0:
		_action(cmd)


func _patrol() -> void:
	runner.speed = 0.
	runner.loud = false
	if not orders.shot.active() and orders.patrol > 0:
		_scan(true)
	if outcome.is_empty():
		orders.advance(self)


func _chime(cmd: SilentIntent06) -> bool:
	if not cmd.ping or operating >= 0 or not orders.can_act():
		return false
	if watch.throw_beacon(roof, runner.at, cmd.lure_at):
		sound = &"objective_ping"
		orders.spend()
		return true
	return false


func _scan(patrol: bool) -> void:
	if runner.tucked:
		cover_ticks += 1
	if runner.loud:
		noise += 1
	var before: float = watch.peak
	var past: int = watch.danger
	watch.advance(roof, runner, patrol)
	if watch.visible:
		scanned += 1
	if watch.lost:
		outcome = &"loss"
		sound = &"ui_back"
	elif watch.danger > 0:
		_stop()
		if past == 0:
			sound = &"servo_horn"
	elif past > 0:
		sound = &"cash_ding"
	elif before < .165 and watch.peak >= .165:
		sound = &"ui_click"


func _stop() -> void:
	recall.charge(false)
	operating = -1
	press = 0


func _action(cmd: SilentIntent06) -> void:
	if runner.speed > .1 or cmd.stop:
		_stop()
	if cmd.use and operating < 0:
		operating = roof.nearest(runner.at)
		if operating >= 0:
			runner.cancel()
	if runner.target >= 0 and runner.route.is_empty():
		operating = runner.target if roof.nearest(runner.at) == runner.target else -1
		runner.cancel()
	if operating < 0:
		return
	if not orders.can_act():
		runner.target = operating
		operating = -1
		orders.finish_turn()
		return
	var post: SilentMark06 = roof.marks[operating]
	runner.face = rotate_toward(runner.face, -PI * .5, .135)
	if post.kind == SilentMark06.Kind.RELAY:
		recall.charge(cmd.quick)
	press += 1
	if press == 1:
		sound = &"servo"
	if press >= post.duration:
		_finish(post)
		_stop()


func _finish(post: SilentMark06) -> void:
	orders.spend()
	total += 1
	sound = &"cash_ding"
	post.done = true
	match post.kind:
		SilentMark06.Kind.LIFT, SilentMark06.Kind.VENT:
			if sector == 0:
				via_vent = post.kind == SilentMark06.Kind.VENT
			sector += 1
			_arrive()
		SilentMark06.Kind.TALLY, SilentMark06.Kind.STRIP:
			papers += 1
			roof.marks[2].online = papers == 2
		SilentMark06.Kind.RELAY:
			relayed = true
			var scrapped: bool = recall.order(watch.guards, runner.at)
			watch.disabled = 283 if scrapped else 504
			watch.divert(roof, Vector2(12.68, -3.15), 22.)
			sound = &"servo_horn" if scrapped else &"cash_ding"
		SilentMark06.Kind.BOAT:
			outcome = &"win"


func report() -> Dictionary:
	var result := {
		"decks": sector + 1,
		"stations": total,
		"records": papers,
		"used_vent": via_vent,
		"distance_m": roundi(runner.travelled),
		"cover_ticks": cover_ticks,
		"burst_ticks": noise,
		"spotted_ticks": scanned,
		"relay": relayed,
		"scrapped": recall.target >= 0,
		"recall_tick": tick - recall.age if recall.target >= 0 else -1
	}
	result.merge(watch.report())
	result.merge(orders.report())
	return result
