class_name DuelWorker3D
extends Node3D
## Two-link arms track the combat targets. All poses are local to the locked facing.
var coat: MeshInstance3D
var helmet: MeshInstance3D
var sleeve: Array[MeshInstance3D] = []
var glove: Array[MeshInstance3D] = []
var thigh: Array[MeshInstance3D] = []
var boot: Array[MeshInstance3D] = []
var gait: float = 0.0
var grip := ServoGrip3D.new()
var _pose: DuelPose3D = DuelPose3D.new()
var _tick: int = -1


func setup(kit: DuelKit3D, gear: ServoArm3D = null) -> void:
	if gear:
		grip.mount(self, kit, gear.id)
	coat = kit.part(self, &"Coat", 0)
	helmet = kit.part(self, &"Helmet", 0)
	for i: int in 2:
		sleeve.append(kit.part(self, &"Sleeve", 0))
		glove.append(kit.part(sleeve[i], &"Glove", 0, Vector3.DOWN * .32))
		thigh.append(kit.part(self, &"Thigh", 0))
		boot.append(kit.part(thigh[i], &"Boot", 0, Vector3.DOWN * .31))


func animate(d: DuelState3D) -> void:
	# Leave the pose locked through hit-stop. The result animation runs after the clock stops.
	if _tick == d.tick and d.tick > 0 and not d.ended():
		return
	_tick = d.tick
	var dir: Vector2 = d.player.direction_to(d.boss)
	rotation.y = atan2(dir.x, dir.y)
	position = DuelKit3D.at(d.player, d.height())
	_pose.update(d, rotation.y)
	grip.shape(d, _pose)
	gait = _pose.stride * TAU
	coat.position = _pose.chest() + grip.offset
	coat.position.y += .017 * sin(d.tick * .084)
	coat.rotation = _pose.twist() + grip.twist
	helmet.position = coat.transform * Vector3(0, .542, .031)
	var pitch: float = -.14 + coat.rotation.x * .33 - .31 * _pose.toss
	pitch += .43 * _pose.lost - .16 * _pose.won + .26 * _pose.land
	helmet.rotation = Vector3(pitch, .28 * coat.rotation.y, .37 * coat.rotation.z)
	for i: int in 2:
		var side: float = i * 2 - 1
		_arm(i, side)
		_leg(i, side, fposmod(_pose.stride + i * .5, 1.))
	grip.place(self)


func _arm(i: int, side: float) -> void:
	var shoulder: Vector3 = coat.transform * Vector3(side * .344, .105, 0)
	var goal: Vector3 = coat.position + grip.target(side, _pose.fist(side)) - shoulder
	_links(i, side, shoulder, goal, .49)


## When a close target crosses the bore, its final sight adjustment can carry
## the handle outside the glove. Re-seat the palm without stretching the links.
func support(socket: Vector3) -> void:
	var palm := glove[1].to_global(Vector3.DOWN * .421)
	if palm.distance_to(socket) <= .129:
		return
	var shoulder := coat.transform * Vector3(.344, .105, 0)
	var goal := to_local(socket) - shoulder
	shoulder += goal.normalized() * clampf(goal.length() - .82, 0., .078)
	_links(1, 1., shoulder, to_local(socket) - shoulder, .421)


func _links(i: int, side: float, shoulder: Vector3, goal: Vector3, length: float) -> void:
	# Elbows flare out on the draw, then the forearms straighten into contact.
	var pole := Vector3(side * (.63 + _pose.wind), -.89, -.54)
	var forward: Vector3 = goal.normalized()
	var dist: float = clampf(goal.length(), .28, .319 + length)
	var along: float = (.32 * .32 - length * length + dist * dist) / (2. * dist)
	var bend: float = sqrt(maxf(0, .32 * .32 - along * along))
	var upper: Vector3 = forward * along + pole.slide(forward).normalized() * bend
	var lower: Vector3 = forward * dist - upper
	sleeve[i].position = shoulder
	sleeve[i].basis = Basis(Quaternion(Vector3.DOWN, upper.normalized()))
	glove[i].global_basis = global_basis * Basis(Quaternion(Vector3.DOWN, lower.normalized()))


func _leg(i: int, side: float, phase: float) -> void:
	# The plant travels opposite the stick, then the heel lifts on the return.
	var speed: float = _pose.speed
	var plant: float = lerpf(.53, .3, smoothstep(.44, .96, speed))
	var swing: float = clampf((phase - plant) / (1. - plant), 0., 1.)
	var lift: float = sin(swing * PI) * speed
	var span: float = .306 + .41 * (1. - speed)
	var step: float = span * (1. - 2. * minf(1, phase / plant) + 2. * smoothstep(0, 1, swing))
	var hip := Vector3(side * .187, coat.position.y - .38, coat.position.z * .43)
	var lunge := maxf(0., grip.offset.z - .434)
	hip.z += .51 * lunge
	var crouch: float = 1. - smoothstep(.46, .69, hip.y)
	var x: float = side * (.286 + .088 * crouch) + _pose.walk.x * step * .49
	var z: float = -.128 * side * (1. - speed) + _pose.walk.y * step
	var drive: float = side * _pose.lead * _pose.step_in
	x += .095 * side * _pose.step_in + .056 * _pose.slide.x * _pose.dive
	z += drive * .193 + .041 * _pose.hook - .092 * _pose.wind
	var knee := Vector3(x, .444 + .172 * lift, z + .14 * lift + crouch * .21)
	knee.z += .116 * _pose.snap + .092 * _pose.dive * _pose.slide.y + .69 * lunge
	knee.x += .093 * _pose.dive * _pose.slide.x
	var pitch: float = .51 * lift + .137 * crouch
	knee.y += .27 * sin(.137 * crouch)
	knee.y += maxf(drive, 0.) * .043 + .117 * _pose.cast * maxf(0., -side)
	pitch += maxf(-drive, 0.) * .19
	var airborne := hip + Vector3(.139 * side, -.024 - .134 * side, .241)
	knee = knee.lerp(airborne, _pose.tuck)
	pitch = lerpf(pitch, .75 + .38 * side, _pose.tuck)
	var dir: Vector3 = knee - hip
	var len: float = clampf(dir.length(), .27, .366)
	var base: Vector3 = knee - dir.normalized() * len
	thigh[i].position = base
	thigh[i].basis = Basis(Quaternion(Vector3.DOWN, dir.normalized()))
	thigh[i].scale = Vector3(1., len / .31, 1.)
	boot[i].global_position = to_global(knee)
	var toe: float = .19 * side + .43 * _pose.walk.x
	boot[i].global_basis = global_basis * Basis.from_euler(Vector3(pitch, toe, 0))
