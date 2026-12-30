class_name TellSet
extends RefCounted
## The stills of one run and the file that says what each shows (gtai.tell-stills/1).

const JPEG_QUALITY: float = 0.95

var rows: Array[Dictionary] = []
var size: Vector2i = Vector2i.ZERO
var _tasks: PackedInt64Array = []


## Saved off the main thread: a read back is dear enough.
func add(row: Dictionary, image: Image, folder: String) -> void:
	rows.append(row)
	var path: String = folder.path_join(str(row["file"]))
	@warning_ignore("return_value_discarded")
	_tasks.append(WorkerThreadPool.add_task(_save.bind(image, path)))


func add_bare(image: Image, folder: String, file: String) -> void:
	@warning_ignore("return_value_discarded")
	_tasks.append(WorkerThreadPool.add_task(_save.bind(image, folder.path_join(file))))


static func _save(image: Image, path: String) -> void:
	@warning_ignore("return_value_discarded")
	image.save_jpg(path, JPEG_QUALITY)


## How many blows that came have the last still of their wind-up.
func blows(landed: Dictionary[int, bool]) -> int:
	var n: int = 0
	for row: Dictionary in rows:
		var blow: int = row["blow"]
		n += 1 if row["part"] == "late" and landed.get(blow, false) else 0
	return n


func write(
	folder: String, kind: StringName, phase: int, ticks: int, tracks: Dictionary[int, TellTrack]
) -> bool:
	for id: int in _tasks:
		@warning_ignore("return_value_discarded")
		WorkerThreadPool.wait_for_task_completion(id)
	_tasks.clear()
	var landed: Dictionary[int, bool] = {}
	var starts: Array[int] = []
	for t: TellTrack in tracks.values():
		landed.merge(t.landed)
		starts.append_array(t.starts)
	for row: Dictionary in rows:
		row["came"] = landed.get(row["blow"], false)
	starts.sort()
	var doc: Dictionary = {
		"schema": "gtai.tell-stills/1",
		"kind": String(kind),
		"phase": phase,
		"ticks": ticks,
		"size": [size.x, size.y],
		"tell_starts": starts,
		"stills": rows,
	}
	var file: FileAccess = FileAccess.open(folder.path_join("stills.json"), FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(doc, " ", true))
