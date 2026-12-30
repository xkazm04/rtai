class_name DoctorCrowd
extends RefCounted
## The city sim's cars and people as they are drawn: the near ones on rigs, the rest from the
## crowd's atlas, whose cell follows from the sim's own clip rule.

const NEAR_M: float = 60.0
const WALK_CELLS: float = 4.0
const RUN_STRIDE: float = 2.585
const WALK_STRIDE: float = 1.869


func read(s: DoctorSample, city: CitySystem, view: CityView, world: World, middle: Vector2) -> void:
	var snap: PackedFloat64Array = city.sim.snapshot()
	var looks: PackedByteArray = city.sim.get_variants()
	var rigs: CharacterRigs = _rigs_of(world)
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var at: Vector2 = Vector2(snap[r + 4], snap[r + 5])
		if at.distance_to(middle) > NEAR_M:
			continue
		var slot: int = int(snap[r])
		var kind: int = int(snap[r + 1])
		if kind == SimConst.K_CAR or kind == SimConst.K_PCAR:
			var head: Vector2 = Vector2(snap[r + 6], snap[r + 7])
			var t: DoctorThing = DoctorThing.car("traffic %d" % slot, looks[slot], at, head)
			t.over_people = _over(view, at)
			s.cars.append(t)
		else:
			s.people.append(_person(snap, r, rigs))
	_remains(s, rigs, middle)


## n45: the dead the view keeps after the sim has dropped them: still in the picture.
static func _remains(s: DoctorSample, rigs: CharacterRigs, middle: Vector2) -> void:
	if rigs == null:
		return
	for child: Node in rigs.get_children():
		var kept: CrowdRemains = child as CrowdRemains
		if kept == null:
			continue
		for b: CrowdRemains.Body in kept.left:
			if b.at.distance_to(middle) <= NEAR_M:
				var id: String = "remains %d" % b.get_instance_id()
				var t: DoctorThing = DoctorThing.person(id, "passer-by", b.at)
				t.alive = false
				t.busy = true
				t.pose = maxi(1, b.cell)
				s.people.append(t)


static func _person(snap: PackedFloat64Array, r: int, rigs: CharacterRigs) -> DoctorThing:
	var slot: int = int(snap[r])
	var mode: int = int(snap[r + 2])
	var who: String = "officer" if int(snap[r + 1]) == SimConst.K_COP else "passer-by"
	var at: Vector2 = Vector2(snap[r + 4], snap[r + 5])
	var t: DoctorThing = DoctorThing.person("crowd %d" % slot, who, at)
	t.alive = mode != SimConst.M_DEAD
	t.busy = mode == SimConst.M_DOWN or not t.alive
	t.fades = mode == SimConst.M_OUT  # n45: through a car's door, as a bystander through a house's
	var rig: CutRig = rigs.rig_for(slot) if rigs != null else null
	t.pose = DoctorPose.of_rig(rig) if rig != null else _cell(snap, r, mode)
	return t


## The atlas cell of a far person: standing under 0.2 m/s, else a step of the walk or the run.
static func _cell(snap: PackedFloat64Array, r: int, mode: int) -> int:
	if snap[r + 8] < 0.2:
		return 1
	var runs: bool = mode == SimConst.M_FLEE or mode == SimConst.M_RIOT or snap[r + 8] > 3.0
	var stride: float = RUN_STRIDE if runs else WALK_STRIDE
	return 2 + int(snap[r + 9] / stride * WALK_CELLS) % int(WALK_CELLS)


static func _rigs_of(world: World) -> CharacterRigs:
	var cars: CityVehicleWorld = null
	if world.vehicles != null:
		cars = world.vehicles.world as CityVehicleWorld
	return cars.characters.rigs if cars != null and cars.characters != null else null


static func _over(view: CityView, at: Vector2) -> bool:
	if view == null:
		return false
	for child: Node in view.actor_layer().get_children():
		var v: VehicleView = child as VehicleView
		if v != null and v.cards != null:
			return not v.cards.front.blocks(at)
	return false
