extends Node
## n45 bar-clear: how much of the boss and of Rivet the boss bar covers, counted in pixels. Plays
## the arena as its child with the launch's own flags and draws every EVERY-th tick four times:
## without the bar, without the boss, without Rivet, and as the player sees it. What changes when a
## body is taken out is that body; what changes when the bar comes back is the bar. Reads only.
##   GTAI_BAR_OUT    absolute .json    GTAI_BAR_TICKS   how long (default 3600)
##   GTAI_BAR_STILLS ticks (a,b,c) whose picture is kept beside the json
## tools/bosses/bar.mjs starts it and reads the json.

const NEEDS_WINDOW: bool = true
const Pixels = preload("res://dev/bar_clear/bar_pixels.gd")
const ARENA: String = "res://dev/arena/arena.tscn"
const EVERY: int = 10
## Kronk's view draws his cultists too: he is counted this far from his feet (m), Servo by his rig.
const REACH_M: float = 8.0
## Rivet's feet lower than this (screen px): no bar at the top reaches him, he is not looked for.
const FAR_PX: float = 300.0

var _out: String = OS.get_environment("GTAI_BAR_OUT")
var _ticks: int = 3600
var _stills: PackedStringArray = OS.get_environment("GTAI_BAR_STILLS").split(",", false)
var _game: ArenaGame = null
var _next: int = 0
var _rows: Array[Dictionary] = []
var _course: PackedStringArray = PackedStringArray()
var _pic: Pixels = Pixels.new()


func _ready() -> void:
	process_priority = 1000  # after the arena: its nodes have asked for their redraw
	if OS.has_environment("GTAI_BAR_TICKS"):
		_ticks = OS.get_environment("GTAI_BAR_TICKS").to_int()
	if not _out.is_absolute_path():
		Log.error("bar_meter", "needs GTAI_BAR_OUT (an absolute .json)")
		get_tree().quit(2)
		return
	RenderingServer.render_loop_enabled = false
	_game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	add_child(_game)


func _process(_delta: float) -> void:
	if _game == null or not is_instance_valid(_game) or _game.session == null:
		return
	var tick: int = _game.session.tick()
	if tick >= _course.size() * 60:
		@warning_ignore("return_value_discarded")
		_course.append(_game.session.world.loop().state_hash())
	var hook: BossHook = _hook()
	var over: bool = hook != null and hook.fight.state == BossFight.State.DEFEATED
	if tick >= _ticks or over:
		_write(tick)
		_game = null
		get_tree().quit(0)
	elif tick >= _next and hook != null:
		_next = (int(float(tick) / EVERY) + 1) * EVERY
		_sample.call_deferred(tick, hook.fight)


func _hook() -> BossHook:
	for h: ArenaHook in _game.session.stage.hooks:
		if h is BossHook and (h as BossHook).fight != null:
			return h
	return null


func _sample(tick: int, fight: BossFight) -> void:
	var body: BossView = _find(_game, func(n: Node) -> bool: return n is BossView) as BossView
	var bar: BossBar = _find(_game, func(n: Node) -> bool: return n is BossBar) as BossBar
	var rivet: Fighter = _game.session.stage.arena.rivet
	var rig: CutRig = _game.cast.rigs.rig_for(rivet.id) if _game.cast != null else null
	if body == null or bar == null or rig == null:
		return
	var men: Array[CanvasItem] = _helpers(body, fight.body.id)
	for m: CanvasItem in men:
		m.hide()
	bar.hide()
	var plain: PackedByteArray = _pic.shot(get_viewport())
	var him: CanvasItem = (body as ServoBodyView)._rig if body is ServoBodyView else body
	var boss_px: PackedInt32Array = _pic.changed(plain, _without(him), _near(fight.body.pos))
	var rivet_px: PackedInt32Array = PackedInt32Array()
	if rig.get_global_transform_with_canvas().origin.y < FAR_PX:
		rivet_px = _pic.changed(plain, _without(rig), _near(rivet.pos))
	bar.show()
	var bar_px: PackedInt32Array = _pic.changed(
		plain, _pic.shot(get_viewport()), Vector2i(0, _pic.wide)
	)
	for m: CanvasItem in men:
		m.show()
	if _stills.has(str(tick)):
		RenderingServer.force_draw(false)
		var kept: Image = get_viewport().get_texture().get_image()
		@warning_ignore("return_value_discarded")
		kept.save_png("%s_%05d.png" % [_out.get_basename(), tick])
	_note(tick, fight, boss_px, rivet_px, bar_px)


func _note(
	tick: int,
	fight: BossFight,
	boss_px: PackedInt32Array,
	rivet_px: PackedInt32Array,
	bar_px: PackedInt32Array
) -> void:
	var bar: Dictionary[int, bool] = {}
	for i: int in bar_px:
		bar[i] = true
	var to_blow: bool = fight.state == BossFight.State.WINDUP and fight.attack.damage > 0.0
	(
		_rows
		. append(
			{
				"tick": tick,
				"phase": fight.phase + 1,
				"windup": to_blow,
				"blow": String(fight.attack.id) if to_blow else "",
				"boss": boss_px.size(),
				"boss_under": Pixels.under(boss_px, bar),
				"boss_rows": _pic.bands(boss_px),
				"rivet": rivet_px.size(),
				"rivet_under": Pixels.under(rivet_px, bar),
				"rivet_rows": _pic.bands(rivet_px),
				"bar": bar_px.size(),
			}
		)
	)


## King's guards are rigs beside his own; the other bosses' helpers are drawn with them.
func _helpers(body: BossView, boss_id: int) -> Array[CanvasItem]:
	var out: Array[CanvasItem] = []
	if body is KingBodyView and (body as KingBodyView)._rigs != null:
		var rigs: Dictionary[int, CutRig] = (body as KingBodyView)._rigs._rigs
		for id: int in rigs:
			if id != boss_id and rigs[id].visible:
				out.append(rigs[id])
	return out


## The columns of the small picture within REACH_M of `at`.
func _near(at: Vector2) -> Vector2i:
	var rigs: CanvasItem = _game.cast.rigs
	var xf: Transform2D = rigs.get_global_transform_with_canvas()
	var k: float = _pic.wide / rigs.get_viewport_rect().size.x
	var from: float = (xf * ((at - Vector2(REACH_M, 0.0)) * SimConst.PX_PER_M)).x * k
	var to: float = (xf * ((at + Vector2(REACH_M, 0.0)) * SimConst.PX_PER_M)).x * k
	return Vector2i(clampi(int(from), 0, _pic.wide), clampi(int(to), 0, _pic.wide))


func _without(body: CanvasItem) -> PackedByteArray:
	if not body.visible:
		return _pic.shot(get_viewport())
	body.hide()
	var out: PackedByteArray = _pic.shot(get_viewport())
	body.show()
	return out


func _write(tick: int) -> void:
	var doc: Dictionary = {
		"schema": "gtai.bar-meter/1",
		"ticks": tick,
		"every": EVERY,
		"step": Pixels.STEP,
		"high": _pic.high,
		"course": _course,
		"rows": _rows,
	}
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	if f == null or not f.store_string(JSON.stringify(doc)):
		Log.error("bar_meter", "cannot write %s" % _out)


static func _find(node: Node, wanted: Callable) -> Node:
	if wanted.call(node):
		return node
	for child: Node in node.get_children():
		var hit: Node = _find(child, wanted)
		if hit != null:
			return hit
	return null
