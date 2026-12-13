class_name VehicleTrafficThin
extends RefCounted
## Night n39 round 4 (sim, under CarsN39.on(), free-roam city only): at wanted level FROM_LEVEL and
## up, while Rivet drives (the chase the cruisers hunt), the street's traffic thins to SHARE of the
## city's own number, so the police decide the chase more than the traffic does. The world keeps
## that share (VehicleWorld.thin_traffic: the city spawns no new cars over it and lifts the
## nearest surplus cars out of sight, never one on screen); once he is out of the car or the
## level drops, the city's number comes back and the street fills again from the bubble's edge.
## Deterministic: it reads only the level and the seat.

const FROM_LEVEL: int = VehiclePursuit.FROM_LEVEL
const SHARE: float = 0.4

## A dev probe's share instead of SHARE (chase_probe --chase-thin; 1.0 = the round-3 street);
## negative = SHARE.
static var override_share: float = -1.0

## The share in force (1.0 = the city's own traffic).
var share: float = 1.0


func settle(svc: VehicleService, level: int) -> void:
	var p: VehicleBody = svc.driving
	var thin: float = override_share if override_share >= 0.0 else SHARE
	var want: float = thin if level >= FROM_LEVEL and p != null else 1.0
	if want >= 1.0 and share >= 1.0:
		return
	share = want
	svc.world.thin_traffic(share, p.pos if p != null else svc.world.player_pos())


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(share)
