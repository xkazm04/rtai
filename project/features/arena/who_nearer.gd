class_name WhoNearer
extends ArenaDepth
## n45 who-nearer (`--who-nearer-n45`, render only): king-behind's order with the standing pieces in
## it, the crates, dumpsters and high walls. PropOcclusion paints a piece once more over the actors
## when somebody stands behind it, and lifts the figures before it past that; a boss's own drawing
## it never knew. So the crates lay over the King before them as soon as Rivet was behind them, and
## his car lay over crates that stood nearer. Here the boss's things are asked by where they stand:
## behind a piece, the piece is painted over them; before one that is painted over somebody, his
## whole drawing goes over it, and with him everybody who stands nearer still.
## It holds king-behind's rule too: one node, one order.

const SWITCH: String = "--who-nearer-n45"
## His drawing's z over the pieces' (PropOcclusion's bodies before a piece get the same).
const OVER_Z: int = PropOcclusion.FRONT_DZ
## Half his drawing's width in its height; his body on the ground is narrower than his arms.
const WIDE_K: float = 0.35

## As ArenaDepth.forced: 1 on, 0 off, -1 = read the launch flag.
static var pinned: int = -1

var _pieces: PropOcclusion = null


static func on() -> bool:
	return pinned == 1 if pinned >= 0 else LaunchArgs.on(SWITCH)


## The order of a boss fight on `layer`, its pieces drawn again by `pieces`; king-behind's own with
## this switch off.
static func attach_to(pieces: PropOcclusion, layer: Node, floor_view: ArenaFloorView) -> void:
	if not on():
		@warning_ignore("return_value_discarded")
		ArenaDepth.attach(layer, floor_view)
		return
	var order_of: WhoNearer = WhoNearer.new()
	order_of._pieces = pieces
	if ArenaDepth.put(order_of, layer, floor_view):
		pieces.nearer = order_of
		PropPaste.put(pieces, layer)


## PropOcclusion's question, asked as it lists who is behind a piece: the boss's things that are go
## on the list, and what of his stands before it (he sits high on his car) comes off.
func settle(out: Array[PropOcclusion.Hit], base: Vector2, props: Array[ArenaStation.Prop]) -> void:
	if _view == null:
		return
	for i: int in range(out.size() - 1, -1, -1):
		var rig: CutRig = out[i].rig
		if rig != null and _view.is_ancestor_of(rig) and _is_before(rig, base, out[i].prop):
			out.remove_at(i)
	for p: ArenaStation.Prop in props:
		var t: ArenaOrder.Thing = _piece(base, p)
		for h: ArenaOrder.Thing in order.heavies:
			if meets(h, t) and is_behind(h, t):
				var hit: PropOcclusion.Hit = PropOcclusion.Hit.new()
				hit.prop = p
				out.append(hit)
				break


## Whether the picture of the boss's thing `h` meets that of the piece `t`.
static func meets(h: ArenaOrder.Thing, t: ArenaOrder.Thing) -> bool:
	var wide: float = maxf(h.box.size.y * WIDE_K - h.box.size.x * 0.5, 0.0)
	return h.box.grow_individual(wide, 0.0, wide, 0.0).intersects(t.box)


## Truly behind the piece `t`: some line that is not upright parts them. One who stands beside it is
## not: his arm may reach round in front, and the piece would hide the blow.
static func is_behind(h: ArenaOrder.Thing, t: ArenaOrder.Thing) -> bool:
	var d: Vector2 = h.frame.origin - t.frame.origin
	for n: Vector2 in [h.frame.x, h.frame.y, t.frame.x, t.frame.y] as Array[Vector2]:
		if absf(n.y) >= ArenaOrder.FLAT and absf(d.dot(n)) > h.reach(n) + t.reach(n):
			return not ArenaOrder.nearer(h, t)
	return false


func _piece(base: Vector2, p: ArenaStation.Prop) -> ArenaOrder.Thing:
	var t: ArenaOrder.Thing = ArenaOrder.thing(-1, base + p.at, Vector2.RIGHT, p.size * 0.5, 0.0)
	var px: float = BossView.INK_PX_PER_M
	var r: Rect2 = Rect2(BossView.ink_px(base + p.at - p.size * 0.5), p.size * px)
	var drawn: Rect2 = _pieces.drawn_area(r, p)
	t.box = Rect2(drawn.position / px, drawn.size / px)
	return t


func _is_before(rig: CutRig, base: Vector2, p: ArenaStation.Prop) -> bool:
	var his: bool = rig.actor_id == _boss.fight.body.id
	var who: ArenaOrder.Thing = null
	if his and not order.heavies.is_empty():
		who = order.heavies[0]
	elif not his:
		who = order.man(rig.actor_id)
	return who != null and ArenaOrder.nearer(who, _piece(base, p))


func _process(_delta: float) -> void:
	super._process(0.0)
	var dz: int = OVER_Z + RenderLayers.z(&"actors") - _view.z_index if _view != null else 0
	if dz > 0 and _covered() and not _car_before():
		_lift(dz)


## Does a piece that is painted over the actors now meet him who stands before it?
func _covered() -> bool:
	var base: Vector2 = _stage.plan.base
	for h: PropOcclusion.Hit in _pieces._hits:
		var t: ArenaOrder.Thing = _piece(base, h.prop)
		for his: ArenaOrder.Thing in order.heavies:
			if meets(his, t) and ArenaOrder.nearer(his, t):
				return true
	return false


## A car over the actors that stands nearer than he does: he would go over it too, so he stays.
func _car_before() -> bool:
	for i: int in order.cars.size():
		for his: ArenaOrder.Thing in order.heavies:
			var car: ArenaOrder.Thing = order.cars[i]
			if not order.low[i] and meets(his, car) and ArenaOrder.nearer(car, his):
				return true
	return false


func _lift(dz: int) -> void:
	_give(_view, dz)
	for c: Node in _view.get_children():
		var item: CanvasItem = c as CanvasItem
		if item != null and item.z_index < 0:  # what he draws on the floor stays there
			_give(item, -dz)
	var behind: Dictionary[CutRig, bool] = {}
	for h: PropOcclusion.Hit in _pieces._hits:
		if h.rig != null:
			behind[h.rig] = true
	var nearer_men: Dictionary[int, bool] = _before_him()
	var by: Dictionary[CutRig, int] = {}
	for rig: CutRig in RigDepthSort.on(_layer).frame_rigs:
		var up: int = _own_lift(rig)
		var d: int = 0
		if _view.is_ancestor_of(rig):  # he carries them
			d = -dz if behind.has(rig) else -up
		elif nearer_men.has(rig.actor_id) and not behind.has(rig):
			d = OVER_Z - up
		if d != 0:
			rig.z_index += d
			by[rig] = d
	_follow(by)
	_lift_souls(dz, nearer_men)


## What PropOcclusion or king-behind's order has raised `rig` by this frame.
static func _own_lift(rig: CutRig) -> int:
	var over: int = rig.z_index - rig.depth_base
	if over >= PropOcclusion.FRONT_DZ:
		return PropOcclusion.FRONT_DZ
	return LIFT_Z if over >= LIFT_Z else 0


## Those whose picture meets his and who stand nearer, and those before them.
func _before_him() -> Dictionary[int, bool]:
	var up: Array[ArenaOrder.Thing] = order.heavies.duplicate()
	var out: Dictionary[int, bool] = {}
	for _pass: int in 2:
		for man: ArenaOrder.Thing in order.bodies:
			if out.has(man.id):
				continue
			for t: ArenaOrder.Thing in up:
				if meets(t, man) and ArenaOrder.nearer(man, t):
					out[man.id] = true
					up.append(man)
					break
	return out


## The ghost Rivet has become goes with Rivet; a soul he called, by where it stands.
func _lift_souls(dz: int, men: Dictionary[int, bool]) -> void:
	var deploy: GhostDeploy = _stage.pilot.ghosts.deploy if _stage.pilot.ghosts != null else null
	var near: bool = deploy != null and deploy.phase == GhostDeploy.Phase.ACTIVE
	near = near and deploy.spot.y > _boss.fight.body.pos.y
	for c: Node in _layer.get_children():
		if c is GhostFormView and men.has(_stage.arena.rivet.id):
			_give(c as CanvasItem, dz)
		elif c is GhostDeployView and near:
			_give((c as GhostDeployView)._body, dz)
