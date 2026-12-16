class_name StreetStrips
extends RefCounted
## perf L3 (d9): the street cast's whole-figure strips, loaded once and shared by every card.
## A fall grid (about 3000 x 1500 RGBA, lossless) decoded on the frame of a death cost 15-28 ms on
## the main thread (the riot's p99.9; LEDGER L3). A full rig's card now asks the ResourceLoader for
## its row's fall grid on a worker thread when the card is first stepped (prefetch_fall), and the
## view's walk grids once per art, so the death finds the strip decoded. get_tex() returns the same
## Texture2D as a plain load() did (it waits for an in-flight request, or loads in place): only WHEN
## the decode runs moves, never a pixel. `-- --strip-prefetch=off` = load on first use (the before);
## headless never asks a worker and loads on first use (TextureThreads: the dummy renderer is not
## thread-safe).
## PF-06a: every get_tex that decodes on the calling frame is counted: a `cold` miss (no earlier
## request: a synchronous load()) or a `late` warm (a worker request still in flight, so
## load_threaded_get blocked; WLD-07 forbids that wait). stats() is what FightFrames writes.

const PREF: StringName = &"street_fall_pref"
## The first misses kept with their path, ms and frame (the counts go on past it).
const KEEP_MISSES: int = 64

static var _tex: Dictionary[String, Texture2D] = {}
static var _asked: Dictionary[String, bool] = {}
static var _warm_art: String = ""
static var _cold: int = 0
static var _late: int = 0
static var _miss_ms: float = 0.0
static var _misses: Array[Dictionary] = []
## The sim tick a miss happened at (FightFrames sets it for its run); -1 without one.
static var tick_source: Callable = Callable()


static func enabled() -> bool:
	return LaunchArgs.value("--strip-prefetch") != "off"


## The strip at `path`, decoded once (a prefetched one is collected from its worker).
static func get_tex(path: String) -> Texture2D:
	var t: Texture2D = _tex.get(path, null)
	if t != null:
		return t
	var t0: int = Time.get_ticks_usec()
	var kind: String = "cold"
	if _asked.has(path):
		@warning_ignore("return_value_discarded")
		_asked.erase(path)
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
		kind = "" if status == ResourceLoader.THREAD_LOAD_LOADED else "late"
		t = ResourceLoader.load_threaded_get(path) as Texture2D
	if t == null:
		t = load(path) as Texture2D
	_tex[path] = t
	if kind != "":
		_count(kind, path, (Time.get_ticks_usec() - t0) / 1000.0)
	return t


## PF-06a counts since the start or the last reset: cold misses, late warms, their ms, the first
## KEEP_MISSES of them as {kind, path, ms, frame}.
static func stats() -> Dictionary:
	return {
		"cold": _cold,
		"late": _late,
		"miss_ms": snappedf(_miss_ms, 0.01),
		"entries": _tex.size(),
		"misses": _misses.duplicate(),
	}


static func reset_stats() -> void:
	_cold = 0
	_late = 0
	_miss_ms = 0.0
	_misses.clear()


static func _count(kind: String, path: String, ms: float) -> void:
	if kind == "cold":
		_cold += 1
	else:
		_late += 1
	_miss_ms += ms
	if _misses.size() < KEEP_MISSES:
		(
			_misses
			. append(
				{
					"kind": kind,
					"path": path,
					"ms": snappedf(ms, 0.01),
					"frame": Engine.get_process_frames(),
					"tick": tick_source.call() if tick_source.is_valid() else -1,
				}
			)
		)


## True once `path` is decoded here or asked of a worker (n12: what RivetStripWarm fetched).
static func known(path: String) -> bool:
	return _tex.has(path) or _asked.has(path)


## Complete an unused request without blocking. Returns false only while
## decoding. A disabled prefetch must never turn into a cold load here.
static func collect_if_ready(path: String) -> bool:
	if not _asked.has(path):
		return true
	if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return false
	@warning_ignore("return_value_discarded")
	get_tex(path)
	return true


## Starts a worker-thread decode of `path` unless it is loaded, asked for, or prefetch is off.
static func prefetch(path: String) -> void:
	if path.is_empty() or _tex.has(path) or _asked.has(path) or not enabled():
		return
	if not TextureThreads.allowed():  # headless: the dummy renderer is not thread-safe
		return
	if ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
		_asked[path] = true


## Once per card: the fall grid its row draws when down (StreetWalkerFall.path_of), and on the
## first card of a view art that art's walk grids.
static func prefetch_fall(rig: CutRig, art: String, row: String) -> void:
	var card: Sprite2D = rig.head_card
	if card == null or card.has_meta(PREF):
		return
	card.set_meta(PREF, true)  # once per card: the step's guard is this one meta read
	if art != _warm_art:
		_warm_art = art
		var walks: Dictionary = StreetWalkerCards.WALKS.get(art, {})
		for key: String in walks:
			prefetch(StreetWalkerCards.DIR + art + "/" + str(walks[key]))
		for key: String in StreetWalkerHit.GRIDS:
			prefetch(StreetWalkerCards.DIR + str(StreetWalkerHit.GRIDS[key]))
		for key: String in StreetWalkerHit.SITE_GRIDS:
			for site: String in StreetWalkerHit.SITE_GRIDS[key].values():
				prefetch(StreetWalkerCards.DIR + site)
		for key: String in StreetHitClass.GRIDS:
			for cls: String in StreetHitClass.GRIDS[key].values():
				prefetch(StreetWalkerCards.DIR + cls)
	var grid: String = StreetWalkerFall.path_of(art, row)
	if not grid.is_empty():
		prefetch(StreetWalkerCards.DIR + grid)
