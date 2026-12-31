class_name WhoWatch
extends Node
## n45 who-nearer: beside BehindWatch, on every tick of a boss fight as it is drawn: the boss and
## the standing pieces, the soul at a wheel and whoever stands before his car, and Rivet and the
## boss. Judged from outside: a piece by its card's outline, a body by a box on the screen.

## The part of the boss's box a piece must cover, of a driver's window the body before it.
const PIECE_SHARE: float = 0.05
const CAB_SHARE: float = 0.05
## The driver as he is drawn, round his seat (m).
const CAB_M: Vector2 = Vector2(1.5, 1.5)
const COLS: int = 9
const ROWS: int = 13

var game: ArenaGame = null
## "who|what" -> ticks; a tick counts once for each.
var out: Dictionary[String, int] = {}
var rows: Array[Array] = []
var _boss: BossHook = null
var _occ: PropOcclusion = null
var _view: BossView = null
var _cars: VehicleStageCards = null
var _souls: GhostDeployView = null
var _last: int = -1
var _said: Dictionary[String, bool] = {}


func _ready() -> void:
	process_priority = 1101
	for h: ArenaHook in game.session.stage.hooks:
		_boss = h as BossHook if h is BossHook else _boss


func _process(_delta: float) -> void:
	var tick: int = game.session.tick()
	if tick == _last or _boss == null:
		return
	_last = tick
	_said.clear()
	for c: Node in game.view.print_stage.actor_layer().get_children():
		_occ = c as PropOcclusion if c is PropOcclusion else _occ
		_view = c as BossView if c is BossView else _view
		_cars = c as VehicleStageCards if c is VehicleStageCards else _cars
		_souls = c as GhostDeployView if c is GhostDeployView else _souls
	if _occ == null or _view == null:
		return
	_pieces(tick)
	_rivet(tick)
	if _souls != null and _cars != null:
		_driver(tick)


## The boss's box (m): his feet as drawn, his drawing's size; riding: with his car.
func _box() -> Rect2:
	var f: BossFight = _boss.fight
	var size: Vector2 = BehindWatch.BOSS_M.get(f.spec.id, Vector2(2.0, 3.0))
	var box: Rect2 = Rect2(f.body.pos - Vector2(size.x * 0.5, size.y), size)
	if f.moves is KingMoves and KingBeats.riding(f):
		box.position.y -= KingCarStack.ROOF_M
		box.size.y += KingCarStack.ROOF_M
	return box


func _z() -> int:
	return RigDepthSort.eff_z(_view)


func _pieces(tick: int) -> void:
	var stage: ArenaStage = game.session.stage as ArenaStage
	var again: Array[ArenaStation.Prop] = []
	for h: PropOcclusion.Hit in _occ._hits:
		again.append(h.prop)
	for s: ArenaStation in stage.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if ArenaFloorView.PROP_H_M.get(p.kind, 0.0) < PropOcclusion.MIN_H_M:
				continue
			var at: Vector2 = stage.plan.base + p.at
			if at.distance_to(_boss.fight.body.pos) > 12.0 + p.size.length():
				continue
			_piece(tick, Rect2(at - p.size * 0.5, p.size), p, again.has(p))


func _piece(tick: int, solid: Rect2, p: ArenaStation.Prop, again: bool) -> void:
	var r: Rect2 = Rect2(Ink.px(solid.position), solid.size * Ink.PX_PER_M)
	var cut: Array[PackedVector2Array] = _occ.cut_of(r, p, _occ.drawn_area(r, p))
	var f: BossFight = _boss.fight
	var box: Rect2 = _box()
	var feet: Vector2 = f.body.pos
	var over: bool = not again or _z() > _occ.z_index
	if _share(cut, box) >= PIECE_SHARE:
		if feet.y > solid.end.y and not over:
			_note(tick, "boss before a piece, under it", p.kind)
		elif feet.y < solid.position.y and over:
			_note(tick, "boss behind a piece, over it", p.kind)
	if f.moves is KingMoves and KingBeats.riding(f):
		_his_car(tick, solid, cut, over)
	for rig: CutRig in RigDepthSort.seen_on(_view.get_parent()):
		if rig.actor_id == f.body.id or rig.dead:
			continue
		var at: Vector2 = _occ.to_local(rig.global_position) / Ink.PX_PER_M
		var man: Vector2 = BehindWatch.MAN_M
		if _share(cut, Rect2(at - Vector2(man.x * 0.5, man.y), man)) < BehindWatch.MAN_SHARE:
			continue
		var on_top: bool = not again or RigDepthSort.eff_z(rig) > _occ.z_index
		if at.y > solid.end.y and not on_top:
			_note(tick, "%s before a piece, under it" % _who(rig), p.kind)
		elif at.y < solid.position.y and on_top:
			_note(tick, "%s behind a piece, over it" % _who(rig), p.kind)


## The King's car against a piece: a grid over its floor and its roof, the side by its outline on
## the line through the piece.
func _his_car(tick: int, solid: Rect2, cut: Array[PackedVector2Array], over: bool) -> void:
	var f: BossFight = _boss.fight
	var x: Vector2 = KingBeats.car_dir(f)
	var up: Vector2 = ViewMode.shared().lift_px(KingCarStack.ROOF_M) / SimConst.PX_PER_M
	var hit: int = 0
	for i: int in 90:
		var k: Vector2 = Vector2((i % 9) / 8.0 - 0.5, (floori(i / 9.0) % 5) / 4.0 - 0.5)
		var at: Vector2 = k * KingHull.CAR * 1.9
		var on: Vector2 = f.body.pos + x * at.x + x.orthogonal() * at.y + up * float(i >= 45)
		for line: PackedVector2Array in cut:
			if Geometry2D.is_point_in_polygon(on * Ink.PX_PER_M, line):
				hit += 1
				break
	if hit / 90.0 < BehindWatch.CAR_SHARE * 0.5:
		return
	var own: DoctorThing = DoctorThing.car("king", 0, f.body.pos, x)
	own.half = KingHull.CAR
	var mid: float = clampf(solid.get_center().x, f.body.pos.x - 2.0, f.body.pos.x + 2.0)
	var edge: Vector2 = OrderTally.edges(own, mid)
	if edge.x > solid.end.y and not over:
		_note(tick, "his car before a piece, under it", "")
	elif edge.y < solid.position.y and over:
		_note(tick, "his car behind a piece, over it", "")


## Whoever overlaps the boss and stands on the other side of him than he is painted.
func _rivet(tick: int) -> void:
	var f: BossFight = _boss.fight
	if f.moves is KingMoves:  # his car and he: BehindWatch and KingCarStack have it
		return
	for rig: CutRig in RigDepthSort.seen_on(_view.get_parent()):
		if rig.actor_id == f.body.id or rig.dead:
			continue
		var at: Vector2 = _occ.to_local(rig.global_position) / Ink.PX_PER_M
		var man: Rect2 = Rect2(at - Vector2(0.45, 1.8), Vector2(0.9, 1.8))
		if _box().intersection(man).get_area() < 0.3 * man.get_area():
			continue
		var front: bool = at.y > f.body.pos.y
		if front != (RigDepthSort.eff_z(rig) >= _z()):
			var side: String = "before the boss, under" if front else "behind the boss, over"
			_note(tick, "%s %s" % [_who(rig), side], "")


func _driver(tick: int) -> void:
	var cab: DentCabView = null
	for n: Node in _souls.find_children("*", "", true, false) + _cars.get_children():
		cab = n as DentCabView if n is DentCabView else cab
	if cab == null or not cab.visible:
		return
	var at: Vector2 = cab.transform * cab._driver.position / SimConst.PX_PER_M
	var window: Rect2 = Rect2(at - CAB_M * 0.5, CAB_M)
	var z: int = RigDepthSort.eff_z(cab)
	var low: bool = _cars.cards.front.blocks(cab.at_m)
	_note(tick, "a soul at a wheel", "")
	var card: CanvasItem = _cars.cards.under if low else (_cars.cards as CanvasItem)
	if z < RigDepthSort.eff_z(card):
		_note(tick, "driver under his own car", "")
	var car_z: int = RigDepthSort.eff_z(card)
	if window.intersection(_box()).get_area() >= CAB_SHARE * window.get_area():
		_between(tick, "boss", _z(), Vector2i(car_z, z))
	for rig: CutRig in RigDepthSort.seen_on(_view.get_parent()):
		if rig.actor_id == _boss.fight.body.id or rig.dead:
			continue
		var feet: Vector2 = _occ.to_local(rig.global_position) / Ink.PX_PER_M
		var man: Rect2 = Rect2(feet - Vector2(0.45, 1.8), Vector2(0.9, 1.8))
		if window.intersection(man).get_area() >= CAB_SHARE * window.get_area():
			_between(tick, _who(rig), RigDepthSort.eff_z(rig), Vector2i(car_z, z))


## Whoever is painted over the car and under its driver (or the other way round) stands in it.
func _between(tick: int, who: String, z: int, cab: Vector2i) -> void:
	if (z > cab.x) != (z > cab.y):
		_note(tick, "%s between a car and its driver" % who, "")


func _who(rig: CutRig) -> String:
	return "rivet" if rig.actor_id == game.session.stage.arena.rivet.id else "helper"


## The share of `box` (m) inside the outlines `cut` (Ink px), by a grid of points.
static func _share(cut: Array[PackedVector2Array], box: Rect2) -> float:
	var hit: int = 0
	for y: int in ROWS:
		for x: int in COLS:
			var f: Vector2 = Vector2((x + 0.5) / COLS, (y + 0.5) / ROWS)
			var at: Vector2 = (box.position + box.size * f) * Ink.PX_PER_M
			for line: PackedVector2Array in cut:
				if Geometry2D.is_point_in_polygon(at, line):
					hit += 1
					break
	return float(hit) / (COLS * ROWS)


func _note(tick: int, key: String, what: String) -> void:
	if _said.has(key):
		return
	_said[key] = true
	out[key] = out.get(key, 0) + 1
	if key != "a soul at a wheel":
		rows.append([tick, key, what])
