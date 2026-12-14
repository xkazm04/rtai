class_name CarryWarm
extends Node
## d40 frames: a weapon Rivet gains mid-fight no longer decodes his drawn strips on the frame he
## first runs or walks with it. RivetStripWarm warms the guns he carries at the load only; a gun
## picked from the gauntlet's card or off the ground loaded its armed run grid (12-33 ms), walk
## grid and equipped strip on the main thread the first frame his pose asked for them (gauntlet
## seed 1: 2282-2288 34 / 47 ms, 2828 67 ms, 3678 46 ms, all `rivet_*_eq_<gun>` cold loads).
## Each frame this looks at the guns in his carry slots and on the ground (WeaponPickups), and asks
## a worker for the strips of any it has not seen (RivetStripWarm.paths, through StreetStrips): a
## gun on the ground warms before he walks over it, a picked one during its draw. Only WHEN a
## decode runs moves, never a pixel. Off with `--strip-prefetch=off` (StreetStrips.prefetch).

var held: RivetHeldView = null
## How many guns were asked for (tests, the log).
var asked: int = 0
var _seen: Dictionary[StringName, bool] = {&"": true}


## Joins `view` (RivetHeldView._ready): its pilot's carry is read every frame.
static func attach(view: RivetHeldView) -> void:
	var w: CarryWarm = CarryWarm.new()
	w.name = "CarryWarm"
	w.held = view
	view.add_child(w)


func _process(_delta: float) -> void:
	var carry: RivetCarry = held.pilot.carry if held != null and held.pilot != null else null
	if carry == null:
		return
	for id: StringName in carry.slots:
		see(id)
	for item: WeaponPickups.Item in carry.ground.items:
		see(item.id)


## Asks for gun `id`'s strips under the view's art once (the carry's own load-time warm asked
## its first guns already; StreetStrips skips what is loaded or asked).
func see(id: StringName) -> void:
	if _seen.has(id):
		return
	_seen[id] = true
	var view: ViewMode = ViewMode.shared()
	if not view.cards:
		return
	asked += 1
	var weapons: Array[StringName] = [id, WeaponArtKey.of(id)]  # the strips' file key
	for path: String in RivetStripWarm.paths(view.art, weapons):
		StreetStrips.prefetch(path)
