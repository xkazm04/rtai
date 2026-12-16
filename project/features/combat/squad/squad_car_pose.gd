class_name SquadCarPose
extends Node
## A patrol officer folds down at a car, rises to aim, then reaches for
## the missing roof or turns to his mate as they split. The ordinary rig still places
## the character and takes over on a hit, a tell or a shot.

const CELL: StringName = &"squad_car_pose"
const P70: String = StreetWalkerCards.DIR + "p70/cop_patrol_card.png"
const P55: String = StreetWalkerCards.DIR + "p55/cop_patrol_card.png"
const CATCH_TICKS: int = SquadCarBreak.CATCH_TICKS
const DUCK_TICKS: int = 7

var host: ArenaRigs
var _pending: String = ""
var _hidden: Array[Sprite2D] = []


static func attach(rigs: ArenaRigs) -> void:
	if not SquadCarBreak.enabled():
		return
	var view: SquadCarPose = SquadCarPose.new()
	view.host = rigs
	view.process_priority = rigs.rigs.process_priority + 2
	rigs.add_child(view)
	if ViewMode.shared().cards:
		view._pending = P55 if ViewMode.shared().art == "p55" else P70
		StreetStrips.prefetch(view._pending)


func _process(_delta: float) -> void:
	_restore()
	# Collect a completed request even when this wave has no patrol.
	if not _pending.is_empty() and StreetStrips.collect_if_ready(_pending):
		_pending = ""
	var arena: CombatArena = host.stage.arena
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or squad.pit.tactics == null or not ViewMode.shared().cards:
		return
	var orders: SquadN40 = squad.pit.tactics.n40
	if orders == null or orders.cars.scatter == null:
		return
	var scatter: SquadCarBreak = orders.cars.scatter
	if scatter.braced.is_empty() and scatter.reactions.is_empty():
		return
	for h: Fighter in arena.hostiles:
		if h.archetype != &"patrol_cop" or not h.alive() or not squad.minds.has(h.id):
			continue
		var escape: SquadCarBreak.Exit = scatter.reactions.get(h.id)
		if escape == null and not scatter.braced.has(h.id):
			continue
		if _busy(h, arena, squad.minds[h.id]):
			continue
		var card: Sprite2D = _source(h.id)
		if card == null or not card.is_visible_in_tree():
			continue
		if escape == null:
			var box: Rect2 = orders.cars.car_of[h.id]
			var age: int = _settling(h, arena.tick, scatter.braced[h.id], squad.minds[h.id])
			_pose(_replace(card), h, box, age, null)
		elif (
			arena.tick - escape.tick < CATCH_TICKS
			and _free_tick(h, squad.minds[h.id]) <= escape.tick
			and not MotionPolicy.reduced()
		):
			_pose(_replace(card), h, escape.post, arena.tick - escape.tick, escape)


func _exit_tree() -> void:
	_restore()


## A long hold can span several bursts. Let the hands find support again
## after the final round rather than restoring a fully braced pose at once.
static func _settling(h: Fighter, tick: int, stand: int, mind: SquadMind) -> int:
	return tick - maxi(stand, _free_tick(h, mind))


## An interrupted brace can start over. An interrupted catch cannot.
## The officer was already occupied when the car left the street.
static func _free_tick(h: Fighter, mind: SquadMind) -> int:
	return maxi(mind.agent.shot_tick + 5, maxi(mind.stun_until, h.hurt_tick + 21))


static func _busy(h: Fighter, arena: CombatArena, mind: SquadMind) -> bool:
	return (
		arena.tick < _free_tick(h, mind)
		or h.burst_left > 0
		or h.swing_left > 0
		or mind.motion == EnemyAgent.State.PANIC
		or RangedTell.left(h, arena) > 0
	)


func _source(id: int) -> Sprite2D:
	var rig: CutRig = host.rigs.rig_for(id)
	if rig != null:
		if StreetWalkerFall.down(rig) or not StreetWalkerCards.hides_parts(rig):
			return null
		return rig.head_card
	return host.wave_cards.card_for(id)


## Use a child of the source for exactly its depth and visibility. Hiding
## only the parent's ink leaves pose selection, rig pooling and LOD untouched.
func _replace(source: Sprite2D) -> Sprite2D:
	if not source.has_meta(CELL):
		var replacement: Sprite2D = Sprite2D.new()
		replacement.hframes = RigHeadCard.FRAMES
		replacement.centered = false
		replacement.region_enabled = true
		replacement.add_child(SquadCarBrace.new())
		source.add_child(replacement)
		source.set_meta(CELL, replacement)
	var card: Sprite2D = source.get_meta(CELL)
	RenderingServer.canvas_item_set_self_modulate(source.get_canvas_item(), Color.TRANSPARENT)
	_hidden.append(source)
	card.show()
	return card


func _restore() -> void:
	for source: Sprite2D in _hidden:
		if is_instance_valid(source):
			var card: Sprite2D = source.get_meta(CELL)
			card.hide()
			RenderingServer.canvas_item_set_self_modulate(
				source.get_canvas_item(), source.self_modulate
			)
	_hidden.clear()


static func _height(h: Fighter) -> float:
	var art: String = ViewMode.shared().art
	var m: float = StreetWalkerCards.HEIGHT_BY_ART.get(art, StreetWalkerCards.HEIGHT_M)
	return m * SimConst.PX_PER_M * StreetCrowdCards.body_scale(h.id, StreetCrowdCards.COP_SCALE_VAR)


func _wrecked(box: Rect2) -> bool:
	for car: VehicleBody in host.stage.cars():
		if car.state == VehicleBody.State.WRECK and box.has_point(car.pos):
			return true
	return false


func _pose(card: Sprite2D, h: Fighter, box: Rect2, age: int, escape: SquadCarBreak.Exit) -> void:
	var pose: SquadCarBrace = card.get_child(0) as SquadCarBrace
	card.texture = StreetStrips.get_tex(P55 if ViewMode.shared().art == "p55" else P70)
	pose.wrecked = escape != null and _wrecked(box)
	pose.blocked = escape != null and not escape.goal.is_finite()
	pose.sill = _sill(h.pos, escape, age)
	pose.settle(h, box, age, escape, _height(h))


## Bring the two original points of contact along for the compression.
## In local ground metres the turn is about the car, not the officer.
func _sill(at: Vector2, escape: SquadCarBreak.Exit, age: int) -> Transform2D:
	if escape == null or age >= 5 or host.stage.pilot == null:
		return Transform2D.IDENTITY
	var fling: DentCarFling = host.stage.pilot.ghosts.deploy.dump.fling
	if fling.car == null or not escape.post.has_point(fling.from):
		return Transform2D.IDENTITY
	return sill_motion(fling, at, host.stage.tick)


static func sill_motion(fling: DentCarFling, at: Vector2, tick: int) -> Transform2D:
	var car: VehicleBody = fling.car
	if car == null:
		return Transform2D.IDENTITY
	var body: Vector2 = car.pos
	if LaunchArgs.on(DentCabView.FLAG):
		body = DentCabView.body_at(car, fling, tick)
	var turn: float = fling.head0.angle_to(car.head)
	return Transform2D(turn, body - at) * Transform2D(0.0, at - fling.from)
