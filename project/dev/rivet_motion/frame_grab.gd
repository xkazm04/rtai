extends Node
## n39 rivet: films any dev scene as stills, frame by frame (a movie is slow to write here; a png
## per frame is not, and ffmpeg turns the run into an mp4). The scene runs as always, with its own
## flags after `--`; this node only reads the viewport. Environment:
##   GTAI_GRAB_SCENE=<res:// scene>   the scene to run (the gauntlet, the arena, ...)
##   GTAI_GRAB_OUT=<abs dir>          f<frame>.png go there (unset: no pngs, the cell log only)
##   GTAI_GRAB_FRAMES=<a-b>           the frames to save (--fixed-fps 60: one frame = one tick)
##   GTAI_GRAB_EVERY=<n>              save every nth frame of the range (default 1)
##   GTAI_GRAB_CELLS=1                log the sheet, cell and drawn scale of every Rivet card on
##                                    each saved frame (which sheets disagree on his size)
##   GTAI_GRAB_HIT=<frame>:<hp>:<x>,<y>  staging: at this frame Rivet takes <hp> from a blow
##                                    travelling along <x>,<y> (ground axes); 999 kills him
##   GTAI_GRAB_OPEN=<frame>           staging: at this frame Rivet is told a foe was opened (the
##                                    counter stance, which no bot ever stands still for)
##   GTAI_GRAB_PERFECT=<frame>        staging: at this frame his view is told a perfect parry
##                                    landed (the deflect row, with a weapon out too)
##   GTAI_GRAB_STEER=<a>-<b>:<x>,<y>[:<action>...];...  staging: from frame a to b the stick
##                                    is held along x,y with the named actions (sprint, roll);
##                                    outside every span nothing is (a sprint that stops dead)

const NEEDS_WINDOW: bool = true

var out_dir: String = OS.get_environment("GTAI_GRAB_OUT")
var _from: int = 0
var _to: int = -1
var _every: int = 1
var _frame: int = 0
var _held: PackedStringArray = PackedStringArray()


func _ready() -> void:
	process_priority = 2000
	var span: String = OS.get_environment("GTAI_GRAB_FRAMES")
	_from = span.get_slice("-", 0).to_int()
	_to = span.get_slice("-", 1).to_int() if span.contains("-") else _from
	_every = maxi(OS.get_environment("GTAI_GRAB_EVERY").to_int(), 1)
	if out_dir != "":
		@warning_ignore("return_value_discarded")
		DirAccess.make_dir_recursive_absolute(out_dir)
	var scene: PackedScene = load(OS.get_environment("GTAI_GRAB_SCENE"))
	if scene == null:
		Log.error("grab", "GTAI_GRAB_SCENE names no scene")
		get_tree().quit(2)
		return
	add_child(scene.instantiate())
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)


func _process(_delta: float) -> void:
	_frame += 1
	_steer(OS.get_environment("GTAI_GRAB_STEER"))
	if _frame == OS.get_environment("GTAI_GRAB_OPEN").to_int():
		for n: Node in find_children("*", "RivetBeatsView", true, false):
			(n as RivetBeatsView).feel.on_opening(false, Vector2.RIGHT)
	if _frame == OS.get_environment("GTAI_GRAB_PERFECT").to_int():
		for n: Node in find_children("*", "RivetBeatsView", true, false):
			(n as RivetBeatsView).feel.on_guard(true, true, Vector2.RIGHT)
	var hit: PackedStringArray = OS.get_environment("GTAI_GRAB_HIT").split(":")
	if hit.size() == 3 and _frame == hit[0].to_int():
		var along: Vector2 = Vector2(
			hit[2].get_slice(",", 0).to_float(), hit[2].get_slice(",", 1).to_float()
		)
		for n: Node in find_children("*", "PlayerGuardView", true, false):  # there with n39 off too
			@warning_ignore("unsafe_cast")
			var arena: CombatArena = n.get(&"_arena") as CombatArena
			arena.hit_dir = along.normalized()
			arena.damage(arena.rivet, hit[1].to_float(), 0, &"cannon")


func _steer(spec: String) -> void:
	if spec == "":
		return
	var move: Vector2 = Vector2.ZERO
	var held: PackedStringArray = PackedStringArray()
	for part: String in spec.split(";", false):
		var bits: PackedStringArray = part.split(":")
		var span: String = bits[0]
		if bits.size() < 2 or _frame < span.get_slice("-", 0).to_int():
			continue
		if _frame > span.get_slice("-", 1).to_int():
			continue
		move = Vector2(bits[1].get_slice(",", 0).to_float(), bits[1].get_slice(",", 1).to_float())
		held = bits.slice(2)
	_axis(&"move_left", &"move_right", move.x)
	_axis(&"move_up", &"move_down", move.y)
	for action: String in _held:
		if not held.has(action):
			Input.action_release(StringName(action))
	for action: String in held:
		Input.action_press(StringName(action))
	_held = held


func _axis(neg: StringName, pos: StringName, v: float) -> void:
	Input.action_release(neg)
	Input.action_release(pos)
	if v != 0.0:
		Input.action_press(pos if v > 0.0 else neg, absf(v))


func _drawn() -> void:
	if _frame < _from or _frame > _to or (_frame - _from) % _every != 0:
		return
	if OS.get_environment("GTAI_GRAB_CELLS") != "":
		_cells()
	if out_dir == "":  # the cell log alone (a whole wave, no pngs)
		return
	var image: Image = get_viewport().get_texture().get_image()
	var err: Error = image.save_png(out_dir.path_join("f%05d.png" % _frame))
	if err != OK:
		Log.error("grab", "frame %d: %s" % [_frame, error_string(err)])


## One line per visible Rivet card and guard pose: the sheet it draws from, the cell, its scale;
## and where he stands, with the skids and starts his boots kicked so far.
func _cells() -> void:
	for n: Node in find_children("*", "RivetBeatsView", true, false):
		@warning_ignore_start("unsafe_cast")
		var sway: RivetSway = n.get(&"_sway") as RivetSway
		var arena: CombatArena = n.get(&"_arena") as CombatArena
		@warning_ignore_restore("unsafe_cast")
		var at: Vector2 = arena.rivet.pos if arena != null else Vector2.ZERO
		var kicks: Vector2i = Vector2i(sway.skids, sway.starts)
		Log.info("grab", "f=%d at=%.2f,%.2f skids,starts=%s" % [_frame, at.x, at.y, kicks])
	for n: Node in find_children("*", "Sprite2D", true, false):
		var card: Sprite2D = n as Sprite2D
		var path: String = str(card.get_meta(RivetFrames.ON, ""))
		if card is PlayerGuardPose and card.texture != null:
			path = card.texture.resource_path
		if path == "" or not card.is_visible_in_tree() or card.self_modulate.a == 0.0:
			continue
		var grid: Vector2i = Vector2i(card.hframes, card.vframes)
		var where: String = "f=%d sheet=%s cell=%d grid=%s" % [_frame, path, card.frame, grid]
		Log.info("grab", "%s scale=%.4f" % [where, card.global_scale.y])
