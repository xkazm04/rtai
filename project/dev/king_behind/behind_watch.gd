class_name BehindWatch
extends Node
## Counts, on every tick of a boss fight as it is drawn, who is on the wrong side of a car. Judged
## from outside: the car by its card's own pixels (OrderCards), a body by a box on the screen
## (SeenWatch), who is nearer by the car's edge on the line through his feet (OrderTally).

## Width and height of each boss's drawing, m of screen, from where his feet are drawn.
const BOSS_M: Dictionary[StringName, Vector2] = {
	&"king": Vector2(2.0, 3.2),
	&"kronk": Vector2(4.8, 6.2),
	&"servo": Vector2(3.0, 3.0),
	&"torque": Vector2(1.3, 2.2)
}
const MAN_M: Vector2 = Vector2(0.9, 1.8)
## Hidden enough to matter: a third of a man, a seventh of a boss (his crown and one arm).
const MAN_SHARE: float = 0.33
const BOSS_SHARE: float = 0.14
const CAR_SHARE: float = 0.05
## No car farther than this from the boss (m) meets his drawing.
const NEAR_M: float = 11.0
## Ticks of a wind-up that must be hidden before it counts.
const LONG: int = 10

var game: ArenaGame = null
## kind "who|front" -> ticks; a tick counts once for one body and one car.
var out: Dictionary[String, int] = {}
## [tick, who, front or behind, share, winding up]
var rows: Array[Array] = []
var ticks: int = 0
var windups: int = 0
var wind_wrong: int = 0
## Wind-ups whose upper half a car hides that truly stands before him.
var wind_hidden: int = 0
var _boss: BossHook = null
var _cards: OrderCards = OrderCards.new()
var _drawn: VehicleStageCards = null
var _view: BossView = null
var _run: Vector3i = Vector3i.ZERO
var _last: int = -1


func _ready() -> void:
	process_priority = 1100
	for h: ArenaHook in game.session.stage.hooks:
		_boss = h as BossHook if h is BossHook else _boss


func _process(_delta: float) -> void:
	var tick: int = game.session.tick()
	if tick == _last or _boss == null or not _found():
		return
	_last = tick
	ticks += 1
	_cards.bind(_drawn.cards)
	var layer: Node = game.view.print_stage.actor_layer()
	var f: BossFight = _boss.fight
	var wind: bool = f.state == BossFight.State.WINDUP
	var bad: Vector2i = Vector2i.ZERO
	var rigs: Array[CutRig] = RigDepthSort.seen_on(layer)
	for k: int in _cards.count():
		var now: Vector2i = Vector2i.ZERO
		if _cards.at(k).distance_to(f.body.pos) < NEAR_M:
			now = _boss_pair(tick, k)
		bad = Vector2i(maxi(bad.x, now.x), maxi(bad.y, now.y))
		for rig: CutRig in rigs:
			if rig.actor_id == f.body.id or rig.dead:
				continue
			_man(tick, k, rig)
	_wind(wind, bad)


func _found() -> bool:
	if _drawn == null or _view == null:
		for c: Node in game.view.print_stage.actor_layer().get_children():
			_drawn = c as VehicleStageCards if c is VehicleStageCards else _drawn
			_view = c as BossView if c is BossView else _view
	return _drawn != null and _view != null and _drawn.on()


func _wind(wind: bool, bad: Vector2i) -> void:
	if wind:
		_run += Vector3i(1, bad.x, bad.y)
		return
	if _run.x > 0:
		windups += 1
		wind_wrong += int(_run.y >= LONG)
		wind_hidden += int(_run.z >= LONG)
	_run = Vector3i.ZERO


func _car_z(k: int) -> int:
	var node: CanvasItem = _drawn.cards.under if _cards.under(k) else _drawn.cards._node
	return RigDepthSort.eff_z(node)


func _hull(k: int) -> DoctorThing:
	for b: VehicleBody in game.session.stage.cars():
		if b.pos.distance_to(_cards.at(k)) < 1.0:
			return DoctorThing.car("car", b.art, b.pos, b.head)
	return null


func _metres(n: Node2D) -> Vector2:
	return _drawn.cards.to_local(n.global_position) / SimConst.PX_PER_M


## x: 1 = he is painted on the wrong side of car `k`; y: 1 = the car rightly hides his upper half.
func _boss_pair(tick: int, k: int) -> Vector2i:
	var car: DoctorThing = _hull(k)
	var f: BossFight = _boss.fight
	if car == null:
		return Vector2i.ZERO
	var size: Vector2 = BOSS_M[f.spec.id]
	var feet: Vector2 = f.body.pos
	var z: int = RigDepthSort.eff_z(_view)
	for rig: CutRig in RigDepthSort.seen_on(_drawn.get_parent()):
		if rig.actor_id == f.body.id:
			feet = _metres(rig)
			z = RigDepthSort.eff_z(rig)
	var on_car: bool = f.moves is KingMoves and KingBeats.riding(f)
	if on_car:  # he is drawn on the roof (measured on film: his crown is 4.7 m over his point)
		feet.y -= KingCarStack.ROOF_M
	var box: Rect2 = Rect2(feet - Vector2(size.x * 0.5, size.y), size)
	var share: float = _cards.share(k, box)
	var side: int = _side(car, f.body.pos) if not on_car else _side_hull(car, f)
	if on_car:
		_throne(tick, k, car, side)
	var over: bool = z > _car_z(k)
	if share >= BOSS_SHARE and side != 0 and over != (side > 0):
		_note(tick, "boss", side, share)
		return Vector2i(1, 0)
	var top: Rect2 = Rect2(box.position, Vector2(box.size.x, box.size.y * 0.5))
	return Vector2i(0, int(side < 0 and _cards.share(k, top) >= MAN_SHARE))


func _man(tick: int, k: int, rig: CutRig) -> void:
	var car: DoctorThing = _hull(k)
	var at: Vector2 = _metres(rig)
	if car == null or at.distance_to(car.pos) > 6.0:
		return
	var share: float = _cards.share(k, Rect2(at - Vector2(MAN_M.x * 0.5, MAN_M.y), MAN_M))
	var side: int = _side(car, at)
	if share < MAN_SHARE or side == 0 or (RigDepthSort.eff_z(rig) > _car_z(k)) == (side > 0):
		return
	var rivet: bool = rig.actor_id == game.session.stage.arena.rivet.id
	_note(tick, "rivet" if rivet else "helper", side, share)


## The King's car against a parked one: a grid over its floor and its roof.
func _throne(tick: int, k: int, car: DoctorThing, side: int) -> void:
	var f: BossFight = _boss.fight
	var x: Vector2 = KingBeats.car_dir(f)
	var up: Vector2 = Vector2(0.0, ViewMode.shared().lift_px(KingCarStack.ROOF_M).y)
	var hit: int = 0
	var back: Transform2D = _cards._cards._xfs[k].affine_inverse()
	for i: int in 9:
		for j: int in 5:
			var at: Vector2 = Vector2(i / 8.0 - 0.5, j / 4.0 - 0.5) * KingHull.CAR * 1.9
			var p: Vector2 = f.body.pos + x * at.x + x.orthogonal() * at.y
			for h: float in [0.0, 1.0] as Array[float]:
				hit += int(_cards._solid(k, back * (p * SimConst.PX_PER_M + up * h)))
	var over: bool = RigDepthSort.eff_z(_view) > _car_z(k)
	if hit / 90.0 >= CAR_SHARE and side != 0 and over != (side > 0) and car != null:
		_note(tick, "his car", side, hit / 90.0)


func _note(tick: int, who: String, side: int, share: float) -> void:
	var key: String = "%s %s" % [who, "before" if side > 0 else "behind"]
	out[key] = out.get(key, 0) + 1
	var wind: bool = _boss.fight.state == BossFight.State.WINDUP
	rows.append([tick, key, snappedf(share, 0.01), int(wind)])


## 1: feet nearer than the car, -1: past its far edge, 0: beside it.
static func _side(car: DoctorThing, feet: Vector2) -> int:
	var edge: Vector2 = OrderTally.edges(car, feet.x)
	return int(feet.y > edge.y) - int(feet.y < edge.x)


## The same for the King's long car, on the line the two share.
static func _side_hull(car: DoctorThing, f: BossFight) -> int:
	var own: DoctorThing = DoctorThing.car("king", 0, f.body.pos, KingBeats.car_dir(f))
	own.half = KingHull.CAR
	var x: float = clampf(car.pos.x, own.pos.x - 2.0, own.pos.x + 2.0)
	x = (x + clampf(own.pos.x, car.pos.x - 2.0, car.pos.x + 2.0)) * 0.5
	var mine: Vector2 = OrderTally.edges(own, x)
	var its: Vector2 = OrderTally.edges(car, x)
	var side: int = int(mine.x > its.y - 0.1) - int(mine.y < its.x + 0.1)
	return side if side != 0 else int(signf(own.pos.y - car.pos.y))  # they touch
