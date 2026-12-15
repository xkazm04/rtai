class_name SquadCarPose
extends Node
## A patrol officer folds down at a car, rises to aim, then reaches for
## the missing roof or turns to his mate as they split. The ordinary rig keeps
## driving the feet. Its own card always wins on a hit, a tell or a shot.

const CELL: StringName = &"squad_car_pose"
const FOLD: String = StreetWalkerCards.DIR + "p70/cop_patrol_gut_hit.png"
const CATCH_TICKS: int = SquadCarBreak.CATCH_TICKS
const DUCK_TICKS: int = 7

var host: ArenaRigs
var _hidden: Array[Sprite2D] = []


static func attach(rigs: ArenaRigs) -> void:
	if not SquadCarBreak.enabled():
		return
	var view: SquadCarPose = SquadCarPose.new()
	view.host = rigs
	view.process_priority = rigs.rigs.process_priority + 2
	rigs.add_child(view)
	StreetStrips.prefetch(FOLD)


func _process(_delta: float) -> void:
	_restore()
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
			_duck(_replace(card), h, arena.tick - scatter.braced[h.id])
		elif arena.tick - escape.tick < CATCH_TICKS:
			_catch(_replace(card), h, arena.tick - escape.tick, escape)


func _exit_tree() -> void:
	_restore()


static func _busy(h: Fighter, arena: CombatArena, mind: SquadMind) -> bool:
	return (
		arena.tick - h.hurt_tick < 21
		or arena.tick - mind.agent.shot_tick <= 4
		or arena.tick < mind.stun_until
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


static func _duck(card: Sprite2D, h: Fighter, age: int) -> void:
	var face: Vector2i = RigHeadCard.frame_of(h.facing.angle())
	card.texture = StreetStrips.get_tex(FOLD)
	card.vframes = 1
	card.frame_coords = Vector2i(face.x, 0)
	card.flip_h = face.y == 1
	card.offset = Vector2(0, -card.texture.get_height() * 0.475)
	var k: float = _height(h) / card.texture.get_height()
	var tuck: float = smoothstep(0.0, float(DUCK_TICKS), float(age))
	var step: Vector2 = h.facing * (0.18 * SimConst.PX_PER_M * tuck)
	var feet: Vector2 = h.pos * SimConst.PX_PER_M + step
	var lean: float = h.facing.x * 0.1 * tuck
	card.global_transform = Transform2D(lean, Vector2(1.0, 1.0 - 0.17 * tuck) * k, 0.0, feet)


## The first officer catches empty air with the open hands from the second
## fall drawing. His mate turns to him first. Both are already running.
static func _catch(card: Sprite2D, h: Fighter, age: int, escape: SquadCarBreak.Exit) -> void:
	var glances: bool = escape.paired and escape.side.x + escape.side.y > 0.0
	var looks: Vector2 = -escape.side if glances and age < 11 else escape.face
	var face: Vector2i = RigHeadCard.frame_of(looks.angle())
	var path: String = StreetWalkerFall.path_of(ViewMode.shared().art, "cop/head_cap")
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + path)
	card.vframes = StreetFallBetween.rows_of(path)
	card.frame_coords = Vector2i(face.x, int(not glances and age < 12))
	card.flip_h = face.y == 1
	card.offset = Vector2.ZERO
	var k: float = _height(h) / StreetWalkerFall.STILL_PX * StreetFallFit.k(card)
	var sway: float = sin(PI * age / CATCH_TICKS)
	var at: Vector2 = (h.pos + 0.20 * sway * looks) * SimConst.PX_PER_M
	card.global_transform = Transform2D(looks.x * 0.18 * sway, Vector2.ONE * k, 0.0, at)
