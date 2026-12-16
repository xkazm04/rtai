extends Node3D
## A disposable manager. The union broadcast trips his corporate recall collar.
## One clock drives the recoil, launch, secondary bounce, oil and metal scatter.
const DEBRIS: int = 34
const ORIGIN := Vector3(-.216, 2.463, -1.195)
const LAND := Vector3(.029, 1.707, .03)
var _bits: Array[MeshInstance3D] = []
var _pool: MeshInstance3D
var _wire: MeshInstance3D
var _eye: MeshInstance3D


func build(material: Material) -> void:
	visible = false
	var kit := ShiftKit01.new()
	kit.drum(Vector3.ZERO, .45, .012, ShiftKit01.COAL)
	kit.drum(Vector3(-.37, 0, .04), .228, .013, ShiftKit01.NAVY)
	kit.drum(Vector3(-.75, -.003, .13), .096, .014, ShiftKit01.COAL)
	_pool = ShiftKit01.mount(self, kit.finish(), material, Vector3(.072, 1.199, .17))
	kit = ShiftKit01.new()
	kit.arc(Vector3.ZERO, Vector3(.37, .1, -.02), Vector3(.21, -.19, .13), .031, ShiftKit01.COAL)
	kit.bar(Vector3(.21, -.19, .13), Vector3(.19, -.3, .11), Vector2(.038, .034), ShiftKit01.CITRUS)
	_wire = ShiftKit01.mount(self, kit.finish(), material)
	kit = ShiftKit01.new()
	kit.box(Vector3(.0, .029, .564), Vector3(.53, .096, .039), ShiftKit01.COAL, .017)
	_eye = ShiftKit01.mount(self, kit.finish(), material)
	kit = ShiftKit01.new()
	var parts: Array[Mesh] = []
	kit.box(Vector3.ZERO, Vector3(.058, .354, .065), ShiftKit01.GLINT, .01)
	parts.append(kit.finish())
	kit = ShiftKit01.new()
	kit.drum(Vector3.ZERO, .084, .046, ShiftKit01.ASH)
	kit.drum(Vector3.ZERO, .04, .052, ShiftKit01.COAL)
	parts.append(kit.finish())
	kit = ShiftKit01.new()
	kit.box(Vector3.ZERO, Vector3(.103, .226, .099), ShiftKit01.COAL, .026)
	parts.append(kit.finish())
	for i: int in DEBRIS:
		_bits.append(ShiftKit01.mount(self, parts[i % 3], material))


func animate(tick: int, head: MeshInstance3D, chest: MeshInstance3D, arm: MeshInstance3D) -> void:
	if tick < 18:
		arm.rotation.x = lerpf(-.95, -2.46, smoothstep(0., 17., tick))
		head.rotation.z = sin(tick * 2.71) * tick * .011
		head.rotation.x = lerpf(.14, -.35, tick / 18.)
		return
	visible = true
	var age: int = tick - 18
	var settle: float = smoothstep(7., 43., age)
	chest.rotation.x = -.266 * sin(PI * smoothstep(0., 25., age)) + .194 * settle
	chest.rotation.z = .291 * settle
	chest.position.y = -.117 - settle * .353
	arm.rotation.x = lerpf(-2.46, -.774, smoothstep(0., 37., age))
	var t: float = minf(1., age / 42.)
	var bounce: float = clampf((age - 42.) / 14., 0., 1.)
	var lift: float = t * (1. - t) * 4.86 + .847 * bounce * (1. - bounce)
	var at: Vector3 = ORIGIN.lerp(LAND, t) + Vector3(-.184 * bounce, lift, .148 * bounce)
	head.position = chest.to_local(to_global(at))
	head.rotation = Vector3(t * 5.86 + .29 * bounce, -.157 + t * .779, t + .286 * bounce)
	_eye.global_transform = head.global_transform
	_eye.visible = age > 67 or (age > 47 and age % 8 < 5)
	_wire.position = at - head.basis.y * .426
	_wire.rotation = head.rotation + Vector3(0., 2.26 * (1. - bounce), 0.)
	_pool.visible = age > 42
	_pool.scale = Vector3.ONE * maxf(.01, smoothstep(42., 152., age))
	_scatter(age)


func _scatter(age: int) -> void:
	for i: int in DEBRIS:
		var obj: MeshInstance3D = _bits[i]
		var time: float = (age - i % 6) / 60.
		var spark: bool = i % 3 == 0
		var life: float = .345 if spark else .76
		obj.visible = time >= 0. and time < life
		if not obj.visible:
			continue
		var a: float = i * 2.4
		var speed: float = 6.9 if spark else 3.9
		var v := Vector3(sin(a), .35 + (i % 7) * .192, cos(a) + .36) * speed
		obj.position = ORIGIN + v * time + Vector3.DOWN * 11.6 * time * time
		obj.rotation = Vector3(i + time * 11., time * 7., time * 13. + a)
		obj.scale = Vector3.ONE * (1. - smoothstep(.71 * life, life, time))
