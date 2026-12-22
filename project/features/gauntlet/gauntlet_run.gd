class_name GauntletRun
extends RefCounted
## Run state shared with the pilot. A wave row contains only counters its observer measured.

const SCHEMA: String = "gtai.gauntlet-run/1"

var seed: int = 0
var wave: int = 0
var wave_timeout_s: int = 0
var picks: Array[Dictionary] = []
var mods: StatMods = StatMods.new()
var alive: bool = true
var capped: bool = false
var death_wave: int = -1
var profile: StringName = &"human"
var controls: StringName = &"legacy"
var waves: Array[Dictionary] = []
var death_by: StringName = &"unknown"
## wk 02 CL-04: rows granted before wave 1 (RunLoadout); written only when non-empty.
var loadout: Array[StringName] = []
## wk 02 CL-09: the run's scrap (null with --purse off).
var purse: RunPurse = null
## n43 run: the blocks taken, in order (RouteBlock.to_dict, with the open lanes); empty = no map.
var route: Array[Dictionary] = []


func begin_wave(enemies: Dictionary) -> void:
	wave += 1
	waves.append({"n": wave, "enemies": enemies})


func to_result() -> Dictionary:
	var result: Dictionary = {
		"schema": SCHEMA,
		"seed": seed,
		"profile": String(profile),
		"controls": String(controls),
		"wave_reached": wave,
		"waves": waves.duplicate(true),
		"picks": picks.duplicate(true),
		"mods": mods.to_dict(),
	}
	if wave_timeout_s > 0:
		result["wave_timeout_s"] = wave_timeout_s
	if not loadout.is_empty():
		var ids: Array[String] = []
		for id: StringName in loadout:
			ids.append(String(id))
		result["loadout"] = ids
	if purse != null:
		result["purse"] = purse.to_dict()
	if not route.is_empty():
		result["route"] = route.duplicate(true)
	if capped:
		result["capped"] = true
	if not alive:
		result["death"] = {
			"wave": death_wave if death_wave >= 0 else wave,
			"by": String(death_by) if death_by != &"" else "unknown"
		}
	return result
