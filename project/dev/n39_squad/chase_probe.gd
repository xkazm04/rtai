extends "res://dev/n39_vehicles/car_reel.gd"
## n39 squad, round 2: the vehicles lane's chase reel (`--car-reel=chase`) with a log line a
## second: the wanted level, the sedan, each hunting cruiser's gap, the cordon's roadblock.
## Run: tools/dev/run.mjs <this .tscn> --quit-after=2100 -- --car-reel=chase --n39=on

var _ticks: int = 0


func _physics_process(_delta: float) -> void:
	_ticks += 1
	if _ticks % SimClock.TICK_RATE != 0 or get_child_count() == 0:
		return
	var world: World = get_child(0).get_node("World") as World
	var svc: VehicleService = world.vehicles
	var car: VehicleBody = svc.driving
	if car == null:
		return
	var gaps: PackedStringArray = PackedStringArray()
	if svc.night != null and svc.night.pursuit != null:
		for id: int in svc.night.pursuit.cars:
			for b: VehicleBody in svc.cars:
				if b.id == id:
					@warning_ignore("return_value_discarded")
					gaps.append(
						"%d m at %.0f m/s" % [roundi(b.pos.distance_to(car.pos)), b.speed()]
					)
	var block: String = "-"
	var level: int = 0
	for sys: WorldSystem in world.loop()._systems:
		if sys is CityHeat:
			var heat: CityHeat = sys
			level = heat.meter.level
			if heat.roadblock.placed > 0:
				block = "%d m" % roundi(heat.roadblock.at.distance_to(car.pos))
	Log.info(
		"chase",
		(
			"%d s level %d sedan %.0f m/s cruisers [%s] block %s"
			% [_ticks / SimClock.TICK_RATE, level, car.speed(), ", ".join(gaps), block]
		)
	)
