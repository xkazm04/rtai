class_name CloudEffects03
extends Node3D
## Every tell and impact follows a moving socket. The courier jets and beam
## sources are reprojected in the same camera pose that draws this tick.
const COLOR: Array[Color] = [Color("24dfff"), Color("35ffbf"), Color("ff8521")]
var fx := CloudStreak03.new()
var _eye: Vector3
var _contact: float
var _crew: Array[CloudFighter03]


func _ready() -> void:
	add_child(fx)


func update(
	d: CloudBattle03, lens: CloudLens03, party: Array[CloudFighter03], enemy: CloudManta03
) -> void:
	fx.begin(lens, d.tick)
	_crew = party
	_eye = enemy.prow.to_global(Vector3(0, 0, .53))
	_contact = CloudStunt03.beat(d)
	_sun(enemy)
	if d.stage == d.Stage.END:
		CloudFinale03.play(fx, d, party, enemy)
	elif d.stage == d.Stage.CAST:
		if d.actor == d.FOE:
			_manta(d, enemy)
		else:
			if CloudRifle03.firing(d):
				CloudSalvo03.draw(fx, d, _crew[0], _eye)
			elif d.kind == d.Action.SCRAP:
				CloudResonance03.cast(fx, d, _crew[d.actor], enemy)
			else:
				_ally(d)
			if d.kind == d.Action.LINK:
				CloudResonance03.relay(fx, d, _crew[d.actor], enemy)
		if d.perfect and _contact >= 0. and d.actor != 0:
			var p: Vector3 = _crew[d.victim].palm if d.actor == d.FOE else _crew[d.actor].palm
			fx.burst(p, _contact / 22., fx.SUN, .531 if d.actor == 1 else .831)
	_protect(d)
	fx.finish()


func _sun(enemy: CloudManta03) -> void:
	for i: int in enemy.wing.size():
		var u: float = sin(.741 * i + .58) * .5 + .5
		var cycle: float = fposmod(fx.clock * .27 - .39 * i, 1.)
		var bright: float = smoothstep(.813, .904, cycle) * (1. - smoothstep(.904, .991, cycle))
		if bright > 0.:
			var blade: MeshInstance3D = enemy.wing[i]
			var scale_z: float = blade.mesh.get_aabb().size.z
			var at: Vector3 = blade.to_global(Vector3(.261, .147, scale_z * (u - .5) * .81))
			fx.star(at, (.16 + .121 * u) * bright, fx.SUN)


func _protect(d: CloudBattle03) -> void:
	var u: float = 0.
	if d.stage == d.Stage.CAST:
		if d.kind == d.Action.COVER:
			u = smoothstep(-16, 1, _contact) * (1. - smoothstep(8, 27, _contact))
		elif d.actor == d.FOE and (d.blocked or d.perfect):
			u = smoothstep(-21, -9, _contact) * (1. - smoothstep(6, 24, _contact))
	if u <= 0.:
		return
	for i: int in 3:
		if d.kind == d.Action.COVER or i == d.victim or d.kind == d.Action.TIDE:
			fx.cover(_crew[i].chest.global_position, _eye, u)


func _manta(d: CloudBattle03, enemy: CloudManta03) -> void:
	var t: float = _contact
	var power: float = smoothstep(0, 28, d.age) * (1. - smoothstep(0, 13, t))
	var target: Vector3 = _impact(d, d.victim)
	var tint: Color = fx.RED if d.angry else fx.AMBER
	if power > 0.:
		fx.star(_eye, .33 * power, tint)
		var pulse: float = fposmod(d.age * .034, 1.)
		fx.ring(_eye, _eye.direction_to(target), .86 * (1. - .91 * pulse), .041 * power, fx.SUN)
		for j: int in 13:
			var ray := Vector3(sin(j * 2.39), cos(j * 2.39), .311 * cos(j * 3.1))
			var r: float = fposmod(j * .47 + d.age * .021, 1.)
			fx.stroke(_eye + ray * r * 1.34, _eye + ray * r * 1.66, .023 * power, tint, .0)
	var intensity: float = smoothstep(-12, -1, t) * (1. - smoothstep(9, 24, t))
	if d.kind == d.Action.TIDE:
		_wave(d, enemy, tint, intensity)
	elif d.kind == d.Action.LANCE and d.flight.active:
		fx.siphon(_eye, target, d)
	elif d.kind == d.Action.LANCE:
		fx.beam(_eye, _eye.lerp(target, smoothstep(-11, 0, t)), .34 * intensity, tint)
		fx.burst(target, t / 33., tint, 1.97)
	else:
		_dive(enemy, target, tint)


func _impact(d: CloudBattle03, i: int) -> Vector3:
	var p: Vector3 = _crew[i].chest.global_position
	if d.blocked or d.perfect:
		p += p.direction_to(_eye) * .807
	return p


func _wave(d: CloudBattle03, enemy: CloudManta03, color: Color, intensity: float) -> void:
	for i: int in 3:
		var id: int = d.salvage.VANES[i]
		if d.salvage.taken[i] >= 0:
			id = enemy.collectors.SPARE[i]
		var at: Vector3 = _impact(d, i)
		var blade: MeshInstance3D = enemy.wing[id]
		var tip: float = blade.mesh.get_aabb().end.z
		var source: Vector3 = blade.to_global(Vector3(0, -.116, tip + .078))
		var ignite: float = smoothstep(-64, -14, _contact) * (1. - smoothstep(0, 12, _contact))
		if ignite > 0.:
			fx.star(source, .437 * ignite, color)
			fx.ring(source, source.direction_to(at), 1. - .56 * ignite, .056 * ignite, color)
		fx.beam(source, source.lerp(at, smoothstep(-11, 0, _contact)), .184 * intensity, color)
		fx.burst(at, _contact / 27., color, 1.31)
		if intensity > 0.:
			fx.ring(_crew[i].position + Vector3.UP * .13, Vector3.UP, 1., .049 * intensity, color)


func _dive(enemy: CloudManta03, target: Vector3, color: Color) -> void:
	if enemy.thrust > 0.:
		var span: float = enemy.thrust
		for i: int in 2:
			for j: int in 4:
				var p: Vector3 = enemy.wing[2 * j + 10 + i].global_position
				var q: Vector3 = p + Vector3(.28, .92, -5.7) * span
				fx.stroke(p, q, .076 * span, fx.SUN, 0.)
		fx.stroke(_eye, _eye.lerp(target, smoothstep(-5, 0, _contact)), .297 * span, color, .49)
	fx.burst(target, _contact / 30., color, 1.66)


func _ally(d: CloudBattle03) -> void:
	if d.kind == d.Action.COVER:
		return
	var hero: CloudFighter03 = _crew[d.actor]
	var from: Vector3 = hero.palm
	var hue: Color = COLOR[d.actor]
	var power: float = smoothstep(0, 27, d.age) * (1. - smoothstep(2, 18, _contact))
	if d.actor == 1:
		from = hero.umbrella.to_global(Vector3.DOWN * 1.29)
	elif d.actor == 2 and d.kind == d.Action.LINK:
		from = _wheel(hero)
	if d.actor == 1 and d.kind == d.Action.LINK:
		_heal(from)
		CloudResonance03.triage(fx, d, _crew, _contact)
		return
	if power > 0.:
		fx.star(from, power * .372, hue)
		fx.ring(from, fx.basis_view.z, .217 + .066 * sin(d.tick * .33), .031 * power, hue)
	if d.actor == 2 and _contact > -28 and _contact <= 12:
		var back: Vector3 = hero.global_basis.z
		for j: int in 2:
			var a: Vector3 = hero.wheel.global_position
			a += hero.global_basis.x * (j - .5) * .394
			fx.stroke(a, a - back * power * 1.811 - Vector3.UP * .42, .116 * power, hue, 0.)
	var w: float = smoothstep(-14, -1, _contact) * (1. - smoothstep(4, 17, _contact))
	var tip: Vector3 = from.lerp(_eye, smoothstep(-14, 0, _contact))
	var big: bool = d.kind == d.Action.LINK
	if big:
		fx.beam(from, tip, .216 * w, hue)
	elif w > 0.:
		fx.stroke(from, tip, .163 * w, hue, .294)
	fx.burst(_eye, _contact / 34., hue, 1.54 if big else 1.26)


func _wheel(hero: CloudFighter03) -> Vector3:
	var t: float = _contact
	var at: Vector3 = hero.wheel.global_position
	var spin: float = smoothstep(-34, -13, t) * (1. - smoothstep(4, 27, t))
	if spin > 0.:
		var axis: Vector3 = hero.wheel.global_basis.x
		for s: float in [-1., 1.]:
			var center: Vector3 = at + axis * s * .189
			fx.ring(center, axis, .589 + .049 * sin(t * .614), .082 * spin, fx.AMBER)
			fx.ring(center, axis, .642, .026 * spin, fx.SUN)
	return at + at.direction_to(_eye) * .533


func _heal(from: Vector3) -> void:
	var u: float = smoothstep(-23, -4, _contact) * (1. - smoothstep(6, 44, _contact))
	if u <= 0.:
		return
	fx.star(from, .592 * u, fx.MINT)
	for bot: CloudFighter03 in _crew:
		for j: int in 2:
			var v: float = fposmod(_contact * .019 + j * .5, 1.)
			var p: Vector3 = bot.position + Vector3.UP * (.139 + 1.79 * v)
			fx.ring(p, Vector3.UP, .699, .038 * u, Color(fx.MINT, .78 * u))
		for k: int in 9:
			var h: float = fposmod(_contact * .013 + k * .121, 1.)
			var q: Vector3 = (
				bot.position + Vector3(.73 * sin(k * 2.67), h * 2.699, .651 * cos(k * 2.67))
			)
			fx.star(q, .214 * u, fx.MINT)
