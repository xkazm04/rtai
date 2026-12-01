extends SceneTree
## n33 foes b17: does every big attack show a readable pose at 32 px/m? Per kind the real squad AI
## runs one attack against a pinned Rivet SE of the foe; the view is photographed on a plain matte
## at the tick before the tell (idle), mid-tell and the tick the tell ends (strike), at 32 and 64
## px/m. Writes tells_<ppm>.png (rows = kinds in KINDS order, columns idle | mid | strike) and
## tells.json (gtai.foe-tells/1).
## node tools/dev/run.mjs tell_stills --windowed --out=<abs dir> [--pitch=55] [--foe-sig=<kinds>]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--pitch", "--foe-sig"]
const SELF: String = "res://dev/foes_n33/tell_stills.gd"


func _initialize() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var out: String = args.text("--out")
	if not out.is_absolute_path():
		printerr("tell_stills needs --out=<absolute dir>")
		quit(2)
		return
	var src: GDScript = GDScript.new()
	src.source_code = _rig_source()
	if src.reload() != OK:
		quit(1)
		return
	var rig: Node = src.new()
	rig.set("out", out)
	rig.set("pitch", 55 if args.text("--pitch").is_empty() else args.text("--pitch").to_int())
	rig.set("sig", args.text("--foe-sig"))
	root.add_child(rig)


## The rig half is the "#|" comment block below: it names game classes, which a -s script cannot
## compile before the autoloads exist, so it is compiled here, after them.
func _rig_source() -> String:
	var text: String = 'extends "res://dev/cast/cast_lineup.gd"\n'
	var own: String = FileAccess.get_file_as_string(SELF)
	for line: String in own.split("\n"):
		if line.begins_with("#|"):
			text += line.substr(2) + "\n"
	return text

#|## label, archetype, Rivet distance in metres (melee: inside the weapon reach).
#|const KINDS: Array = [
#|	["riot_baton", &"riot_cop", 1.2],
#|	["thug_claw", &"robot_thug", 1.5],
#|	["rocket_trooper", &"rocket_trooper", 8.0],
#|	["robot_gunner", &"robot_gunner", 7.0],
#|	["shield_lunge", &"shield_robot", 1.8],
#|	["turret", &"sentry_turret", 8.0],
#|	["war_stomp", &"war_machine", 2.5],
#|	["war_cannon", &"war_machine", 10.0],
#|]
#|const PPMS: Array[int] = [32, 64]
#|const SHOTS: Array[String] = ["idle", "mid", "strike"]
#|const MAX_TICKS: int = 360
#|const BOX_M: float = 6.0
#|var out: String = ""
#|var pitch: int = 55
#|var sig: String = ""
#|var _shots: Dictionary[String, Dictionary] = {}
#|var _report: Dictionary = {}
#|
#|func _ready() -> void:
#|	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
#|	ViewMode.select("combo")
#|	ViewMode.shared().set_pitch(float(pitch))
#|	ViewMode.shared().art = "p%d" % pitch
#|	_ppm = 32
#|	var host: ArenaRigs = _open_wave()
#|	if host == null:
#|		_fail("no street host")
#|		return
#|	for kind: Array in KINDS:
#|		var label: String = kind[0]
#|		var id: StringName = kind[1]
#|		var dist: float = kind[2]
#|		await _one(label, id, dist)
#|	var ok: bool = _write()
#|	_session.close()
#|	get_tree().quit(0 if ok else 1)
#|
#|func _step() -> void:
#|	_session.step()
#|	for h: Fighter in _arena.hostiles:
#|		if h.pos.distance_to(MARK) > 40.0 and h.alive():
#|			h.pos = PARK
#|	_arena.rivet.hp = _arena.rivet.max_hp
#|	await get_tree().process_frame
#|	await RenderingServer.frame_post_draw
#|
#|## The tell counter the sim runs for this foe (0 = not telling) and whether it struck.
#|func _tell_of(h: Fighter, m: SquadMind) -> int:
#|	if m.shield != null and m.shield.lunge_left > 0:
#|		return 0
#|	return h.swing_left + h.tell_left
#|
#|func _one(label: String, id: StringName, dist: float) -> void:
#|	for h: Fighter in _arena.hostiles:
#|		h.pos = PARK
#|	var foe: Fighter = _arena.squad_ai.spawn_member(_arena, MARK, id)
#|	_open_pit()
#|	var mind: SquadMind = _arena.squad_ai.mind_for(foe)
#|	if mind.agent.melee():
#|		mind.agent.cooldown = 30  # n35: it swings on tick 1; hold it for the idle still
#|	foe.hp = 1000.0
#|	foe.max_hp = 1000.0
#|	var dir: Vector2 = Vector2(1, 1).normalized()
#|	var total: int = 0
#|	var seen: int = 0
#|	var left_prev: int = 0
#|	var ticks: Dictionary = {}
#|	var forced: bool = false
#|	var forced_note: bool = false
#|	_shots[label] = {}
#|	for t: int in MAX_TICKS:
#|		_arena.rivet.pos = foe.pos + dir * dist
#|		if forced:
#|			await _force(foe, mind, total == 0 and left_prev == 0)
#|		else:
#|			await _step()
#|		if t == 150 and total == 0:
#|			forced = true
#|			forced_note = true
#|		var left: int = _tell_of(foe, mind)
#|		if left > 0 and left_prev == 0:
#|			total = left
#|			seen = 0
#|			ticks["onset"] = t
#|		if left == 0 and total == 0 and t % 10 == 5:
#|			_shots[label]["idle"] = await _snap(foe)
#|		if left > 0:
#|			seen += 1
#|			if seen == maxi(total / 2, 1) and not _shots[label].has("mid"):
#|				_shots[label]["mid"] = await _snap(foe)
#|		elif left_prev > 0 and not _shots[label].has("strike"):
#|			_shots[label]["strike"] = await _snap(foe)
#|			ticks["strike"] = t
#|			break
#|		left_prev = left
#|	_report[label] = {
#|		"archetype": String(id),
#|		"dist_m": dist,
#|		"tell_ticks": total,
#|		"tell_s": total * SimClock.TICK_DT,
#|		"state": EnemyAgent.State.keys()[mind.agent.state],
#|		"ticks": ticks,
#|		"forced_state": forced_note,
#|	}
#|	foe.hp = 0.0
#|	foe.pos = PARK
#|
#|## One photo per ppm of the foe at the viewport; Rivet and the floor shadow are off.
#|func _snap(foe: Fighter) -> Dictionary:
#|	var by: Dictionary = {}
#|	for ppm: int in PPMS:
#|		_ppm = ppm
#|		_view.print_stage.zoom = ppm / SimConst.PX_PER_M
#|		_view.print_stage.place(foe.pos)
#|		_view.print_stage.camera.force_update_scroll()
#|		_shadow.hide()
#|		_hide_rivet(true)
#|		await get_tree().process_frame
#|		await RenderingServer.frame_post_draw
#|		var foot: Vector2 = (
#|			get_viewport().get_canvas_transform() * (foe.pos * SimConst.PX_PER_M)
#|		)
#|		var side: int = int(BOX_M * ppm)
#|		var rect: Rect2i = Rect2i(
#|			Vector2i(foot) - Vector2i(side / 2, int(side * 0.7)), Vector2i(side, side)
#|		)
#|		by[ppm] = get_viewport().get_texture().get_image().get_region(rect)
#|		by["cell"] = _cell_of(foe)
#|		_hide_rivet(false)
#|		_shadow.show()
#|	return by
#|
#|## n35: the view re-shows his rig in the frame, so his items leave every render layer.
#|func _hide_rivet(off: bool) -> void:
#|	for n: Node in _scene.find_children("*", "Node2D", true, false):
#|		if n is CutRig and (n as CutRig).actor_id == _arena.rivet.id:
#|			for item: Node in [n] + n.find_children("*", "CanvasItem", true, false):
#|				(item as CanvasItem).visibility_layer = 0 if off else 1
#|
#|## n35: the studio lay outside the pit bounds, so the real AI never attacked (forced rows).
#|func _open_pit() -> void:
#|	var pit: EnemyPit = _arena.squad_ai.pit
#|	pit.bounds = pit.bounds.expand(MARK + Vector2.ONE * 20.0).expand(MARK - Vector2.ONE * 20.0)
#|
#|## The visible card nearest this foe (n35: by name it took a parked dead war machine's card).
#|func _cell_of(foe: Fighter) -> String:
#|	var at: Vector2 = foe.pos * SimConst.PX_PER_M
#|	var near: float = 2.0 * SimConst.PX_PER_M
#|	var cell: String = "rig"
#|	for n: Node in _scene.find_children("*", "Sprite2D", true, false):
#|		var s: Sprite2D = n as Sprite2D
#|		var path: String = s.texture.resource_path if s.texture != null else ""
#|		var d: float = s.global_position.distance_to(at)
#|		if s.is_visible_in_tree() and path.contains("/art/view/") and d < near:
#|			cell = "%s#%d,%d" % [path.get_file(), s.frame_coords.x, s.frame_coords.y]
#|			near = d
#|	return cell
#|
#|func _write() -> bool:
#|	@warning_ignore("return_value_discarded")
#|	DirAccess.make_dir_recursive_absolute(out)
#|	for ppm: int in PPMS:
#|		_sheet(ppm)
#|	for label: String in _shots:
#|		var by: Dictionary = _shots[label]
#|		var row: Dictionary = _report[label]
#|		row["cells"] = {}
#|		for shot: String in by:
#|			row["cells"][shot] = by[shot]["cell"]
#|		row["diff"] = _diffs(by)
#|	var json: Dictionary = {
#|		"schema": "gtai.foe-tells/1", "pitch": pitch, "foe_sig": sig, "kinds": _report
#|	}
#|	var file: FileAccess = FileAccess.open(out.path_join("tells.json"), FileAccess.WRITE)
#|	return file != null and file.store_string(JSON.stringify(json, "  ", true) + "\n")
#|
#|func _sheet(ppm: int) -> void:
#|	var side: int = int(BOX_M * ppm)
#|	var sheet: Image = Image.create(side * 3, side * KINDS.size(), false, Image.FORMAT_RGBA8)
#|	sheet.fill(Color.MAGENTA)
#|	for r: int in KINDS.size():
#|		for c: int in 3:
#|			var shot: Dictionary = _shots[str(KINDS[r][0])].get(SHOTS[c], {})
#|			var img: Image = shot.get(ppm)
#|			if img != null:
#|				img.convert(Image.FORMAT_RGBA8)
#|				sheet.blit_rect(img, Rect2i(0, 0, side, side), Vector2i(c * side, r * side))
#|	@warning_ignore("return_value_discarded")
#|	sheet.save_png(out.path_join("tells_%d.png" % ppm))
#|
#|func _diffs(by: Dictionary) -> Dictionary:
#|	var res: Dictionary = {}
#|	for ppm: int in PPMS:
#|		var idle: Image = _img(by, "idle", ppm)
#|		for other: String in ["mid", "strike"]:
#|			var img: Image = _img(by, other, ppm)
#|			res["%s_%d_%s" % ["idle", ppm, other]] = _measure(idle, img)
#|	return res
#|
#|func _ink(img: Image) -> Rect2i:
#|	var box: Rect2i = Rect2i()
#|	var first: bool = true
#|	for y: int in img.get_height():
#|		for x: int in img.get_width():
#|			if _far(img.get_pixel(x, y), CastPlate.PAPER):
#|				box = Rect2i(x, y, 1, 1) if first else box.expand(Vector2i(x, y))
#|				first = false
#|	return box
#|
#|func _far(a: Color, b: Color) -> bool:
#|	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12
#|
#|func _measure(a: Image, b: Image) -> Dictionary:
#|	if a == null or b == null:
#|		return {"changed_px": 0, "bbox_growth_px": [0, 0], "note": "missing shot"}
#|	var ba: Rect2i = _ink(a)
#|	var bb: Rect2i = _ink(b)
#|	var union: Rect2i = ba.merge(bb)
#|	var changed: int = 0
#|	for y: int in range(union.position.y, union.end.y):
#|		for x: int in range(union.position.x, union.end.x):
#|			if _far(a.get_pixel(x, y), b.get_pixel(x, y)):
#|				changed += 1
#|	return {
#|		"changed_px": changed,
#|		"bbox_idle": [ba.size.x, ba.size.y],
#|		"bbox_other": [bb.size.x, bb.size.y],
#|		"bbox_growth_px": [bb.size.x - ba.size.x, bb.size.y - ba.size.y],
#|	}
#|
#|func _img(by: Dictionary, shot: String, ppm: int) -> Image:
#|	var one: Dictionary = by.get(shot, {})
#|	return one.get(ppm)
#|
#|
#|## No attack came from the real AI: set the sim's own tell counter by hand (as the cast pose
#|## probes do) and let the view draw whatever it draws for it. The AI is not stepped.
#|func _force(foe: Fighter, mind: SquadMind, first: bool) -> void:
#|	var arch: EnemyRoster.Archetype = mind.agent.arch
#|	if first:
#|		foe.facing = Vector2(1, 1).normalized()
#|		foe.swing_tick = _arena.tick
#|		if mind.agent.melee():
#|			foe.swing_left = arch.telegraph_ticks
#|		else:
#|			foe.tell_left = arch.telegraph_ticks
#|	else:
#|		foe.swing_left = maxi(foe.swing_left - 1, 0)
#|		foe.tell_left = maxi(foe.tell_left - 1, 0)
#|		if foe.swing_left + foe.tell_left == 0 and not mind.agent.melee():
#|			mind.agent.shot_tick = _arena.tick + 1
#|	_arena.tick += 1
#|	await get_tree().process_frame
#|	await RenderingServer.frame_post_draw
