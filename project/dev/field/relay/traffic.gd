class_name RelayTraffic02
extends Node3D
## Only the units within view articulate. The finite manifest stays indexed by flight ID.

var wreckage := RelayScrap02.new()
var _slat := RelayBlock02.new().slat()
var _prev: float
var _mail: Array[RelayCarrier02] = []
var _gates: Array[MeshInstance3D] = []


func setup(route: RelayRoute02) -> void:
	var parts := RelayStock02.new()
	add_child(wreckage)
	wreckage.setup(parts)
	for unit: RelayRoute02.Flight in route.flights:
		var obj := RelayCarrier02.new()
		add_child(obj)
		obj.build(unit, parts)
		_mail.append(obj)
	var low := RelayBlock02.new().timing_bar()
	var left := RelayBlock02.new().stacked(-1.)
	var right := RelayBlock02.new().stacked(1.)
	var surface := RelayPaint02.enamel(true)
	for gate: RelayRoute02.Gate in route.gates:
		var model := low if gate.side == 0. else (left if gate.side < 0. else right)
		var obj := RelayPaint02.mount(self, model, surface)
		obj.visible = false
		_gates.append(obj)


func arrange(d: RelayRun02, calm: bool) -> void:
	var route := d.course
	wreckage.step(route.distance - _prev, calm)
	_prev = route.distance
	for obj: RelayCarrier02 in _mail:
		obj.animate(d, wreckage, calm)
	for i: int in route.gates.size():
		var gate := route.gates[i]
		var obj := _gates[i]
		var z := route.distance - gate.marker
		if (
			d.hurt == 36
			and z >= 0.
			and z < .12
			and not calm
			and PlayerSettings.shared().hit_reaction
		):
			_break_bar(d.eye, gate.side, d.direction.x)
		obj.visible = z > -33. and z < .04 and (not gate.passed or gate.retract > 0)
		if obj.visible:
			var lift := smoothstep(-33., -24., z)
			if gate.retract > 0:
				lift = smoothstep(0., 20., gate.retract)
			obj.scale.y = maxf(.001, lift)
			obj.position = Vector3(gate.side * .93, 0, z - (.64 if gate.side else .43))


func _break_bar(eye: Vector3, side: float, yaw: float) -> void:
	var lift := .92 if side == 0. else .52
	for i: int in 8:
		var s := -1. if i % 2 == 0 else 1.
		var part := _slat if i < 4 else wreckage.stock.gear
		var t := 7.79 * i
		var point := eye + Vector3(s * (.686 + sin(t) * .147) + yaw * .38, -lift, -1.4)
		var rot := Basis.from_euler(Vector3(t, t * .6, t * .72))
		var kick := Vector3(s * (3.17 + sin(t) * 1.54) + yaw * 2.41, 5.86 + cos(t) * 3.08, -8.16)
		var spin := Vector3(.7, sin(t), cos(t)) * 14.
		wreckage.toss(part, Transform3D(rot, point), kick, spin, .123)
