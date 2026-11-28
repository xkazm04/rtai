class_name RocketBlastView
extends Node2D
## After the first flash, the rocket burst, scorch and debris share the ground under the bodies.

var areas: FightAreas
var tick: int = -1
var _colour: WeaponFxColour


static func sync(canvas: CanvasItem, source: FightAreas, now: int) -> void:
	var layer: RocketBlastView = canvas.get_node_or_null(^"RocketBlasts") as RocketBlastView
	if layer == null:
		if source.blasts.is_empty() or not WeaponFxArt.enabled:
			return
		layer = RocketBlastView.new()
		layer.name = &"RocketBlasts"
		layer.z_as_relative = false
		layer.z_index = RenderLayers.z(&"actors") - 1 + RigDepthSort.ground_dz()
		layer.material = canvas.material
		canvas.add_child(layer)
	elif source.blasts.is_empty() and layer.tick == -1:
		return
	layer.areas = source
	layer.tick = -1 if source.blasts.is_empty() else now
	layer.queue_redraw()


static func behind(b: Vector3, age: int, source: FightAreas) -> bool:
	return (
		WeaponFxArt.enabled
		and age >= WeaponFxArt.BLAST_FRAMES[1]
		and b.z >= FightScorch.MIN_BLAST_M
		and b.z < FightNukeArt.NUKE_M
		and not WeaponFxArt.is_fire_burst(b, source)
	)


func _ready() -> void:
	_colour = WeaponFxColour.attach(self, WeaponFxArt.art().fx_colour_dir)


func _draw() -> void:
	if _colour != null:
		_colour.begin(material as ShaderMaterial)
	var previous: WeaponFxColour = WeaponFxArt.colour
	WeaponFxArt.colour = _colour
	for i: int in areas.blasts.size():
		var age: int = tick - areas.blast_ticks[i]
		var b: Vector3 = areas.blasts[i]
		if behind(b, age, areas):
			@warning_ignore("return_value_discarded")
			WeaponFxArt.blast(self, b, age, areas)
	WeaponFxArt.colour = previous


func _exit_tree() -> void:
	if _colour != null:
		_colour.release()
