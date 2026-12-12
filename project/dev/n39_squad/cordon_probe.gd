extends Node
## n39 squad: one police chase with the unit's own numbers. The police_run episode (heat 3 forced
## at A, Rivet on its scripted route, reference backend) stepped here so each tick can be read:
## how many roadblocks were set, how many of them Rivet actually ran into (within MET_M: the block
## cut the road he was on), cars sent, plus the police_run tally. gtai.n39-cordon/1.
## Usage: godot --headless --path project res://dev/n39_squad/cordon_probe.tscn --
##   --out=<abs .json> [--mode=foot|car] [--seed=1] [--seconds=90]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--mode", "--seed", "--seconds"]
const Episode = preload("res://dev/sim/police_run_episode.gd")
const MET_M: float = 12.0


func _ready() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	var out: String = a.text("--out")
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag) and not LaunchArgs.is_known(flag):
			out = ""
	if not out.is_absolute_path():
		printerr("cordon_probe: --out=<abs .json> [--mode=foot|car] [--seed=1] [--seconds=90]")
		get_tree().quit(2)
		return
	_run.call_deferred(a, out)


func _run(a: ArenaArgs, path: String) -> void:
	var car: bool = a.text("--mode", "foot") == "car"
	var ep: Episode = Episode.new(int(a.number("--seed", 1.0)), car, 3, false)
	var ticks: int = Episode.HEAT_AT + roundi(a.number("--seconds", 90.0) * SimClock.TICK_RATE)
	var n: Dictionary = {"blocks": 0, "blocks_met": 0}
	var standing: bool = false
	var met: bool = false
	for tick: int in ticks:
		_step(ep, tick)
		var rb: CityRoadblock = ep.heat.roadblock
		if rb.placed > 0 and not standing:
			n["blocks"] += 1
			met = false
		standing = rb.placed > 0
		if standing and not met and ep.city.target.distance_to(rb.at) < MET_M:
			n["blocks_met"] += 1
			met = true
	n.merge(ep.tally.to_dict())
	n["schema"] = "gtai.n39-cordon/1"
	n["mode"] = "car" if car else "foot"
	n["cars_sent"] = ep.heat.dispatch.sent
	ep.world.free()
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(n, " ", true) + "\n")
	get_tree().quit(0 if ok else 1)


## Episode.run's own tick: the raise at HEAT_AT, Rivet along the route, the tally's sample.
func _step(ep: Episode, tick: int) -> void:
	if tick == Episode.HEAT_AT:
		ep._raise()
	var hot: bool = tick >= Episode.HEAT_AT
	if hot and ep.route.ok:
		var mps: float = Episode.CAR_MPS if ep.car else Episode.FOOT_MPS
		var p: Vector2 = ep.route.advance(mps * SimClock.TICK_DT)
		ep.city.focus = p
		ep.city.target = p
		if ep.car:
			ep.city.sim.set_obstacles(Episode.hull(p, ep.route.head))
	ep.world.loop().step()
	ep.tally.sample(tick, hot, ep.city.target, ep.heat, ep.city.sim.snapshot())
