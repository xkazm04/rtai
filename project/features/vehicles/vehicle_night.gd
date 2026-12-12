class_name VehicleNight
extends RefCounted
## Night n39's sim additions to a VehicleService (only built under CarsN39.on(), so the before
## has none of it and hashes nothing more): the crash fuse (VehicleFuse) and the police cruisers
## that hunt the driven car (VehiclePursuit). The service calls begin() before its cars step,
## drive() per car after its controls are read, settle() after they collided.

var fuse: VehicleFuse = VehicleFuse.new()
var pursuit: VehiclePursuit = null


func _init(events: EventBus) -> void:
	pursuit = VehiclePursuit.new(events)


func begin(cars: Array[VehicleBody]) -> void:
	fuse.begin(cars)


## A cruiser's stick over the parked-car controls.
func drive(b: VehicleBody, svc: VehicleService) -> void:
	if pursuit.drive(b, svc):
		svc.controls.throttle = pursuit.throttle
		svc.controls.steer = pursuit.steer
		svc.controls.handbrake = pursuit.handbrake


func settle(svc: VehicleService, contacts: VehicleContacts) -> void:
	fuse.settle(svc, contacts)
	pursuit.track(svc)


func write_state(out: StreamPeerBuffer) -> void:
	fuse.write_state(out)
	pursuit.write_state(out)
