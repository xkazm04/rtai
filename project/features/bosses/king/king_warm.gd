class_name KingWarm
extends RefCounted
## n40 bossart (render only, `--bossart-n40`): the King's fight opened with a stutter (play-pass:
## frames of 50-90 ms in the King's body view at 0, ~31, ~34 and later): his textures (the bust
## sheets, the blow rows, the reel, the legs, the car walls, the gang's parts) were each loaded
## with `load()` on the frame a pose first asked for them; a 1800 x 3780 blow sheet took 50-70 ms
## to decode. When his view first runs, every png of his art at the view's pitch is requested on
## the loader's threads; the later `load()` calls find them in the resource cache (or wait for a
## load already under way). Tried and dropped: one synchronous load per frame (each big sheet
## then cost its 50-70 ms on one frame). Nothing drawn changes.

const ROOT: String = "res://features/bosses/king/art/p%d/"
## The main-thread time a poll may spend collecting (each collect hands a big sheet over).
const POLL_US: int = 1500

## The paths requested (until collected) and the textures held so the cache keeps them.
static var _pending: Array[String] = []
static var _held: Array[Resource] = []
static var _started: Dictionary[int, bool] = {}
## How many were requested in all.
static var requested: int = 0
static var _boss_pitch: int = -1


## d40 frames: on by default with the kill warm (load timing only, ImpactN40.warm); an explicit
## `--bossart-n40=off` (or a forced BossArtN40) is the before.
static func on() -> bool:
	if BossArtN40.forced >= 0 or LaunchArgs.has(BossArtN40.FLAG):
		return BossArtN40.on()
	return BossArtN40.on() or ImpactN40.warm()


## Each frame of his view: the first frame at a pitch requests its art, then collects it. d40:
## the combined view's boss pitch is asked too: the view eases to it as he engages, and his
## p55 strip then loaded on the swap frame (KingArt._swap, 16 ms at frame 32 of the duel).
static func step(pitch: int) -> void:
	start(pitch)
	start(boss_pitch())
	poll()


## The combined view's boss art pitch (`p55` -> 55), or 0 when the view does not ease.
static func boss_pitch() -> int:
	if _boss_pitch < 0:
		var row: ViewPitch = ViewPitch.of(ViewMode.shared().id)
		var key: String = row.boss_art.substr(1)
		var ok: bool = row.eases() and row.boss_art.begins_with("p") and key.is_valid_int()
		_boss_pitch = int(key) if ok else 0
	return _boss_pitch


## Requests every png under his art folder for `pitch` (once per pitch), the bust sheets first.
static func start(pitch: int) -> void:
	# Headless (TextureThreads): the dummy renderer is not thread-safe, his art loads on first use.
	if not on() or not TextureThreads.allowed() or _started.has(pitch):
		return
	_started[pitch] = true
	for path: String in queue_of(pitch):
		if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
			_pending.append(path)
			requested += 1


## Collects what has finished loading (cheap once the list is empty).
static func poll() -> void:
	if _pending.is_empty():
		return
	var still: Array[String] = []
	var t0: int = Time.get_ticks_usec()
	for path: String in _pending:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS or Time.get_ticks_usec() - t0 > POLL_US:
			still.append(path)  # d40: the rest are collected next frame (7 ms in one frame)
		elif status == ResourceLoader.THREAD_LOAD_LOADED:
			_held.append(ResourceLoader.load_threaded_get(path))
	_pending = still


## The pngs of his art at a pitch not yet in the cache, the bust sheets first.
static func queue_of(pitch: int) -> Array[String]:
	var first: Array[String] = []
	var rest: Array[String] = []
	for path: String in pngs(ROOT % pitch):
		if ResourceLoader.has_cached(path):
			continue
		if path.get_file().begins_with("king_bust"):
			first.append(path)
		else:
			rest.append(path)
	return first + rest


## The png paths under `dir` and its sub-folders.
static func pngs(dir: String) -> Array[String]:
	var out: Array[String] = []
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for entry: String in ResourceLoader.list_directory(dir):
		if entry.ends_with("/"):
			out.append_array(pngs(dir + entry))
		elif entry.ends_with(".png"):
			out.append(dir + entry)
	return out
