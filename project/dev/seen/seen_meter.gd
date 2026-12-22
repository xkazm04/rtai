extends Node
## n44 seen: how much of Rivet can a player see? Plays a scene as dev/frames/take.gd does (a child
## of this node, its own launch flags), stops it every GTAI_SEEN_EVERY ticks and draws the still
## frame a few times: his figure on top of everything and tinted (his whole silhouette), then as
## the game shows it, tinted and not, without and with the second print (RivetSeen). A pixel of the
## silhouette counts as seen when tinting him changes it. Both arms come from the same frame, so
## the numbers pair exactly. "off" is main (seen_main.gd), its ink capsules counted in off_marked.
##   GTAI_SEEN_SCENE res:// path   GTAI_SEEN_OUT absolute folder (rows.json, stills)
##   GTAI_SEEN_FROM / _TO ticks    GTAI_SEEN_EVERY ticks (default 6)
##   GTAI_SEEN_RIVAL=ink the ink figure in place of the second print (seen_ink.gdshader)
##   GTAI_SEEN_STILLS most stills kept   GTAI_SEEN_BELOW keep one when he shows less than this

const Pixels = preload("res://dev/seen/seen_pixels.gd")
const MainRule = preload("res://dev/seen/seen_main.gd")
const TINT: Color = Color(0.1, 5.0, 0.1)
const BOX: Vector2i = Vector2i(220, 240)
const TOP_Z: int = 4000

var _out: String = ""
var _from: int = 0
var _to: int = 0
var _every: int = 6
var _stills: int = 24
var _below: float = 0.5
var _world: World = null
var _busy: bool = false
var _next: int = 0
var _rows: Array[Dictionary] = []
var _layers: Array[CanvasLayer] = []
var _ink: ShaderMaterial = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 2000
	_out = OS.get_environment("GTAI_SEEN_OUT")
	_from = OS.get_environment("GTAI_SEEN_FROM").to_int()
	_to = OS.get_environment("GTAI_SEEN_TO").to_int()
	_every = maxi(_env("GTAI_SEEN_EVERY", "6").to_int(), 1)
	_stills = _env("GTAI_SEEN_STILLS", "24").to_int()
	_below = _env("GTAI_SEEN_BELOW", "0.5").to_float()
	_next = _from
	var packed: PackedScene = load(OS.get_environment("GTAI_SEEN_SCENE")) as PackedScene
	if packed == null or DirAccess.make_dir_recursive_absolute(_out) != OK:
		Log.error("seen", "needs GTAI_SEEN_SCENE and GTAI_SEEN_OUT")
		get_tree().quit(2)
		return
	var scene: Node = packed.instantiate()
	scene.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(scene)


static func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _process(_delta: float) -> void:
	if _busy:
		return
	if _world == null:
		_world = _find(get_tree().root, World) as World
		return
	var at: int = _world.context().clock.tick() if _world.context() != null else -1
	RenderingServer.render_loop_enabled = at >= _next - 30
	if at >= _to:
		_finish()
	elif at >= _next:
		_next = at + _every
		_busy = true
		await _sample(at)
		_busy = false


## The first node under `node` of the script class `kind`.
func _find(node: Node, kind: Script) -> Node:
	if is_instance_of(node, kind):
		return node
	for child: Node in node.get_children():
		var found: Node = _find(child, kind)
		if found != null:
			return found
	return null


func _sample(tick: int) -> void:
	var seen: RivetSeen = _find(get_tree().root, RivetSeen) as RivetSeen
	var rig: CutRig = seen._rivet() if seen != null else null
	if rig == null or not RivetFrames.drawn(rig) or rig.dead:
		return
	get_tree().paused = true
	var feet: Vector2 = rig.get_global_transform_with_canvas().origin
	var box: Rect2i = _box(feet)
	seen.visible = false
	var bare: Image = await _shot()
	MainRule.rule(get_tree().root, true)
	var off: Image = await _shot()
	var off_lit: Image = await _tinted(rig, null)
	MainRule.rule(get_tree().root, false)
	seen.visible = true
	_rival(seen)
	var on: Image = await _shot()
	var on_lit: Image = await _tinted(null if _ink != null else rig, seen)
	seen.visible = false
	var z: int = rig.z_index
	_lift(rig, true, TOP_Z)
	var whole: Image = await _shot()
	var whole_lit: Image = await _tinted(rig, null)
	_lift(rig, false, z)
	seen.visible = true
	var mask: PackedByteArray = Pixels.moved(whole, whole_lit, box)
	var n: int = mask.count(1)
	var row: Dictionary = {"tick": tick, "px": n, "x": feet.x, "y": feet.y}
	if n > 200:
		var shown: PackedByteArray = Pixels.moved(off, off_lit, box)
		row["off"] = Pixels.share(mask, shown, n)
		shown = Pixels.either(shown, Pixels.moved(bare, off, box))
		row["off_marked"] = Pixels.share(mask, shown, n)
		var marked: PackedByteArray = Pixels.moved(on, on_lit, box)
		if _ink != null:  # the ink figure is only where he is covered: seen or marked
			marked = Pixels.either(marked, Pixels.moved(off, off_lit, box))
		row["on"] = Pixels.share(mask, marked, n)
		_keep(row, off, on)
		_rows.append(row)
	get_tree().paused = false


func _box(feet: Vector2) -> Rect2i:
	var at: Vector2i = Vector2i(feet) - Vector2i(BOX.x / 2, BOX.y - 60)
	return Rect2i(at, BOX).intersection(Rect2i(get_viewport().get_visible_rect()))


func _rival(seen: RivetSeen) -> void:
	if _ink != null or OS.get_environment("GTAI_SEEN_RIVAL") != "ink":
		return
	_ink = ShaderMaterial.new()
	_ink.shader = load("res://dev/seen/seen_ink.gdshader")
	seen.paint = _ink
	var copy: BackBufferCopy = BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	seen.add_child(copy)
	seen.move_child(copy, 0)


func _keep(row: Dictionary, off: Image, on: Image) -> void:
	var share: float = row["off"]
	if share >= _below or _stills <= 0:
		return
	_stills -= 1
	var stem: String = _out.path_join("t%05d" % [row["tick"]])
	if off.save_png(stem + "_off.png") != OK or on.save_png(stem + "_on.png") != OK:
		Log.error("seen", "cannot write " + stem)


func _shot() -> Image:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _tinted(rig: CutRig, seen: RivetSeen) -> Image:
	var was: Color = rig.modulate if rig != null else Color.WHITE
	if rig != null:
		rig.modulate = TINT
	if seen != null:
		seen.modulate = TINT
	var out: Image = await _shot()
	if rig != null:
		rig.modulate = was
	if seen != null:
		seen.modulate = Color.WHITE
	return out


## Over every body and effect of its canvas, with the canvases above it hidden.
func _lift(rig: CutRig, up: bool, z: int) -> void:
	rig.z_as_relative = not up
	rig.z_index = z
	if up:
		_layers.clear()
		_above(get_tree().root)
	for c: CanvasLayer in _layers:
		c.visible = not up


func _above(node: Node) -> void:
	if node is CanvasLayer:
		var c: CanvasLayer = node
		if c.visible and c.layer > RenderLayers.canvas(&"actors"):
			_layers.append(c)
	for child: Node in node.get_children():
		_above(child)


func _finish() -> void:
	_busy = true
	var file: FileAccess = FileAccess.open(_out.path_join("rows.json"), FileAccess.WRITE)
	if not file.store_string(JSON.stringify(_rows)):
		Log.error("seen", "cannot write rows.json")
	Log.info("seen", "%d frames measured" % _rows.size())
	get_tree().quit(0)
