class_name CarryWarm
extends Node
## d40 frames: a weapon Rivet gains mid-fight no longer decodes his drawn strips on the frame he
## first runs or walks with it. RivetStripWarm warms the guns he carries at the load only; a gun
## picked from the gauntlet's card or off the ground loaded its armed run grid (12-33 ms), walk
## grid and equipped strip on the main thread the first frame his pose asked for them (gauntlet
## seed 1: 2282-2288 34 / 47 ms, 2828 67 ms, 3678 46 ms, all `rivet_*_eq_<gun>` cold loads).
## Each frame this looks at the gun in his hand, his carry slots and wheel, and the guns on the
## ground (WeaponPickups, a dead guard's rifle drop); the strips of any it has not seen
## (RivetStripWarm.paths) are asked of a worker through StreetStrips, a few a frame inside
## BUDGET_US (asking all of a gun's at once cost a 15 ms frame): a gun on the ground warms before
## he walks over it, a picked one during its draw (quest 1 at Dock 9: the Gloria's and the
## guard rifle's run grids, 22-24 ms each, were cold). Only WHEN a decode runs
## moves, never a pixel. Off with `--strip-prefetch=off` (StreetStrips.prefetch).

## The main-thread time a frame may spend asking (a request opens the strip's import first).
const BUDGET_US: int = 1500

var held: RivetHeldView = null
## How many guns were seen with cards on (tests, the log).
var asked: int = 0
var _seen: Dictionary[StringName, bool] = {&"": true}
## [gun id, art key] lists still to make.
var _guns: Array[Array] = []
var _paths: PackedStringArray = PackedStringArray()


## Joins `view` (RivetHeldView._ready): its pilot's carry is read every frame.
static func attach(view: RivetHeldView) -> void:
	var w: CarryWarm = CarryWarm.new()
	w.name = "CarryWarm"
	w.held = view
	view.add_child(w)


func _process(_delta: float) -> void:
	if held != null and held.pilot != null:
		see(held.pilot.hold.held)  # quest 1: the story's gun is held, not slotted
		var carry: RivetCarry = held.pilot.carry
		if carry != null:
			for id: StringName in carry.slots:
				see(id)
			for id: StringName in carry.first_seen:  # wheel controls: the wheel's guns
				see(id)
			for item: WeaponPickups.Item in carry.ground.items:
				see(item.id)
		if held.arena != null and not held.arena.rifle_drops.is_empty():
			see(RivetCarry.RIFLE)  # a dead guard's rifle on the ground (quest 1's pickup)
	@warning_ignore("return_value_discarded")
	step(BUDGET_US)


## Queues gun `id` once (the carry's own load-time warm asked its first guns already;
## StreetStrips skips what is loaded or asked).
func see(id: StringName) -> void:
	if _seen.has(id):
		return
	_seen[id] = true
	if not ViewMode.shared().cards:
		return
	asked += 1
	for art: String in WarmArts.arts():  # the boss pitch's art too (combined view): one list a step
		_guns.append([id, art])
	Log.info("frames", "carry warm: %s's strips asked" % id)


## Asks for queued strips until `budget_us` is spent (at least one step a call). Returns how
## many requests are still waiting (paths of the gun in hand, and guns not yet listed).
func step(budget_us: int) -> int:
	var t0: int = Time.get_ticks_usec()
	while not (_paths.is_empty() and _guns.is_empty()):
		if _paths.is_empty():
			var job: Array = _guns.pop_front()
			var id: StringName = job[0]
			var art: String = job[1]
			var weapons: Array[StringName] = [id, WeaponArtKey.of(id)]  # the strips' file key
			_paths = RivetStripWarm.paths(art, weapons)
			_paths.append_array(held_paths(id, art))
		else:
			_ask(_paths[0])
			_paths.remove_at(0)
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	return _paths.size() + _guns.size()


## The gun's held part at `art`'s pitch (HeldPitchArt: its full and small cuts, empty ones too),
## which RivetHeldView._swap `load()`s on his first frame holding it (20 ms, night-on gauntlet).
static func held_paths(id: StringName, art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var key: String = art.substr(1)
	if not (art.begins_with("p") and key.is_valid_int()):
		return out
	var r: HeldPitchRow = HeldPitchArt.shipped().row(id, float(key.to_int()))
	if r != null:
		for path: String in [r.art, r.small, r.empty, r.empty_small]:
			if not path.is_empty() and ResourceLoader.exists(path):
				@warning_ignore("return_value_discarded")
				out.append(path)
	return out


## A strip goes through StreetStrips (get_tex collects it); any other art through the loader's
## cache, which the later `load()` finds.
static func _ask(path: String) -> void:
	if path.begins_with(StreetWalkerCards.DIR):
		StreetStrips.prefetch(path)
	elif TextureThreads.allowed() and not ResourceLoader.has_cached(path):
		@warning_ignore("return_value_discarded")
		ResourceLoader.load_threaded_request(path)
