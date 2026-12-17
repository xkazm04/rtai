class_name DockFront08
extends RefCounted
## Both the playtest commander and the player use the same purse, command
## surface, build timers, contested pumps and shot rules.
const R = DockPiece08.Role
const END: int = 60 * 105
const CAP: int = 15
const PRICE: Array[int] = [45, 70, 65, 0]
const LIMIT: int = 4
var tick: int = 0
var units: Array[DockPiece08] = []
var grid := DockLanes08.new()
var money: int = 125
var silenced: int = 0
var taken: Array[int] = [0, 0]
var pumps: Array[int] = [0, 0]
var order_count: int
var recruits: int
var shelters: int
var pulses: int
var kills: int
var losses: int
var scraps: int
var prevented: int
var placed: Vector2 = Vector2.INF
var issued: int = -500
var approach: int
var warning: int
var wave: int
var banner: StringName
var until: int
var bench: Array[int] = []
var lead: int
var outcome: StringName
var fire := DockFire08.new()
var ops := DockOrders08.new()
var battery := preload("res://dev/field/dock/battery.gd").new()
var _enemy := DockAssault08.new()


func _init() -> void:
	@warning_ignore("return_value_discarded")
	put(R.FORGE, Vector2(90, 385))
	@warning_ignore("return_value_discarded")
	put(R.RADIO, Vector2(1195, 385))
	for y: int in DockLanes08.ROUTES:
		@warning_ignore("return_value_discarded")
		put(R.WALL, Vector2(364, y))
		put(R.SCOUT, Vector2(323, y - 16)).selected = true
		put(R.SCOUT, Vector2(278, y + 15)).selected = true
		@warning_ignore("return_value_discarded")
		put(R.MARINE, Vector2(623, y + 20))
	put(R.BREACH, Vector2(220, 378)).selected = true
	@warning_ignore("return_value_discarded")
	put(R.MARINE, Vector2(840, 234))
	@warning_ignore("return_value_discarded")
	put(R.MARINE, Vector2(874, 521))
	@warning_ignore("return_value_discarded")
	put(R.TRUCK, Vector2(1020, 380))
	grid.rebuild(units)


func put(kind: DockPiece08.Role, point: Vector2) -> DockPiece08:
	var p := DockPiece08.new(units.size(), kind, point)
	p.lane = clampi(roundi((point.y - 230.) / 150.), 0, 2)
	units.append(p)
	return p


func living(i: int) -> bool:
	return i >= 0 and i < units.size() and units[i].hp > 0


func force_size() -> int:
	var n: int = 0
	for p: DockPiece08 in units:
		if p.selectable():
			n += 1
	return n


func notice(line: StringName, frames: int = 135) -> void:
	banner = line
	until = tick + frames


func _pumps() -> void:
	for i: int in 2:
		var control: int = 0
		for p: DockPiece08 in units:
			if p.hp <= 0 or not p.mobile():
				continue
			if p.at.distance_squared_to(DockLanes08.PUMPS[i]) < 88. * 88.:
				control += -1 if p.hostile() else 1
		if control:
			taken[i] = clampi(taken[i] + signi(control), -132, 132)
		if absi(taken[i]) == 132:
			if pumps[i] != signi(taken[i]) and taken[i] > 0:
				notice(&"DOCK__CAPTURE")
			pumps[i] = signi(taken[i])
		elif not taken[i]:
			pumps[i] = 0
		if pumps[i] > 0:
			scraps += 1


func advance() -> void:
	if outcome:
		return
	tick += 1
	ops.produce(self)
	_pumps()
	if tick % 60 == 0:
		money += 3 + pumps.count(1) * 4
	_enemy.assault(self)
	battery.guard(self)
	fire.step(self)
	for p: DockPiece08 in units:
		if p.hp > 0:
			_turn(p)
	_separate()
	if not living(0) or tick >= END:
		outcome = &"loss"
	elif not living(1):
		outcome = &"win"


func _turn(p: DockPiece08) -> void:
	if p.stun > tick or p.role == R.WALL or p.role in [R.FORGE, R.RADIO]:
		return
	if p.rest > 0:
		p.rest -= 1
	if not p.queued.is_empty():
		p.resume_orders(self)
	if p.hostile():
		_enemy.steer(self, p)
	elif living(p.focus):
		if p.reaches(units[p.focus]):
			p.path.clear()
		elif p.path.is_empty() or tick % 42 == p.id % 42:
			grid.order(p, units[p.focus].at)
	if not p.path.is_empty():
		p.walk(tick, grid)
	if p.rest <= 0:
		fire.attack(self, p)


func _separate() -> void:
	for p: DockPiece08 in units:
		if p.hp <= 0 or not p.mobile():
			continue
		for i: int in range(p.id + 1, units.size()):
			var q: DockPiece08 = units[i]
			if q.hp <= 0 or not q.mobile():
				continue
			var moving: bool = not (p.path.is_empty() and q.path.is_empty())
			var reach: float = p.radius() + q.radius()
			reach = reach * .941 if moving else reach + 4.
			var drift: Vector2 = p.at - q.at
			if drift.length_squared() >= reach * reach:
				continue
			var axis: Vector2 = drift.normalized() if not drift.is_zero_approx() else Vector2.UP
			var correction: Vector2 = axis * minf((reach - drift.length()) * .51, 2.)
			if grid.allowed(p.at + correction):
				p.at += correction
			if grid.allowed(q.at - correction):
				q.at -= correction


func report() -> Dictionary:
	return {
		"forge": maxi(0, units[0].hp),
		"radio": maxi(0, units[1].hp),
		"kills": kills,
		"losses": losses,
		"orders": order_count,
		"wave": wave + 1,
		"deployed": recruits,
		"sentries": shelters,
		"emp": pulses,
		"blocked": prevented,
		"pump_ticks": scraps,
		"salvos": battery.salvos,
		"shielded": battery.absorbed,
		"pumps": pumps.count(1),
		"stock": money
	}
