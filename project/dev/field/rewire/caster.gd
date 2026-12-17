extends Node3D
## Two brass rails and a sprung breech split the painted dice at release.
var _slide: MeshInstance3D
var _block: MeshInstance3D
var _glint: MeshInstance3D


func build(mat: Material) -> void:
	var t := RewireMetal09.new()
	t.box(Vector3(0, .15, .07), Vector3(.456, .409, .712), t.INK, .064)
	t.box(Vector3(0, .17, .06), Vector3(.487, .322, .633), t.GOLD, .038)
	t.box(Vector3(0, .34, -.03), Vector3(.223, .148, .421), t.DARK, .03)
	t.box(Vector3(0, .423, -.145), Vector3(.14, .059, .178), t.SPARK, .012)
	t.box(Vector3(0, .002, -.13), Vector3(.537, .085, .255), t.HEAT, .012)
	for side: int in [-1, 1]:
		var across: Vector3 = Vector3.RIGHT * side
		t.axle(Vector3(.245 * side, .167, -.121), across * .065, .139, t.INK, 8)
		t.axle(Vector3(.279 * side, .167, -.121), across * .05, .094, t.STEEL, 10)
		t.axle(Vector3(.307 * side, .167, -.121), across * .027, .049, t.SPARK, 8)
		for j: int in 3:
			var spot := Vector3(.245 * side, .196, j * .066 + .059)
			t.box(spot, Vector3(.038, .145, .044), t.INK, .006, Basis(Vector3.RIGHT, .32))
	_block = t.mount(self, mat)
	var rails := RewireMetal09.new()
	rails.box(Vector3(0, .145, .637), Vector3(.45, .117, .666), rails.STEEL, .021)
	for side: int in [-1, 1]:
		var p := Vector3(.169 * side, .174, .655)
		rails.axle(p, Vector3.BACK * .568, .137, rails.INK, 8)
		rails.axle(p + Vector3.BACK * .332, Vector3.BACK * .195, .169, rails.CREAM, 8)
		rails.axle(p + Vector3.BACK * .43, Vector3.BACK * .031, .129, rails.DARK, 8)
		rails.axle(p + Vector3.BACK * .462, Vector3.BACK * .016, .083, rails.SPARK, 8)
		rails.box(p + Vector3(.136 * side, 0, .052), Vector3(.043, .056, .445), rails.SPARK)
	_slide = rails.mount(self, mat)
	var spark := RewireMetal09.new()
	spark.axle(Vector3.ZERO, Vector3.BACK * .217, .288, spark.LAMP, 6)
	_glint = spark.mount(self, mat, Vector3(0, .17, 1.202))


func aim(point: Vector3, towards: Vector3, age: float) -> void:
	visible = age >= -45. and age < 27.
	if not visible:
		return
	var rise: float = smoothstep(-45., -30., age) * (1. - smoothstep(8., 27., age))
	var kick: float = smoothstep(-20., -16., age) * (1. - smoothstep(-16., -7., age))
	global_position = point
	look_at(towards, Vector3.UP, true)
	rotate_object_local(Vector3.RIGHT, -kick * .379 + 1.17 * (1. - rise))
	scale = Vector3.ONE * maxf(.022, rise)
	_slide.position.z = -.233 * kick
	_block.rotation.z = kick * .112
	_glint.visible = age >= -20. and age <= -16.
	_glint.scale = Vector3.ONE * maxf(.02, 1. - smoothstep(-19., -16., age))


func muzzle() -> Vector3:
	return _glint.global_position
