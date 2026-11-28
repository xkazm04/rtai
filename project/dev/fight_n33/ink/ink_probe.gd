extends FlashTake
## The ink scene replays the flash take with a diagnostic material on the struck card only.

var arm: String = OS.get_environment("GTAI_INK_ARM")


func start() -> void:
	super.start()
	if arm not in ["shown", "zero", "mask", "tag_shown", "tag_zero"]:
		error = "unknown ink control: " + arm
	set_process(true)


func _process(_delta: float) -> void:
	if hidden:
		super._process(SimClock.TICK_DT)
	elif snap >= 0 and frames[snap] <= 2:
		var card: Sprite2D = _cast.rigs.rig_for(victim.id).head_card
		if card == null or not card.is_visible_in_tree():
			error = "missing visible card on " + String(kind)
			return
		var mat: ShaderMaterial = card.material as ShaderMaterial
		if mat == null or mat.shader.resource_path != InkHit.SHADER:
			error = "missing hit material on " + String(kind)
			return
		var source: ShaderMaterial = mat
		if arm != "shown":
			mat = mat.duplicate() as ShaderMaterial
			card.material = mat
		if arm.begins_with("tag_"):
			var tag: Shader = Shader.new()
			assert(mat.shader.code.count("vec4(INK, 1.0)") == 1)
			tag.code = mat.shader.code.replace("vec4(INK, 1.0)", "vec4(1.0, 0.0, 1.0, 1.0)")
			mat.shader = tag
			for key: String in ["hit_edge", "flash", "cells"]:
				mat.set_shader_parameter(key, source.get_shader_parameter(key))
		if arm.ends_with("zero"):
			mat.set_shader_parameter("hit_edge", 0.0)
		if arm == "mask":
			mat.shader = load("res://dev/fight_n33/ink/ink_mask.gdshader") as Shader
		elif arm in ["shown", "zero"]:
			var t: Transform2D = card.get_global_transform_with_canvas()
			var edge: float = mat.get_shader_parameter("hit_edge")
			var flash: float = mat.get_shader_parameter("flash")
			var basis: Array[float] = [t.x.x, t.x.y, t.y.x, t.y.y]
			var atlas: String = card.texture.resource_path
			var row: Array = [kind, snap, facts.contact, atlas, card.frame, [edge, flash], basis]
			Log.info("ink", JSON.stringify(row))
