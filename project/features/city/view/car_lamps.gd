class_name CarLamps
extends Node
## n39 gfx round 2 (--look-n39 under a dusk or rain sky): the car Rivet drives carries its
## headlight cones. CityHeadlights lights the sim's traffic and police cars from the snapshot;
## a car the player took is a VehicleBody outside that snapshot, so at dusk the one car on screen
## the player cares about drove dark while the cruisers behind it lit the road. Same `headlight`
## kind and lamp offsets (lights.json car_lights), held while he sits in it, released when he
## gets out or it wrecks. By day, or with the look off, nothing is made. Render only: it reads
## the service's driven body and writes two held lights.

const KIND: StringName = &"headlight"

var service: VehicleService = null
var lights: LightLayer = null
var lamps: PackedVector2Array = PackedVector2Array()
var grades: PackedStringArray = PackedStringArray()
var held: PackedInt32Array = PackedInt32Array()


## Made under `parent` for `svc`, lighting into `layer`; null when the look is off.
static func attach(parent: Node, svc: VehicleService, layer: LightLayer) -> CarLamps:
	if not LookN39.on() or svc == null or layer == null:
		return null
	var c: CarLamps = CarLamps.new()
	c.service = svc
	c.lights = layer
	var table: CityHeadlights = CityHeadlights.new(layer)
	c.lamps = table.lamps
	c.grades = table.grades
	parent.add_child(c)
	return c


func _process(_delta: float) -> void:
	follow(service.driving)


## Holds the lamps on `car` (null, a wreck or a day grade: releases them).
func follow(car: VehicleBody) -> void:
	var on: bool = wanted(car, lights.grade, grades)
	if not on:
		for h: int in held:
			lights.remove(h)
		held.clear()
		return
	var xf: Transform2D = Transform2D(car.head.angle(), car.pos)
	for j: int in lamps.size():
		var at: Vector2 = (xf * lamps[j]) * SimConst.PX_PER_M
		if j < held.size():
			lights.move(held[j], at, xf.get_rotation())
			continue
		var h: int = lights.add(KIND, at, xf.get_rotation(), 0)
		if h < 0:
			return  # the light budget is full: try again next frame
		@warning_ignore("return_value_discarded")
		held.append(h)


## True when `car` should carry lit lamps on `grade`.
static func wanted(car: VehicleBody, grade: StringName, lit: PackedStringArray) -> bool:
	return car != null and car.state != VehicleBody.State.WRECK and lit.has(String(grade))
