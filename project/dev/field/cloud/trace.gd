class_name CloudTrace03
extends Node3D
## A small pool of hot shells. Each casing leaves a moving port but follows
## its own path from that frame, independent of later recoil or camera motion.

var _gun: CloudRifle03
var _casings: Array[MeshInstance3D] = []
var _starts: Array[Vector3] = []
var _velocity: Array[Vector3] = []


func bind(rivet: CloudFighter03) -> void:
	_gun = rivet.rifle
	var m := CloudMetal03.new()
	m.drum(Vector3.ZERO, .033, .106, m.GOLD)
	m.drum(Vector3(0, -.056, 0), .04, .022, m.BRASS)
	m.drum(Vector3(0, .044, 0), .033, .036, m.SUN)
	m.drum(Vector3(0, .062, 0), .023, .008, m.TAR)
	var shell := m.finish()
	var paint := CloudMetal03.enamel(false)
	for i: int in CloudRifle03.ROUNDS.size():
		var p := CloudMetal03.attach(self, shell, paint)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.visible = false
		_casings.append(p)
		_starts.append(Vector3.ZERO)
		_velocity.append(Vector3.ZERO)


func update(d: CloudBattle03) -> void:
	visible = CloudRifle03.firing(d)
	if not visible:
		return
	for i: int in _casings.size():
		var t: int = d.age - d.contact - CloudRifle03.ROUNDS[i]
		var part: MeshInstance3D = _casings[i]
		part.visible = t >= 0 and t < 31
		if not part.visible:
			continue
		if t == 0:
			_starts[i] = _gun.to_global(CloudRifle03.PORT)
			var v := Vector3(-2.31 - .317 * i, 3.54 + .71 * cos(i * 2.7), -2.11 - .271 * i)
			_velocity[i] = _gun.global_basis * v
		var time: float = t * SimClock.TICK_DT
		var at: Vector3 = _starts[i] + _velocity[i] * time
		at.y -= 16.69 * time * time
		part.position = at
		part.rotation = Vector3(t * .227 + i, t * .24, t * .361)
		part.scale = Vector3.ONE * (1. - smoothstep(24, 31, t))
