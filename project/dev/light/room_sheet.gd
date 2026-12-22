extends Node
## n43 light: one run of a boss fight through every phase, a still of each phase's room at a late
## wind-up and at a strike, each with its twin: the same tick and camera with the room's light off
## (the overcast page main shows). The arena scene runs as always (its flags after `--`:
## --boss=king --bot=boss ...); past its last shot a phase is ended through the fight's own hurt().
##   GTAI_SHEET_OUT=<abs dir>  p<phase>_<n>_<state>_{lit,flat}.png and shots.json go there
## Without it nothing is shot: every phase lasts FILM_TICKS, for a clip of the room's phases
## (tools/film/take.mjs, --light-n43=on and off give the same fight).

const ARENA: String = "res://dev/arena/arena.tscn"
const NEEDS_WINDOW: bool = true
const SETTLE: int = 100
const FILM_TICKS: int = 270
const WINDUPS: int = 2
## The tell's last ticks: the pose a player reads.
const TELL_LEFT: int = 5

var game: ArenaGame = null
var hook: BossHook = null
var out_dir: String = OS.get_environment("GTAI_SHEET_OUT")
var shots: Array[Dictionary] = []
var _seen: int = -1
var _since: int = 0
var _windups: int = 0
var _strikes: int = 0
var _tick: int = -1
var _busy: bool = false


func _ready() -> void:
	process_priority = 200
	process_mode = Node.PROCESS_MODE_ALWAYS
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out_dir if not out_dir.is_empty() else "user://")
	game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	for h: ArenaHook in game.session.stage.hooks:
		if h is BossHook:
			hook = h


func _process(_delta: float) -> void:
	if hook == null or _busy or game.session.tick() == _tick:
		return
	_tick = game.session.tick()
	var f: BossFight = hook.fight
	var rivet: Fighter = game.session.stage.arena.rivet
	rivet.hp = maxf(rivet.hp, 60.0)  # the sheet needs every phase, not a fair fight
	if f.phase != _seen:
		_seen = f.phase
		_since = 0
		_windups = 0
		_strikes = 0
	_since += 1
	if out_dir.is_empty():
		if _since > FILM_TICKS and f.phase + 1 < f.spec.phases.size():
			_next(f)
		return
	if f.state == BossFight.State.TRANSITION or _since < SETTLE:
		return
	if f.state == BossFight.State.WINDUP and f.tell_left() == TELL_LEFT and _windups < WINDUPS:
		_windups += 1
		_shoot("windup%d" % _windups)
	elif f.state == BossFight.State.ACTIVE and f.t == 2 and _strikes < 1:
		_strikes += 1
		_shoot("strike")
	elif _windups >= WINDUPS or _since > 900:
		_next(f)


func _next(f: BossFight) -> void:
	if f.phase + 1 >= f.spec.phases.size():
		_write()
		get_tree().quit()
		return
	@warning_ignore("return_value_discarded")
	f.hurt(99999.0)


func _shoot(what: String) -> void:
	_busy = true
	var stem: String = "p%d_%s" % [hook.fight.phase + 1, what]
	var at: Vector2 = hook.fight.body.pos * SimConst.PX_PER_M
	var layer: CanvasLayer = game.view.print_stage.actor_layer()
	at = layer.get_final_transform() * at
	var him: Vector2 = game.session.stage.arena.rivet.pos * SimConst.PX_PER_M
	him = layer.get_final_transform() * him
	var id: String = String(hook.fight.attack.id)
	var row: Dictionary = {"stem": stem, "tick": _tick, "attack": id}
	shots.append(row.merged({"at": [at.x, at.y], "rivet": [him.x, him.y]}))
	await _save(stem + "_lit")
	get_tree().paused = true
	var lights: LightLayer = game.view.print_stage.lights
	var grade: StringName = lights.grade
	var used: PackedByteArray = lights.pool.used.duplicate()
	var shown: Array[CanvasItem] = _night(layer)
	lights.set_grade(&"day")  # an identity grade: its rect (and the figures' lift) is hidden
	lights.pool.used.fill(0)
	lights._dirty = true
	lights.step(lights.last_tick, Vector2.ZERO)
	for c: CanvasItem in shown:
		c.hide()
	await get_tree().process_frame
	await _save(stem + "_flat")
	await _matte(stem + "_noboss", _boss_views(layer))
	await _matte(stem + "_norivet", _rivet_rig(layer))
	lights.pool.used = used
	lights.set_grade(grade)
	lights._dirty = true
	for c: CanvasItem in shown:
		c.show()
	get_tree().paused = false
	_busy = false


## What the room draws besides its lights: the lamp shadows, its props and fires.
func _night(layer: CanvasLayer) -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	for c: Node in layer.get_children():
		if c is LampShadows:
			out.append(c as CanvasItem)
	for n: Node in game.find_children("*", "RoomProps", true, false):
		out.append(n as CanvasItem)
		out.append((n as RoomProps)._fires)
	return out


## The flat page again without `who`: what differs from it is exactly his visible drawing.
func _matte(stem: String, who: Array[CanvasItem]) -> void:
	var seen: Array[CanvasItem] = who.filter(func(c: CanvasItem) -> bool: return c.visible)
	for c: CanvasItem in seen:
		c.hide()
	await get_tree().process_frame
	await _save(stem)
	for c: CanvasItem in seen:
		c.show()


func _boss_views(layer: CanvasLayer) -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	for n: Node in layer.get_children():
		if n is BossView:
			out.append(n as CanvasItem)
	return out


func _rivet_rig(layer: CanvasLayer) -> Array[CanvasItem]:
	var at: Vector2 = game.session.stage.arena.rivet.pos * SimConst.PX_PER_M
	var best: CutRig = null
	for n: Node in layer.find_children("*", "CutRig", true, false):
		var rig: CutRig = n as CutRig
		if not rig.visible or rig.get_parent() is BossView:
			continue
		if (
			best == null
			or rig.global_position.distance_to(at) < best.global_position.distance_to(at)
		):
			best = rig
	var out: Array[CanvasItem] = []
	if best != null:
		out.append(best)
	return out


func _save(stem: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var err: Error = image.save_png(out_dir.path_join(stem + ".png"))
	if err != OK:
		Log.error("sheet", "%s: %s" % [stem, error_string(err)])


func _write() -> void:
	var file: FileAccess = FileAccess.open(out_dir.path_join("shots.json"), FileAccess.WRITE)
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify(shots, "  "))
	file.close()
