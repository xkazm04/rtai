extends "res://tests/scenarios/scenario_quest1_input.gd"
## w07 VC-15: quest 1 played to "paid" through the bound input (scenario_quest1_input) with
## `--city-cover=on` (StageCover.mode): rounds stop at buildings, props and parked cars. It must
## still pay and replay bit-identically, and rounds stopped by the city must be above 0. Leaves
## quest1-city-cover.json (stopped by cells and cars, Rivet's hp at the end, deaths).


func run(tree: SceneTree) -> String:
	StageCover.mode = &"on"
	StageCover.by_cells = 0
	StageCover.by_cars = 0
	var reason: String = super.run(tree)
	StageCover.mode = &""
	var out: Dictionary = {
		"stopped_by_cells": StageCover.by_cells, "stopped_by_cars": StageCover.by_cars
	}
	out["quest1_input"] = reason if reason != "" else "pass"
	var err: String = write_evidence("quest1-city-cover.json", out)
	Log.info("scenario", "quest1 city cover: %s" % JSON.stringify(out))
	if reason == "" and StageCover.by_cells == 0:
		reason = "no round stopped at a building with --city-cover on"
	return reason if reason != "" else err


## The base verdict without its pinned final hash (rounds stopping at buildings change the run);
## it must still pay and replay identically.
func _verdict(s: Quest1Session, log: ReplayLog, out: Dictionary) -> String:
	if not s.paid():
		return "not paid: beat %s at tick %d" % [s.beat_id(), s.tick()]
	out["final_hash"] = log.final_hash
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var again: Quest1Session = Quest1Session.open(bus, data)
	var divergence: String = again.world.verify_replay(log)
	out["replay"] = "identical" if divergence == "" else divergence
	again.world.free()
	bus.free()
	data.free()
	return "" if divergence == "" else "the recorded input did not replay: %s" % divergence
