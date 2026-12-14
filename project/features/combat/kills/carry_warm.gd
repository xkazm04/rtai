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
var _guns: Array[StringName] = []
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
	_guns.append(id)
	Log.info("frames", "carry warm: %s's strips asked" % id)


## Asks for queued strips until `budget_us` is spent (at least one step a call). Returns how
## many requests are still waiting (paths of the gun in hand, and guns not yet listed).
func step(budget_us: int) -> int:
	var t0: int = Time.get_ticks_usec()
	while not (_paths.is_empty() and _guns.is_empty()):
		if _paths.is_empty():
			var id: StringName = _guns.pop_front()
			var weapons: Array[StringName] = [id, WeaponArtKey.of(id)]  # the strips' file key
			for art: String in WarmArts.arts():  # the boss pitch's art too (combined view)
				_paths.append_array(RivetStripWarm.paths(art, weapons))
		else:
			StreetStrips.prefetch(_paths[0])
			_paths.remove_at(0)
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	return _paths.size() + _guns.size()
