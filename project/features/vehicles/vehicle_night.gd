class_name VehicleNight
extends RefCounted
## Night n39's sim additions to a VehicleService (only built under CarsN39.on(), so the before
## has none of it and hashes nothing more): the crash fuse (VehicleFuse) and the police cruisers
## that hunt the driven car (VehiclePursuit) and the police rounds that hit it while it sits still
## (VehicleRoundHits), and the traffic that thins at wanted level 2 (VehicleTrafficThin), all only
## in the free-roam city
## (VehicleWorld.open_city()): a quest stage or an arena keeps its own wrecks and police. The
## service calls begin() before its cars step, drive() per car after its controls are read,
## settle() after they collided.

var fuse: VehicleFuse = VehicleFuse.new()
var pursuit: VehiclePursuit = null
var rounds: VehicleRoundHits = VehicleRoundHits.new()
var traffic: VehicleTrafficThin = VehicleTrafficThin.new()


func _init(events: EventBus) -> void:
	pursuit = VehiclePursuit.new(events)


func begin(svc: VehicleService) -> void:
	if svc.world.open_city():
		fuse.begin(svc.cars)
		if fuse.one_more != null:
			fuse.one_more.begin(svc.driving)


## A cruiser's stick over the parked-car controls.
func drive(b: VehicleBody, svc: VehicleService) -> void:
	if pursuit.drive(b, svc):  # no cruiser outside the city: nothing to drive
		svc.controls.throttle = pursuit.drive_by.throttle
		svc.controls.steer = pursuit.drive_by.steer
		svc.controls.handbrake = pursuit.drive_by.handbrake


func settle(svc: VehicleService, contacts: VehicleContacts) -> void:
	if not svc.world.open_city():
		return
	rounds.settle(svc)  # round 4: before the fuse, so a round that wrecks the car lights it
	fuse.settle(svc, contacts)
	pursuit.track(svc)
	traffic.settle(svc, pursuit.level)


func write_state(out: StreamPeerBuffer) -> void:
	fuse.write_state(out)
	pursuit.write_state(out)
	rounds.write_state(out)
	traffic.write_state(out)
