class_name VehiclePursuitPlan
extends RefCounted
## n45 (sim, --chase-bites-n45, free roam only): the hunting cruisers work to a plan he can read
## and answer. One that lost him takes the parallel street (VehiclePursuitCut), one ahead of him
## stays ahead and slows him down while the other closes up (VehiclePursuitLead); once he is slow
## they stop round him (VehiclePursuitRing), the crews get out and hold their fire for a moment,
## and then they have him (VehiclePursuitHalt). Top speed, grip, mass, damage and the number of
## cars are as before.

const FLAG: String = "--chase-bites-n45"

var ring: VehiclePursuitRing = VehiclePursuitRing.new()
var lead: VehiclePursuitLead = VehiclePursuitLead.new()
var cut: VehiclePursuitCut = VehiclePursuitCut.new()
var halt: VehiclePursuitHalt = VehiclePursuitHalt.new()


static func on() -> bool:
	return LaunchArgs.on(FLAG)


static func fitted() -> VehiclePursuitPlan:
	return VehiclePursuitPlan.new() if on() else null


## Once a tick, after the crews.
func step(pu: VehiclePursuit, svc: VehicleService) -> void:
	ring.step(svc.driving)
	if svc.driving != null and pu.level >= VehiclePursuit.FROM_LEVEL:
		cut.step(pu, svc.driving, svc)
	halt.step(pu, svc)


## The stick in `d` for cruiser `b`, hunting `p`; false: the hunt drives as it did.
func steer(
	d: VehiclePursuitDrive, pu: VehiclePursuit, b: VehicleBody, p: VehicleBody, svc: VehicleService
) -> bool:
	if pu.head_in.entering.has(b.id):
		return false
	var rings: bool = ring.steer(d, b, p, svc)
	if rings or lead.steer(d, b, p, svc):
		pu.cursor[b.id] = pu.trail_end()
		if rings or pu.way_back == null:  # without --cruiser-loose-n45 nobody else asks
			var there: bool = rings and b.pos.distance_to(p.pos) < VehiclePursuitRing.THERE_FROM_M
			VehiclePursuitRoom.ease(d, b, svc, there)
		return true
	return false


func forget(id: int) -> void:
	ring.forget(id)
	lead.forget(id)
	cut.forget(id)


func write_state(out: StreamPeerBuffer) -> void:
	ring.write_state(out)
	lead.write_state(out)
	cut.write_state(out)
	halt.write_state(out)
