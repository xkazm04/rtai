class_name DockOrders08
extends RefCounted
## Command policy is shared by mouse, pad and pilot. A rejected build never
## takes resources or changes selection.
enum Card { PAIR, CANNON, GUN, EMP, RALLY }
const R = DockPiece08.Role
const TIME: Array[int] = [135, 192]
const REBOOT: int = 1020
const WAYPOINTS: int = 6
var forge := preload("res://dev/field/dock/forge.gd").new()
var armed: int = -1
var flash: int = -1
var last_buy: int = -1
var emp := Vector2.ZERO
var discharge: int = -200


func pick(s: DockFront08, point: Vector2, allied: bool) -> int:
	var chosen: int = -1
	var score: float = INF
	for p: DockPiece08 in s.units:
		if p.hp <= 0 or p.hostile() == allied or (allied and not p.selectable()):
			continue
		var distance: float = p.center().distance_to(point)
		if p.role == R.RADIO:
			for i: int in 2:
				var gun: Vector2 = s.battery.post(s, i) - Vector2(0, 24)
				if gun.distance_squared_to(point) < 33. * 33.:
					distance = 0.
		if distance < maxf(29., p.radius() + 10.) and distance < score:
			chosen = p.id
			score = distance
	return chosen


func choose(s: DockFront08, bounds: Rect2, add: bool = false) -> int:
	var count: int = 0
	var box: Rect2 = bounds.abs().grow(4)
	for p: DockPiece08 in s.units:
		if not p.selectable():
			continue
		p.selected = box.has_point(p.center()) or (add and p.selected)
		if p.selected:
			count += 1
	armed = -1
	return count


func all(s: DockFront08) -> void:
	@warning_ignore("return_value_discarded")
	choose(s, Rect2(0, 0, 1280, 800))


func select_one(s: DockFront08, id: int, add: bool = false) -> void:
	for p: DockPiece08 in s.units:
		if p.id == id:
			p.selected = p.selectable() and (not add or not p.selected)
		elif not add:
			p.selected = false
	armed = -1


func group(s: DockFront08) -> Array[DockPiece08]:
	var chosen: Array[DockPiece08] = []
	for p: DockPiece08 in s.units:
		if p.selectable() and p.selected:
			chosen.append(p)
	return chosen


func issue(s: DockFront08, point: Vector2, mark: int = -1, append: bool = false) -> void:
	var troops: Array[DockPiece08] = group(s)
	if troops.is_empty():
		s.notice(&"DOCK__SELECT")
		return
	if mark != -1 and (not s.living(mark) or not s.units[mark].hostile()):
		return
	if append:
		for troop: DockPiece08 in troops:
			if troop.queued.size() >= WAYPOINTS:
				s.notice(&"DOCK__PLAN_FULL")
				return
		s.notice(&"DOCK__PLAN", 88)
	s.placed = point
	s.issued = s.tick
	s.order_count += 1
	var rows: int = mini(5, troops.size())
	var mid: float = .5 * (rows - 1)
	for i: int in troops.size():
		var p := troops[i]
		var col: int = floori(float(i) / rows)
		var dy: float = (i % rows - mid) * 41.
		var dest: Vector2 = point + Vector2(-51 * col, dy)
		if mark >= 0:
			dest = s.units[mark].at
		p.route(s, dest, mark, append)


func cost(s: DockFront08, card: int) -> StringName:
	if card < 0 or card > Card.EMP:
		return &"DOCK__CANCEL"
	if card == Card.EMP and s.tick < s.silenced:
		return &"DOCK__RECHARGE"
	if s.money < s.PRICE[card]:
		return &"DOCK__POOR"
	if card <= Card.CANNON:
		var pending: int = s.bench.size() + s.bench.count(Card.PAIR)
		if s.force_size() + pending + (2 if card == Card.PAIR else 1) > s.CAP:
			return &"DOCK__FULL"
		if s.bench.size() >= s.LIMIT:
			return &"DOCK__QUEUE"
	return &""


func action(s: DockFront08, card: int) -> void:
	var reason: StringName = cost(s, card)
	armed = -1
	if reason:
		s.notice(reason)
		return
	flash = card
	last_buy = s.tick
	if card <= Card.CANNON:
		s.bench.append(card)
		s.money -= s.PRICE[card]
		if s.bench.size() == 1:
			s.lead = TIME[card]
		s.notice(&"DOCK__ASSEMBLING", 83)
	else:
		armed = card
		s.notice(&"DOCK__SITE" if card == Card.GUN else &"DOCK__PICK_EMP")


func buildable(s: DockFront08, site: Vector2) -> bool:
	if site.x > 790 or not s.grid.allowed(site):
		return false
	var linked: bool = site.x <= 385
	for pump: int in 2:
		if s.pumps[pump] == 1 and site.distance_to(DockLanes08.PUMPS[pump]) < 160.:
			linked = true
	for p: DockPiece08 in s.units:
		if p.hp > 0 and site.distance_to(p.at) < p.radius() + 37.:
			return false
	for box: Rect2 in s.grid.blocks:
		if box.grow(20).has_point(site):
			return false
	return linked


func place(s: DockFront08, site: Vector2) -> void:
	if armed < Card.GUN or cost(s, armed):
		return
	if armed == Card.GUN:
		if not buildable(s, site):
			s.notice(&"DOCK__NO_SITE")
			return
		s.money -= s.PRICE[Card.GUN]
		var turret: DockPiece08 = s.put(R.SENTRY, site)
		turret.rest = 65
		s.shelters += 1
		s.grid.rebuild(s.units)
		for p: DockPiece08 in s.units:
			if p.mobile() and p.hp > 0 and not p.path.is_empty():
				s.grid.order(p, p.goal)
		s.notice(&"DOCK__BUILT")
	else:
		emp = site
		discharge = s.tick
		s.silenced = s.tick + REBOOT
		s.pulses += 1
		for p: DockPiece08 in s.units:
			if p.hp > 0 and p.hostile() and p.at.distance_to(site) <= 124.:
				p.stun = s.tick + 238
		s.notice(&"DOCK__DISABLED")
	armed = -1


func produce(s: DockFront08) -> void:
	if s.bench.is_empty():
		return
	s.lead -= 1
	if s.lead > 0:
		return
	var card: int = s.bench.pop_front()
	for i: int in 2 if card == Card.PAIR else 1:
		var spawn := Vector2(158, 380 - i * 36)
		var unit: DockPiece08 = s.put(R.SCOUT if card == Card.PAIR else R.BREACH, spawn)
		s.recruits += 1
		forge.deploy(s, unit, card == Card.PAIR)
	if not s.bench.is_empty():
		s.lead = TIME[s.bench.front()]
	s.notice(&"DOCK__FRESH", 90)
