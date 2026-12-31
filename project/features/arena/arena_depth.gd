class_name ArenaDepth
extends Node
## n45 king-behind (`--king-behind-n45`, render only): in a boss fight who stands nearer is drawn
## nearer, the cars, the King's own car, him, his guards and Rivet. ArenaOrder says who; this node
## lays the answer on the z of what is drawn, after RigDepthSort and PropOcclusion have set theirs.

const FLAG: String = "--king-behind-n45"
## Over the vehicles band, under roof_occluders: two levels of bodies still fit.
const LIFT_Z: int = 101
## What PropOcclusion or a boss in the air has raised past the cars stays there.
const RAISED_Z: int = 200
const CAR_HALF: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)
const CAR_TALL_M: float = 1.6
const MAN_HALF: Vector2 = Vector2(0.35, 0.35)
const MAN_TALL_M: float = 2.7
## The King on his throne: his crown over the ground, a cannon's length to each side.
const THRONE_TALL_M: float = 5.5

## A test or a dev scene pins the answer: 1 on, 0 off, -1 = read the launch flag.
static var forced: int = -1

var order: ArenaOrder = ArenaOrder.new()
var _stage: ArenaStage = null
var _layer: Node = null
var _boss: BossHook = null
var _cards: VehicleStageCards = null
var _view: BossView = null
## The King's own car on the ground, ridden or left; null for the others.
var _throne: ArenaOrder.Thing = null
## What was moved: the z before and the z it was given.
var _moved: Dictionary[CanvasItem, Vector2i] = {}


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


static func attach(layer: Node, floor_view: ArenaFloorView) -> bool:
	return on() and put(ArenaDepth.new(), layer, floor_view)


## `d` into the boss fight on `layer`; false: there is none, and `d` is gone.
static func put(d: ArenaDepth, layer: Node, floor_view: ArenaFloorView) -> bool:
	var stage: ArenaStage = floor_view.stage as ArenaStage
	for h: ArenaHook in stage.hooks if stage != null else []:
		var boss: BossHook = h as BossHook
		if boss != null and boss.fight != null:
			d._stage = stage
			d._layer = layer
			d._boss = boss
			d.process_priority = 102  # after RigDepthSort (100) and PropOcclusion (101)
			layer.add_child(d)
			return true
	d.free()
	return false


## The order of this frame's fight, as the cars are about to be put.
func order_now() -> void:
	order.cars.clear()
	order.bodies.clear()
	var up: float = absf(ViewMode.shared().lift_px(1.0).y) / SimConst.PX_PER_M
	var seated: bool = false
	for b: VehicleBody in _stage.cars():
		seated = seated or b.seated
		order.cars.append(ArenaOrder.thing(b.id, b.pos, b.head, CAR_HALF, CAR_TALL_M * up))
	_boss_things(up)
	var men: Array[Fighter] = _stage.arena.hostiles.duplicate()
	if not seated:
		men.append(_stage.arena.rivet)
	for f: Fighter in men:
		if f != _boss.fight.body:
			order.bodies.append(
				ArenaOrder.thing(f.id, f.pos, Vector2.RIGHT, MAN_HALF, MAN_TALL_M * up)
			)
	order.solve(_throne != null)


func _boss_things(up: float) -> void:
	var f: BossFight = _boss.fight
	var km: KingMoves = f.moves as KingMoves
	_throne = null
	order.heavies.clear()
	if km != null and KingBeats.riding(f):
		_throne = _car(f.body.id, f.body.pos, KingBeats.car_dir(f), THRONE_TALL_M * up)
		order.heavies.append(_throne)
		return
	var tall: float = BossBody.shipped().drawn_h_m(
		f.spec.id, BossBody.phase_of(f), BossCam.BOSS_TOP_M
	)
	var half: Vector2 = Vector2.ONE * f.body.radius_m
	order.heavies.append(ArenaOrder.thing(f.body.id, f.body.pos, Vector2.RIGHT, half, tall * up))
	if km != null and km.car_at != Vector2.INF:
		_throne = _car(-1, km.car_at, km.car_facing, KingCarStack.ROOF_M * up)
		order.heavies.append(_throne)


static func _car(id: int, at: Vector2, head: Vector2, tall: float) -> ArenaOrder.Thing:
	return ArenaOrder.thing(id, at, head, KingHull.CAR, tall)


func _process(_delta: float) -> void:
	if _cards == null or _view == null:
		_find()
		return
	_put_back()
	_under()
	var view_step: int = order.step.get(_boss.fight.body.id, 0)
	_move_view(view_step if _throne == null else 0)
	var sorter: RigDepthSort = RigDepthSort.on(_layer)
	var by: Dictionary[CutRig, int] = {}
	for rig: CutRig in sorter.frame_rigs if sorter != null else []:
		if is_instance_valid(rig) and order.step.has(rig.actor_id) and rig.z_index < RAISED_Z:
			var was: int = rig.z_index
			rig.z_index = _rig_z(rig, order.man(rig.actor_id))
			if rig.z_index != was:
				by[rig] = rig.z_index - was
	if not by.is_empty():
		_follow(by)
	_ghost()


func _find() -> void:
	for c: Node in _layer.get_children():
		_cards = c as VehicleStageCards if c is VehicleStageCards else _cards
		_view = c as BossView if c is BossView else _view
	if _cards != null and not _cards.cards.front is ArenaCarFront:
		var front: ArenaCarFront = ArenaCarFront.new()
		front.depth = self
		_cards.cards.front = front


## The low cars' z: just under the actors, or under those too who stand behind the King's car.
func _under() -> void:
	var z: int = RenderLayers.z(&"actors") - 1
	_cards.cards.under.z_index = z + (KingCarStack.BEHIND_Z if _throne != null else 0)


func _rig_z(rig: CutRig, man: ArenaOrder.Thing) -> int:
	if man == null:  # the boss's own rig goes with his view
		return rig.z_index
	var level: int = floori(float(rig.z_index - rig.depth_base) / RigDepthSort.STEP)
	var base: int = 0
	if _throne != null and _throne.box.intersects(man.box):
		base = 0 if ArenaOrder.nearer(man, _throne) else KingCarStack.BEHIND_Z
	match order.step[man.id]:
		1:
			return base + level * RigDepthSort.STEP + LIFT_Z
		-1:
			base = KingCarStack.BEHIND_Z * 2 - 2
	if base < 0:
		level = mini(level, RigDepthSort.BEHIND_MAX_LEVEL)
	return base + level * RigDepthSort.STEP


## The ghost Rivet has become stands where he stands (his rig is hidden then).
func _ghost() -> void:
	var by: int = order.step.get(_stage.arena.rivet.id, 0)
	for c: Node in _layer.get_children() if by != 0 else []:
		var ghost: GhostFormView = c as GhostFormView
		if ghost != null and ghost.visible:
			_give(ghost, LIFT_Z if by > 0 else KingCarStack.BEHIND_Z * 2 - 2)


## Rivet's held weapon and magazine go with his rig.
func _follow(by: Dictionary[CutRig, int]) -> void:
	for c: Node in _layer.get_children():
		var rig: CutRig = RigDepthSort.rig_of(c)
		if rig != null and by.has(rig):
			var item: CanvasItem = c
			item.z_index += by[rig]
			if by[rig] < 0:  # under the car with every part of him
				var top: int = RigDepthSort.eff_z(rig) + RigDepthSort.STEP - 1
				item.z_index = mini(item.z_index, top)


## The boss's whole drawing over the cars (`by` = 1); what he draws on the floor stays there.
func _move_view(by: int) -> void:
	if by != 1 or _view.z_index >= RAISED_Z:
		return
	_give(_view, LIFT_Z)
	for c: Node in _view.get_children():
		var item: CanvasItem = c as CanvasItem
		if item != null and item.z_index < 0:
			_give(item, -LIFT_Z)


func _give(item: CanvasItem, dz: int) -> void:
	var was: int = _moved[item].x if _moved.has(item) else item.z_index
	_moved[item] = Vector2i(was, item.z_index + dz)
	item.z_index += dz


## Undoes last frame's lift where the view has not set its z anew itself.
func _put_back() -> void:
	for item: CanvasItem in _moved:
		if is_instance_valid(item) and item.z_index == _moved[item].y:
			item.z_index = _moved[item].x
	_moved.clear()
