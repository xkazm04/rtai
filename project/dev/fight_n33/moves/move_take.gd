class_name MoveTake
extends Node
## An empty street, one real wheel acquisition and one trigger press aimed east.

var session: GauntletSession
var cast: ArenaRigs = ArenaRigs.new()
var input: MatrixInput = MatrixInput.new()
var view: GauntletView
var weapon: StringName
## n33 04c: the press's aim (world; the probe's --facing).
var aim: Vector2 = Vector2.RIGHT
var age: int = -10
var rows: Array[Dictionary] = []
var _events: EventBus = EventBus.new()
var _held: RivetHeldView
var _swipe: RivetSwipeView
var _press_origin: Vector2


func open(id: StringName, ppm: int) -> bool:
	weapon = id
	var run: GauntletRun = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 1
	add_child(_events)
	session = GauntletSession.open_street(_events, Data, run, input)
	input.actions = session.actions
	input.aim = aim
	add_child(session.world)
	session.world.set_process(false)
	session.step()
	if not _equip():
		return false
	for i: int in 45:
		session.step()
	return _attach(ppm)


func _equip() -> bool:
	var arena: CombatArena = session.stage.arena
	if weapon == RivetCarry.RIFLE:
		arena.rifle_drops.append(arena.rivet.pos)
		return StageActions.interact(session.stage)
	return weapon == MeleeTable.CLAW or session.bonuses.apply({"kind": "weapon", "ref": weapon})


func _attach(ppm: int) -> bool:
	var arena: CombatArena = session.stage.arena
	view = GauntletView.new(session.street)
	view.px_per_m = ppm
	view.focus = arena.rivet.pos
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	view.hud_view.visible = false
	add_child(cast)
	if not cast.attach(session.stage, view, session.world.context()):
		return false
	if cast.ghost_view != null:
		cast.ghost_view.hud.visible = false
	for node: Node in cast.rigs.get_parent().get_children():
		if node is RivetHeldView:
			_held = node
	for node: Node in _held.get_children():
		if node is RivetSwipeView:
			_swipe = node
	var selected: StringName = RivetWheel.HANDS if weapon == MeleeTable.CLAW else weapon
	return session.pilot.wheel.selected() == selected and arena.hostiles.is_empty()


func advance() -> void:
	age += 1
	var gun: GunHand = session.stage.arena.gun
	input.pressing = age == 0 or (age > 0 and weapon == &"gatling" and gun.shots_fired == 0)
	session.step()


func record() -> bool:
	var rig: CutRig = cast.rigs.rig_for(session.stage.arena.rivet.id)
	if rig == null or rig.head_card == null or rig.head_card.texture == null:
		return false
	var row: Dictionary = MoveReading.pose(rig, session)
	row["t"] = age
	row["press"] = input.pressing
	row["stage_tick"] = session.stage.tick
	row["flash_fx"] = MoveReading.flash(view.fx_view, session.stage)
	row["kick"] = MoveReading.kick(rig)
	var xf: Transform2D = rig.get_canvas_transform()
	row["zoom"] = MoveReading.vec(Vector2(xf.x.length(), xf.y.length()))
	var shapes: Dictionary = MoveShape.layers(rig, _swipe, _held)
	for key: String in ["swipe", "smear", "held"]:
		if shapes.has(key):
			row[key] = shapes[key]
	rows.append(row)
	return true


func capture(path: String) -> bool:
	var rig: CutRig = cast.rigs.rig_for(session.stage.arena.rivet.id)
	if age == -1:
		_press_origin = rig.global_position
	var pos: Vector2 = rig.get_canvas_transform() * _press_origin
	var rect: Rect2i = Rect2i(Vector2i(pos.round()) - Vector2i(140, 190), Vector2i(470, 246))
	var im: Image = get_viewport().get_texture().get_image()
	if im == null or not Rect2i(Vector2i.ZERO, im.get_size()).encloses(rect):
		return false
	return im.get_region(rect).save_png(path.path_join("%s_%03d.png" % [weapon, age + 1])) == OK


func close() -> void:
	session.close()
