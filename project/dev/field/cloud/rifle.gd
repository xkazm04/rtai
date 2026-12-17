class_name CloudRifle03
extends Node3D
## Shoulder-fired automatic. The stock and both grips are in receiver space,
## +Z along the bore. The arms solve to the weapon, never the reverse.

const TRIGGER := Vector3(-.028, -.231, .304)
const FORE_END := Vector3(.052, -.161, .872)
const MUZZLE := Vector3(0, 0, 1.916)
const PORT := Vector3(-.158, .063, .439)
const ROUNDS: Array[int] = [0, 7, 14, 21]

var kick: float
var aim_weight: float
var _slide: MeshInstance3D


static func firing(d: CloudBattle03) -> bool:
	return d.stage == d.Stage.CAST and d.actor == 0 and d.kind <= d.Action.LINK


static func report(d: CloudBattle03) -> bool:
	return firing(d) and d.age - d.contact in ROUNDS


func build(paint: Material) -> void:
	var m := CloudMetal03.new()
	m.box(Vector3(0, -.034, .057), Vector3(.218, .354, .116), m.TAR)
	m.box(Vector3(0, .019, .168), Vector3(.189, .197, .26), m.IRON)
	m.box(Vector3(0, 0, .519), Vector3(.277, .317, .617), m.TAR)
	m.box(Vector3(0, .049, .468), Vector3(.302, .217, .473), m.CREAM)
	m.box(Vector3(0, -.017, .239), Vector3(.315, .294, .081), m.ORANGE)
	m.box(Vector3(0, .17, .706), Vector3(.184, .067, .943), m.NIGHT)
	m.bar(Vector3(0, -.094, .39), Vector3(0, -.388, .248), Vector2(.146, .159), m.NIGHT)
	m.box(Vector3(0, -.169, .478), Vector3(.121, .13, .048), m.IRON)
	m.box(Vector3(0, -.25, .398), Vector3(.101, .038, .187), m.IRON)
	_magazine(m)
	_sight(m)
	_barrel(m)
	for s: float in [-1., 1.]:
		m.box(Vector3(s * .157, .043, .463), Vector3(.024, .135, .291), m.TAR)
		m.bolt(Vector3(s * .146, .083, .654), .027, m.AXLE)
		m.box(Vector3(s * .148, -.09, .567), Vector3(.017, .041, .271), m.CYAN)
	var casing := m.bake(self, paint)
	casing.name = "Receiver"
	var bolt := CloudMetal03.new()
	bolt.box(Vector3.ZERO, Vector3(.35, .076, .253), m.IRON, .018)
	bolt.box(Vector3(-.174, 0, -.071), Vector3(.089, .089, .059), m.LEMON, .011)
	_slide = bolt.bake(self, paint, Vector3(0, .041, .466))


func _sight(m: CloudMetal03) -> void:
	m.box(Vector3(0, .243, .546), Vector3(.127, .187, .216), m.IRON)
	m.drum(Vector3(0, .32, .546), .098, .389, m.NIGHT, m.FACE)
	m.drum(Vector3(0, .32, .418), .114, .088, m.ORANGE, m.FACE)
	m.drum(Vector3(0, .32, .702), .122, .145, m.TAR, m.FACE)
	m.drum(Vector3(0, .32, .779), .093, .025, m.CYAN, m.FACE)
	m.drum(Vector3(0, .32, .348), .074, .023, m.CYAN, m.FACE)
	for i: int in 6:
		m.box(Vector3(0, .211, .788 + .061 * i), Vector3(.155, .034, .033), m.IRON)
	m.box(Vector3(0, .17, 1.278), Vector3(.078, .181, .074), m.TAR)
	m.box(Vector3(0, .271, 1.278), Vector3(.061, .053, .063), m.LEMON)


func _barrel(m: CloudMetal03) -> void:
	m.drum(Vector3(0, 0, 1.279), .082, .989, m.IRON, m.FACE)
	m.drum(Vector3(0, .071, 1.36), .033, .471, m.TAR, m.FACE)
	m.box(Vector3(0, 0, .98), Vector3(.237, .261, .64), m.NIGHT)
	m.box(Vector3(0, .036, 1.015), Vector3(.266, .244, .504), m.ORANGE)
	m.box(Vector3(0, 0, 1.276), Vector3(.275, .311, .077), m.CREAM)
	for s: float in [-1., 1.]:
		for i: int in 5:
			var q := Vector3(.134 * s, .059, .831 + i * .083)
			m.box(q, Vector3(.021, .116, .048), m.TAR, .009, Basis(Vector3.RIGHT, .32))
		m.bolt(Vector3(.135 * s, 0, 1.276), .028, m.AXLE)
	m.drum(Vector3(0, 0, 1.448), .105, .073, m.SLATE, m.FACE)
	m.drum(Vector3(0, 0, 1.66), .116, .153, m.NIGHT, m.FACE)
	m.drum(Vector3(0, 0, 1.637), .12, .043, m.CYAN, m.FACE)
	m.drum(Vector3(0, 0, 1.79), .142, .232, m.TAR, m.FACE)
	for i: int in 2:
		m.drum(Vector3(0, 0, 1.741 + i * .078), .145, .041, m.IRON, m.FACE)
	m.drum(Vector3(0, 0, 1.911), .087, .013, m.GOLD, m.FACE)


func _magazine(m: CloudMetal03) -> void:
	var axis := Basis(Vector3.RIGHT, -.23)
	m.box(Vector3(0, -.287, .647), Vector3(.183, .422, .243), m.IRON, .024, axis)
	m.box(Vector3(0, -.42, .679), Vector3(.19, .084, .257), m.GOLD, .018, axis)
	m.box(Vector3(0, -.511, .703), Vector3(.21, .098, .274), m.TAR, .017, axis)
	for s: float in [-1., 1.]:
		for i: int in 3:
			var p := Vector3(.091 * s, -.279, .571 + i * .069)
			m.box(p, Vector3(.017, .192, .036), m.INK, .006, axis)


func seat(d: CloudBattle03, bot: CloudFighter03, target: Vector3) -> void:
	var active: bool = (
		firing(d) or (d.actor == 0 and d.stage == d.Stage.CAST and d.kind == d.Action.SCRAP)
	)
	var t: int = d.age - d.contact
	aim_weight = 0.
	kick = 0.
	if active:
		aim_weight = smoothstep(0, 31, d.age) * (1. - smoothstep(27, d.duration - d.contact, t))
		if firing(d) and t >= 0 and t <= ROUNDS[-1] + 6:
			kick = 1. - smoothstep(0, 6, t % 7)
	var up: float = sin(.045 * d.tick)
	position = Vector3(-.439, .083 + .161 * aim_weight, .234)
	var line: Vector3 = global_position.direction_to(target)
	var goal := Basis.looking_at(line, Vector3.UP, true)
	var ready := Basis.from_euler(Vector3(.303 + .037 * up, .671, -.148))
	var aim: Basis = bot.chest.global_basis.orthonormalized().inverse() * goal
	basis = ready.slerp(aim, aim_weight) * Basis(Vector3.RIGHT, -kick * .052)
	position -= basis.z * .118 * kick
	_rest()
	_slide.position.z = .466 - .136 * kick
	bot.paint.set_shader_parameter(&"discharge", kick)
	_reach(bot, 0, transform * TRIGGER)
	_reach(bot, 1, transform * FORE_END)
	bot.palm = to_global(MUZZLE)


## When the chassis collapses, let the rifle settle on the deck. Solve the
## muzzle and magazine before the arm links so both grips stay attached.
func _rest() -> void:
	if to_global(MUZZLE).y < .192:
		var low: float = clampf(
			(.192 - global_position.y) / (MUZZLE.z * global_basis.z.length()), -1., 1.
		)
		var frame: Basis = global_basis.orthonormalized()
		var level: Vector3 = frame.z.slide(Vector3.UP).normalized()
		var target: Vector3 = level * sqrt(maxf(0., 1. - low * low)) + Vector3.UP * low
		basis = basis * Basis(Quaternion(Vector3.BACK, frame.inverse() * target))
	var bottom: float = to_global(Vector3(0, -.57, .815)).y
	if bottom < .066:
		global_position.y += .066 - bottom


func _reach(bot: CloudFighter03, id: int, grip: Vector3) -> void:
	var arm: MeshInstance3D = bot.arms[id]
	var hand: MeshInstance3D = bot.hands[id]
	var a: Vector3 = arm.position
	var upper: float = CloudLimbs03.LENGTH[0]
	var lower: float = CloudLimbs03.REACH[0]
	var hint := Vector3(-1. if id == 0 else .7, -1., -.51)
	var elbow := RivetArmIK3D.elbow(a, grip, hint, Vector2(upper, lower), Vector2(.01, upper))
	arm.basis = Basis(Quaternion(Vector3.DOWN, a.direction_to(elbow)))
	var axis := Basis(Quaternion(Vector3.DOWN, elbow.direction_to(grip)))
	axis.y *= elbow.distance_to(grip) / lower
	hand.basis = arm.basis.inverse() * axis
