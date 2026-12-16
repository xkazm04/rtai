class_name RelayStock02
extends RefCounted
## One mesh per moving part. The loose pieces use the same castings.

var loads: Dictionary[StringName,ArrayMesh] = {}
var heads: Dictionary[StringName,ArrayMesh] = {}
var hull := RelayFleet02.new().hull()
var yoke := RelayFleet02.new().yoke()
var fan := RelayFleet02.new().fan()
var broken := RelayFleet02.new().head(&"post", true)
var blink := RelayFleet02.new().head(&"blink")
var shield := RelayFleet02.new().shield()
var clamp_arm := RelayFleet02.new().crank()
var mail := RelayFleet02.new().paper()
var gear := RelayFleet02.new().rotor_nut()
var panel := RelayFleet02.new().panel_half()
var battery := RelayFleet02.new().battery()
var rotor := PlaneMesh.new()
var prop := ShaderMaterial.new()


func _init() -> void:
	var colors: Dictionary[StringName,Color] = {
		&"post": RelayPaint02.ORANGE,
		&"shield": RelayPaint02.CRIMSON,
		&"boost": RelayPaint02.TEAL,
		&"relay": RelayPaint02.BLUE
	}
	for kind: StringName in colors:
		loads[kind] = RelayFreight02.new().capsule(colors[kind], kind == &"relay")
		heads[kind] = RelayFleet02.new().head(kind)
	rotor.size = Vector2(.902, .902)
	prop.shader = preload("res://dev/servo3d/express/rotor.gdshader")
