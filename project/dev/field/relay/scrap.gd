class_name RelayScrap02
extends Node3D
## A bounded pool. Detached castings inherit the carrier's transform on
## separation. Their subsequent flight no longer depends on the target.

const LIMIT := 72

var pool: Array[Shard] = []
var emitted: int
var advance: float
var stock: RelayStock02
var _material := RelayPaint02.enamel(true)
var _calm: bool


class Shard:
	extends MeshInstance3D
	var arc := RelayFall02.new()


func setup(parts: RelayStock02) -> void:
	stock = parts
	for i: int in LIMIT:
		var obj := Shard.new()
		obj.visible = false
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		obj.material_override = _material
		add_child(obj)
		pool.append(obj)


func step(distance: float, calm: bool) -> void:
	advance = distance
	_calm = calm
	for shard: Shard in pool:
		var arc := shard.arc
		if not arc.alive:
			continue
		arc.step(advance)
		shard.visible = arc.alive
		if shard.visible:
			shard.transform = arc.pose.scaled_local(Vector3.ONE * arc.scale)


func toss(model: Mesh, at: Transform3D, velocity: Vector3, spin: Vector3, radius: float) -> void:
	var shard := pool[emitted % LIMIT]
	emitted += 1
	var power := .62 if _calm else 1.
	shard.arc.toss(at, velocity * power, spin * power, radius)
	shard.mesh = model
	shard.transform = at
	shard.visible = true


func scatter(unit: RelayRoute02.Flight, at: Transform3D) -> void:
	var f := unit.impact
	var strength := 1.46 if f.amplified else 1.
	var items: Array[Mesh] = [stock.gear, stock.panel, stock.battery, stock.mail]
	var count := 4 if _calm else 11
	for i: int in count:
		var t := i * 2.4 + unit.serial * 1.78
		var axis := Vector3(cos(t), sin(t), sin(t * .72)).normalized()
		var fragment := at.translated_local(axis * .31)
		var drift := Vector3(f.side * .91, 1.42, -.62) + axis * (4.6 + .708 * (i % 3))
		var turn := Vector3(cos(t * .55), sin(t * .41), cos(t * 3.)) * 12.
		toss(items[i % items.size()], fragment, drift * strength, turn, .103)


func shear(unit: RelayRoute02.Flight, at: Transform3D) -> void:
	var side := unit.impact.side
	var spin := Vector3(.4, side, .37) * 12.
	toss(stock.gear, at, Vector3(-side * 4., 1.4, -1.7), spin, .09)
	toss(stock.mail, at, Vector3(side * 3., 3.2, 1.4), -spin, .14)


func tear(unit: RelayRoute02.Flight, head: Transform3D, yoke: Transform3D) -> void:
	var side := unit.impact.side
	var turn := Vector3(1., -.6, side * 1.47)
	var pop := Vector3(side * 2.7, 2.21, .67)
	toss(stock.broken, head, pop, turn, .327)
	toss(stock.yoke, yoke, -pop * .97, -turn * 4.77, .27)
	# The damaged unit spits out its last invoice.
	toss(stock.mail, head.translated_local(Vector3.BACK * .49), -pop * .81, -turn * 3., .12)
