extends "res://dev/n40_roam/roam_probe.gd"
## n44 impact (dev): what a city car does to Rivet on foot. He stands in an east-bound lane; every
## EVERY ticks he is back on his mark and a car comes from too close to stop. Each hit is logged
## with his health; they come faster than he repairs, so he goes down and wakes at his start.
## Usage: node tools/dev/run.mjs project/dev/n40_roam/car_hits.tscn --windowed --
##   --impact-n44=on --roam-take=stand --roam-seconds=18

const Drive: GDScript = preload("res://tests/scenarios/scenario_vehicle_drive.gd")
const FIRST: int = 60
const EVERY: int = 150
const HITS: int = 7
const BACK_M: float = 11.0
const MPS: float = 14.0

var _next: int = FIRST
var _sent: int = 0
var _slot: int = -1
var _mark: Vector2 = Vector2.ZERO


func _ready() -> void:
	super._ready()
	_city.spawner.targets = CityTargets.street(40, 0, 0)
	_city.residency.update(_city.focus)
	var lane: Vector2 = Drive.call(&"_east_lane", _city)
	_mark = lane + Vector2(32.0, 0.0)
	_stand()


## Him on his mark in the lane, the last car gone.
func _stand() -> void:
	if _slot >= 0:
		_city.sim.kill(_slot)
	_city.focus = _mark
	_city.target = _mark
	_city.body.pos = _mark
	_stage.arena.rivet.pos = _mark


func _process(_delta: float) -> void:
	super._process(0.0)  # n40's probe steps on the clock's tick
	if _tick < _next or _sent >= HITS or not _stage.arena.rivet.alive():
		return
	_next = _tick + EVERY
	_sent += 1
	_stand()
	var from: Vector2 = _stage.arena.rivet.pos - Vector2(BACK_M, 0.0)
	var spec: Array = [SimConst.K_CAR, from.x, from.y, 1.0, 0.0, _sent % 3, 0, MPS, from.y, 0]
	_slot = _city.sim.spawn(PackedFloat64Array(spec))


func _on_damaged(h: Fighter, amount: float, weapon: StringName, at: Vector2, k: float) -> void:
	super._on_damaged(h, amount, weapon, at, k)
	if h == _stage.arena.rivet:
		Log.info("impact", "%s takes %.1f, %.1f left, tick %d" % [weapon, amount, h.hp, _tick])
