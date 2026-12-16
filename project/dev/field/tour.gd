extends "res://dev/field/walk.gd"
## Play each installed mission to a real outcome in one process, following the
## next-job prompts. Accelerate simulation here. Only bench measures pacing.


func _walk() -> void:
	_host.set_physics_process(false)
	await _settle()
	_msaa = get_viewport().msaa_3d
	var jobs: Array[String] = []
	for id: String in Roster.FOLDERS:
		if Roster.available(id):
			jobs.append(id)
	if jobs.is_empty():
		_errors.append("No jobs")
	else:
		await _chain(jobs)
	for error: String in _errors:
		Log.warn("field", error)
	get_tree().quit(0 if _errors.is_empty() else 1)


func _chain(jobs: Array[String]) -> void:
	var prefix: String = jobs[0] + " "
	var prior: int = 0
	for id: String in jobs:
		if not _focused(prefix):
			return
		await _tap(&"ui_accept")
		if prior and is_instance_id_valid(prior):
			_errors.append("Prior job still alive " + id)
			return
		if not _host._game or _host._id != id or get_tree().paused:
			_errors.append("Wrong handoff " + id)
			return
		prior = _host._game.get_instance_id()
		await _finish(id)
		if not _errors.is_empty():
			return
		prefix = tr(&"FIELD__NEXT").format({"job": ""})
	if not _focused(tr(&"DELIVERY__RESTART")):
		return
	await _tap(&"pause")
	await _capture("tour-cleared")
	if _host._ui._session.cleared.size() != jobs.size() or is_instance_id_valid(prior):
		_errors.append("Incomplete board")
	if get_viewport().msaa_3d != _msaa or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		_errors.append("Viewport leak")


func _finish(id: String) -> void:
	var ticks: int = 0
	while not _host._ending and ticks < 10800:
		_host.advance(true)
		ticks += 1
		if ticks % 50 == 0:
			await RenderingServer.frame_post_draw
	if not _host._ending or not get_tree().paused or _host._game.get(&"outcome") != &"win":
		_errors.append("Job %s incomplete at %d" % [id, ticks])
		return
	var receipt: Dictionary = _host._run.receipt()
	if receipt["id"] != id or receipt["ticks"] != ticks or receipt["outcome"] != "win":
		_errors.append("Bad mission receipt " + id)
	if ticks < 3600:
		_errors.append("Short run " + id)
	await _settle()
	await _capture("tour-" + id)
