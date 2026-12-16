extends Node
## Measure live frame intervals during combat. Never use fixed FPS or movie capture for this run.
const PATH: String = "res://../build/boss3d/intervals.json"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var samples: Dictionary[String, Array] = {}
	var endings: Dictionary[String, int] = {}
	for boss: StringName in DuelScore3D.catalog():
		for art: StringName in DuelCatalog3D.STYLES:
			var stage := DuelStage3D.new()
			stage.boss_id = boss
			stage.art = art
			stage.demo = true
			add_child(stage)
			var key: String = String(boss) + "-" + String(art)
			samples[key] = await _sample(stage.duel)
			endings[key] = stage.pilot_ticks
			if stage.duel.hull > 0:
				Log.warn("boss3d", "Incomplete benchmark for " + key)
				get_tree().quit(1)
				return
			stage.queue_free()
			await get_tree().process_frame
			await get_tree().process_frame
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	var data: Dictionary = {
		"schema": "gtai.boss3d_intervals/1",
		"px": str(get_viewport().get_visible_rect().size),
		"ticks": endings,
		"usec": samples
	}
	get_tree().quit(0 if file and file.store_string(JSON.stringify(data)) else 1)


func _sample(duel: DuelState3D) -> Array[int]:
	var times: Array[int] = []
	var previous: int = 0
	while duel.tick < 10800 and not duel.ended():
		await RenderingServer.frame_post_draw
		if duel.tick < duel.INTRO:
			continue
		var now: int = Time.get_ticks_usec()
		if previous:
			times.append(now - previous)
		previous = now
	return times
