class_name DentBeat
extends RefCounted
## The Dent beat of GhostReel (`--bot=ghosts --ghost=dent`), lane ghost-powers: a police
## cruiser parked beside Rivet, a pair of cops ahead (A) and a riot cop with two cops farther on
## and to the right (B), in the open lane between the course's props and its south wall. He
## seizes the cruiser (G picks Dent, Q, fire), drives it through A, changes direction onto B
## (the owner's "change direction"), and the overloaded car blows up in B on impact.

const CAR: Vector2 = Vector2(3.0, -2.5)
const GROUP_A: Array[Vector2] = [Vector2(8.0, -0.6), Vector2(8.6, 0.8)]
const GROUP_B: Array[Vector2] = [Vector2(14.2, 3.4), Vector2(14.0, 2.3), Vector2(15.1, 3.0)]
const RIOT_B: int = 0
## ghost-forms (GhostPilot): G picks Dent (Tonnage is first in the order), Q transforms (Dent's
## enter_s 0.6 = 36 ticks), then the fire press seizes (ghost-powers REQUEST 2).
const SELECT_AT: int = 40
const ENTER_AT: int = 42
const SEIZE_AT: int = 80
## The overload on command fires when the seized car is this close to group B's centre (metres).
const B_BLOW_M: float = 1.6

## n39 (`--ghost=dent-early|dent-ride`, DentFuse): a wide knot W instead of group B. early =
## the command on the first armed tick beside a body of W (the small blast); ride = no command,
## the car ploughs on through W until the fuse is full (the big one) or a wall sets it off.
const WIDE: Vector2 = Vector2(13.0, 0.5)
const WIDE_RING: Array[float] = [1.2, 1.2, 1.2, 3.2, 3.2, 3.2, 3.2, 5.2, 5.2, 5.2]
const RIDE_BLOW_M: float = 2.2

## n39: "" = the old beat, "early" or "ride" (see WIDE).
var fuse: String = ""
var group_a: Array[Fighter] = []
var group_b: Array[Fighter] = []
var car: VehicleBody = null
var _logged: int = 0


func _init(p_fuse: String = "") -> void:
	fuse = p_fuse


func begin(reel: GhostReel, stage: ArenaStage, anchor: Vector2) -> void:
	for off: Vector2 in GROUP_A:
		group_a.append(reel.spawn(stage, anchor + off, false))
	for i: int in GROUP_B.size() if fuse == "" else 0:
		group_b.append(reel.spawn(stage, anchor + GROUP_B[i], i == RIOT_B))
	for i: int in WIDE_RING.size() if fuse != "" else 0:
		var off: Vector2 = Vector2.from_angle(TAU * i * 0.381966) * WIDE_RING[i]
		group_b.append(reel.spawn(stage, anchor + WIDE + off, i >= 7))
	reel.victims.append_array(group_a)
	reel.victims.append_array(group_b)
	if stage.vehicles != null:
		car = stage.vehicles.spawn_parked(&"police_cruiser", anchor + CAR, Vector2.RIGHT)
	reel.car = car


## (move, aim, buttons-wanted) for `local` ticks into the beat: G at SEIZE_AT, aim at A until the
## car has struck, then at B.
func want(stage: ArenaStage, local: int) -> Array:
	var rivet: Vector2 = stage.arena.rivet.pos
	var dent: DentStage = stage.pilot.dent if stage.pilot != null else null
	var target: Array[Fighter] = group_a if dent == null or dent.strikes == 0 else group_b
	var aim: Vector2 = (_centre(target, rivet) - rivet).normalized()
	if local <= SEIZE_AT and car != null:  # look at the cruiser to seize it
		aim = (car.pos - rivet).normalized()
	var act: StringName = &""
	if local == SELECT_AT:
		act = &"power_gearbox"
	elif local == ENTER_AT:
		act = &"power_hauler"
	elif local == SEIZE_AT:
		act = &"fire"
	elif _among_b(dent) and local % 2 == 0:
		act = &"melee"  # blow it up on command once it is in B (else the overload timer may blow it past)
	_log(stage, dent)
	return [Vector2.ZERO, aim, act]


## n39: one line per blast (its size, the fuse, the bodies down), for the fuse takes.
func _log(stage: ArenaStage, dent: DentStage) -> void:
	if dent == null or dent.blasts == _logged:
		return
	_logged = dent.blasts
	var down: int = 0
	for f: Fighter in group_a + group_b:
		down += int(not f.alive())
	var all: int = group_a.size() + group_b.size()
	var text: String = "dent fuse %s: tick=%d frame=%d blast r=%.2f m"
	text += " ploughed=%d strikes=%d down=%d of %d"
	var frame: int = Engine.get_frames_drawn()
	var row: Array = [fuse, stage.tick, frame, dent.fuse.blast_m, dent.fuse.ploughed, dent.strikes]
	Log.info("ghosts", text % (row + [down, all]))


## True while the seized car, past its strike on A, is inside group B.
func _among_b(dent: DentStage) -> bool:
	if dent == null or dent.car == null or dent.strikes == 0:
		return false
	if fuse == "ride":  # no command: it ploughs on until the fuse is full (or a wall)
		return false
	if fuse == "early":  # the command as soon as it is armed beside a body of W
		var foe: Fighter = GhostReel.nearest(group_b, dent.car.pos)
		return foe != null and foe.pos.distance_to(dent.car.pos) < RIDE_BLOW_M
	return dent.car.pos.distance_to(_centre(group_b, dent.car.pos)) < B_BLOW_M


static func _centre(group: Array[Fighter], fallback: Vector2) -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	var n: int = 0
	for f: Fighter in group:
		if f.alive():
			sum += f.pos
			n += 1
	return sum / n if n > 0 else fallback + Vector2.RIGHT
