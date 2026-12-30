extends Node
## n37 torque: a filmed take of a boss fight in the dev arena with the boss's own numbers per tick
## (tools/bosses/take.mjs drives it). The arena scene runs as always (its flags after `--`:
## --boss=torque --bot=boss ...); this node only reads. Environment:
##   GTAI_TAKE_OUT=<abs dir>     probe.json (gtai.boss-take/1) and the stills go there
##   GTAI_TAKE_STILLS=<t,t,a-b>  saves t<tick>.png after that tick's draw
##   GTAI_TAKE_FOLLOW=boss|mid   the camera holds the boss (a close view) or the pair's middle
## A row per sim tick: the boss's position, state, attack, his own moves' flags, and what his card
## draws (sheet, cell, where its origin sits on screen), so foot slide is a number.

const ARENA: String = "res://dev/arena/arena.tscn"
const SCHEMA: String = "gtai.boss-take/1"
const NEEDS_WINDOW: bool = true

var game: ArenaGame = null
var hook: BossHook = null
var out_dir: String = OS.get_environment("GTAI_TAKE_OUT")
var follow: String = OS.get_environment("GTAI_TAKE_FOLLOW")
var stills: Array[int] = []
var _rows: Array[Dictionary] = []
var _last_tick: int = -1
var _saving: bool = false
var _written: bool = false


func _ready() -> void:
	process_priority = 60
	for part: String in OS.get_environment("GTAI_TAKE_STILLS").split(",", false):
		var a: int = part.get_slice("-", 0).to_int()
		var b: int = part.get_slice("-", 1).to_int() if part.contains("-") else a
		for t: int in range(a, b + 1):
			stills.append(t)
	if out_dir != "":
		@warning_ignore("return_value_discarded")
		DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load(ARENA)
	game = scene.instantiate() as ArenaGame
	add_child(game)
	for h: ArenaHook in game.session.stage.hooks:
		if h is BossHook:
			hook = h


func _process(_delta: float) -> void:
	if hook == null or hook.fight == null:
		return
	var tick: int = game.session.tick()
	var boss: Vector2 = hook.fight.body.pos
	if follow == "boss":
		game.view.focus = boss
	elif follow == "mid":
		game.view.focus = (boss + hook.rivet_pos()) * 0.5
	if tick == _last_tick or out_dir == "":
		return
	_last_tick = tick
	_rows.append(_row(tick))
	if stills.has(tick) and not _saving:
		_saving = true
		_grab.call_deferred(tick)


func _grab(tick: int) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var err: Error = image.save_png(out_dir.path_join("t%d.png" % tick))
	if err != OK:
		Log.error("take", "still t%d: %s" % [tick, error_string(err)])
	_saving = false


func _row(tick: int) -> Dictionary:
	var f: BossFight = hook.fight
	var rivet: Fighter = game.session.stage.arena.rivet
	var row: Dictionary = {
		"tick": tick,
		"frame": Engine.get_process_frames(),
		"pos": [f.body.pos.x, f.body.pos.y],
		"facing": [f.body.facing.x, f.body.facing.y],
		"state": f.state,
		"attack": String(f.attack.id) if f.attack != null and _busy(f) else "",
		"hp": f.body.hp,
		"rivet": [rivet.pos.x, rivet.pos.y],
		"rivet_hp": rivet.hp,
		"dash": f.brain != null and f.brain.mover.lunging(),
		"moves": _view_row(),
		"duel": _duel_row(f),
	}
	var card: Sprite2D = _card()
	if card != null and card.texture != null and card.is_visible_in_tree():
		var at: Vector2 = card.get_global_transform_with_canvas().origin
		row["card"] = {
			"sheet": card.texture.resource_path.trim_prefix("res://features/"),
			"cell": [card.frame_coords.x, card.frame_coords.y],
			"flip": card.flip_h,
			"origin": [at.x, at.y],
			"sole": _sole(card),
		}
	var ground: Vector2 = get_viewport().get_canvas_transform() * Vector2.ZERO
	row["cam"] = [ground.x, ground.y]
	row["adds"] = _adds()
	return row


## n45 guard-room: each standing helper: [id, state, ticks in it, his feet on the screen x, y].
func _adds() -> Array[Array]:
	var out: Array[Array] = []
	for a: BossFight in hook.adds.fights:
		if a.state != BossFight.State.DEFEATED:
			var at: Vector2 = (
				get_viewport().get_canvas_transform() * (a.body.pos * SimConst.PX_PER_M)
			)
			out.append([a.body.id, a.state, a.t, roundi(at.x), roundi(at.y)])
	return out


## n39 unify: the duel's state this tick as the views read it (BossDuelState), for the takes.
func _duel_row(f: BossFight) -> Dictionary:
	return {
		"word": String(BossDuelState.of(f)),
		"braced": BossDuelState.braced(f),
		"parried": BossDuelState.parried_age(f),
		"opened": BossDuelState.opened(f),
		"counter": BossDuelState.counter_age(f),
		"perfect": BossDuelState.perfect_age(f),
		"behind": f.brain != null and f.brain.seen.behind,
	}


## The registered sole of the walk drawing on screen, in the card's parent space as metres (the
## cast's px over SimConst.PX_PER_M); empty off the walk sheet. A planted sole must not move.
func _sole(card: Sprite2D) -> Array:
	var path: String = card.texture.resource_path
	var low: bool = path.get_base_dir().get_file() == "p55"
	var marks: Array[Vector4] = CastCardKinds.foe_marks(path.get_file(), low)
	var i: int = card.frame_coords.x * card.vframes + card.frame_coords.y
	if i >= marks.size():
		return []
	var ink: Vector4 = marks[i]
	var at: Vector2 = card.transform * Vector2(-ink.x if card.flip_h else ink.x, ink.y)
	return [at.x / SimConst.PX_PER_M, at.y / SimConst.PX_PER_M]


## The body view's own row (`take_row`), when it has one.
func _view_row() -> Dictionary:
	for n: Node in game.find_children("*", "BossView", true, false):
		if n.has_method("take_row"):
			return n.call("take_row")
	return {}


## The boss's card: the first visible CastFarCard under his body view.
func _card() -> Sprite2D:
	for n: Node in game.find_children("*", "CastFarCard", true, false):
		var s: Sprite2D = n as Sprite2D
		if s != null and s.get_parent().get_parent() is BossView:
			return s
	return null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		_write()


func _exit_tree() -> void:
	_write()


func _write() -> void:
	if _written or out_dir == "" or _rows.is_empty():
		return
	_written = true
	var file: FileAccess = FileAccess.open(out_dir.path_join("probe.json"), FileAccess.WRITE)
	if file == null:
		Log.error("take", "cannot write probe.json in %s" % out_dir)
		return
	@warning_ignore("return_value_discarded")
	file.store_string(JSON.stringify({"schema": SCHEMA, "rows": _rows}))
	file.close()


func _busy(f: BossFight) -> bool:
	return f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER]
