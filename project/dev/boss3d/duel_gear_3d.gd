extends "duel_bench_3d.gd"
## Play the actual workshop pilot. Only the live benchmark uses automatic physics.
const ROOT := "res://../build/round/servo/"
const LIMIT := 10800
const FRAMES: Dictionary[StringName, Array] = {
	&"sword": [180, 220, 236, 266, 270, 612, 635, 1072, 1283],
	&"pistol": [163, 182, 187, 201, 300, 354, 385, 397, 729],
	&"machine_gun": [163, 186, 194, 230, 331, 384, 392, 412, 789],
}
var _samples: Dictionary[String, Array] = {}
var _endings: Dictionary[String, int] = {}
var _mode := OS.get_environment("RTAI_DUEL_MODE")
var _style := StringName(OS.get_environment("RTAI_DUEL_STYLE"))


func _run() -> void:
	var kits := OS.get_environment("RTAI_DUEL_WEAPON").split(",", false)
	if (
		_style not in DuelCatalog3D.STYLES
		or kits.is_empty()
		or _mode not in ["review", "check", "bench"]
	):
		get_tree().quit(2)
		return
	for kit: String in kits:
		if not FRAMES.has(kit) or not await _pass(StringName(kit)):
			Log.warn("boss3d", "Incomplete Servo take for " + kit)
			get_tree().quit(1)
			return
	var data: Dictionary = {
		"schema": "gtai.boss3d_intervals/1",
		"px": str(get_viewport().get_visible_rect().size),
		"ticks": _endings,
		"usec": _samples
	}
	var ok: bool = _mode != "bench" or _save(ROOT + "bench.json", data)
	get_tree().quit(0 if ok else 1)


func _pass(kit: StringName) -> bool:
	var stage := DuelStage3D.new()
	stage.demo = true
	stage.boss_id = &"servo"
	stage.art = _style
	stage.weapon = kit
	add_child(stage)
	var ok: bool = true
	if _mode == "bench":
		var key := "servo-" + String(kit)
		_samples[key] = await _sample(stage.duel)
		_endings[key] = stage.pilot_ticks
		var receipt := {"kit": kit, "ticks": stage.pilot_ticks, "mission": _stats(stage.duel)}
		ok = stage.duel.hull <= 0 and _save(ROOT + String(kit) + "/bench.json", receipt)
	else:
		stage.set_physics_process(false)
		ok = await _record(stage)
	stage.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	return ok


func _record(stage: DuelStage3D) -> bool:
	var d := stage.duel
	var frames := _marks(stage.weapon)
	var saved: Array[int] = []
	var folder := ROOT + String(stage.weapon) + "/"
	var data: Dictionary = {
		"schema": "gtai.servo_take/1",
		"kit": stage.weapon,
		"style": stage.art,
		"px": str(get_viewport().get_visible_rect().size),
		"frames": saved,
		"events": [],
		"contacts": [],
		"traces": [],
		"hand_offscreen": 0,
		"helmet_offscreen": 0,
		"edge_min": INF if stage.weapon == &"sword" else 0.,
		"clamp_drift": 0,
	}
	while not d.ended() and stage.pilot_ticks < LIMIT:
		stage.advance_pilot()
		var step := stage.pilot_ticks
		if d.tick >= d.INTRO:
			_inspect(stage, data)
		if _mode == "review" and step in frames:
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			if img.save_png(ProjectSettings.globalize_path(folder + str(step) + ".png")) != OK:
				return false
			saved.append(step)
		elif step % 96 == 0:
			await get_tree().process_frame
	data["ticks"] = stage.pilot_ticks
	data["mission"] = _stats(d)
	data["outcome"] = "win" if d.hull <= 0 else "loss"
	return _save(folder + _mode + ".json", data) and d.hull <= 0


func _marks(kit: StringName) -> Array:
	var ticks: Array[int] = []
	for n: String in OS.get_environment("RTAI_DUEL_TICKS").split(",", false):
		ticks.append(int(n))
	return ticks if ticks else FRAMES[kit]


func _inspect(stage: DuelStage3D, data: Dictionary) -> void:
	var d := stage.duel
	var grip := stage.worker.grip
	if not d.cues.is_empty():
		var events: Array = data.events
		events.append(
			[
				stage.pilot_ticks,
				d.tick,
				d.move.id,
				d.combo,
				d.cues.duplicate(),
				snappedf(d.distance(), .01)
			]
		)
	if stage.weapon == &"sword":
		var low: float = data.edge_min
		data.edge_min = minf(low, grip.edge.y)
		if &"slash" in d.cues:
			var contacts: Array = data.contacts
			contacts.append([stage.pilot_ticks, _cut(stage, &"clang" in d.cues)])
	if &"fire" in d.cues or &"spray" in d.cues:
		var traces: Array = data.traces
		var forward := grip.frame.global_basis.z
		var ray := grip.impact - grip.muzzle
		var miss := snappedf(rad_to_deg(forward.angle_to(ray)), .001)
		traces.append([stage.pilot_ticks, miss, snappedf(ray.length(), .001)])
	if d.move.id == &"shear" and not d.broken and -d.left >= 0 and -d.left <= 16:
		for i: int in 2:
			var p: Vector3 = stage.rig.rotors[i].global_position
			if d.pattern.clamp_at(i, -d.left).distance_to(Vector2(p.x, p.z)) > .001:
				data.clamp_drift += 1
	if _mode == "check":
		return
	if not _visible(stage.camera, grip.root):
		data.hand_offscreen += 1
	if not _visible(stage.camera, stage.worker.helmet.global_position):
		data.helmet_offscreen += 1


## Visual QA only. Measure actual triangle intersections after both animation rigs
## and boss recoil. Keep this out of live play and the frame pacing run.
func _cut(stage: DuelStage3D, blocked: bool) -> String:
	var grip := stage.worker.grip
	var start := grip.root.lerp(grip.edge, .158)
	for child: Node in stage.rig.get_children():
		var part := child as MeshInstance3D
		if not part or not part.visible or not part.mesh:
			continue
		if blocked and part not in stage.rig.rotors:
			continue
		var a := part.to_local(start)
		var b := part.to_local(grip.edge)
		if part.get_aabb().intersects_segment(a, b) == null:
			continue
		var tri := part.mesh.get_faces()
		for i: int in range(0, tri.size(), 3):
			if Geometry3D.segment_intersects_triangle(a, b, tri[i], tri[i + 1], tri[i + 2]) != null:
				return part.mesh.resource_name
	return ""


func _visible(lens: Camera3D, point: Vector3) -> bool:
	return (
		not lens.is_position_behind(point)
		and get_viewport().get_visible_rect().has_point(lens.unproject_position(point))
	)


func _stats(d: DuelState3D) -> Dictionary:
	var g := d.gear
	return {
		"hp": d.hp,
		"hull": d.hull,
		"returns": d.returns,
		"shots": g.shots,
		"impacts": g.impacts,
		"focus_hits": g.focus_hits,
		"reloads": g.reloads,
		"blocks": g.reply.blocked,
		"pierces": g.reply.pierced,
	}


func _save(path: String, data: Dictionary) -> bool:
	var out := FileAccess.open(path, FileAccess.WRITE)
	return out and out.store_string(JSON.stringify(data))
