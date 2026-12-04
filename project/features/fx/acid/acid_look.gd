class_name AcidLook
extends Node
## The weekend lab's saturated yard (--acid-look=on, the survival yard only): colour and light over
## the world (acid_print), warm lamp pools, out-of-focus shapes in front (AcidFront) and the attack
## light (AcidStrikes). The page's D4/D5 print is off here, the figures keep theirs. View only: it
## reads the fight and never writes it.

const SHADER: Shader = preload("res://features/fx/acid/acid_print.gdshader")
## After the view has placed the camera this frame.
const PRIORITY: int = 20
## A lamp stands on the parapet; its pool falls this share of the way out from the middle.
const LAMP_IN: float = 0.93

var rules: AcidRules
var stage: PrintStage
var _strikes: AcidStrikes
var _front: AcidFront
var _mat: ShaderMaterial = ShaderMaterial.new()


## `deck`: the yard's floor (m). Null with the flag off.
static func attach(
	host: Node, print_stage: PrintStage, arena: CombatArena, deck: Rect2
) -> AcidLook:
	if not AcidRules.wanted() or print_stage == null:
		return null
	var look: AcidLook = AcidLook.new()
	look.rules = AcidRules.shipped()
	look.stage = print_stage
	host.add_child(look)
	look._build(deck)
	look._lamps(arena)
	look._over(arena)
	return look


func _build(deck: Rect2) -> void:
	process_priority = PRIORITY
	stage.look_id = LookProfiles.OFF
	_mat.shader = SHADER
	_mat.set_shader_parameter(&"grime_tex", GrimeLattice.texture())
	_mat.set_shader_parameter(
		&"deck", Vector4(deck.position.x, deck.position.y, deck.size.x, deck.size.y)
	)
	var light: Dictionary = rules.section("light")
	var pools: Array[Vector4] = []
	var turns: PackedFloat32Array = PackedFloat32Array()
	for row: Dictionary in rules.rows("floodlights"):
		var at: Vector2 = rules.vec(row, "at")
		var half: Vector2 = rules.vec(row, "half_m")
		pools.append(Vector4(at.x, at.y, half.x, half.y))
		@warning_ignore("return_value_discarded")
		turns.append(rules.num(row, "turn"))
	_mat.set_shader_parameter(&"pools", pools)
	_mat.set_shader_parameter(&"turns", turns)
	for key: String in ["key_hue", "mid_hue", "shade_hue"]:
		_mat.set_shader_parameter(key, rules.colour(light, key))
	for key: String in ["lean", "level"]:
		_mat.set_shader_parameter(key, rules.three(light, key))
	for key: String in ["hatch_m", "spill_m", "stain"]:
		_mat.set_shader_parameter(key, rules.num(light, key))
	var rect: ColorRect = ColorRect.new()
	rect.material = _mat
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"print")
	layer.add_child(rect)
	add_child(layer)


## What draws over the figures: the attack light, then the rigging nearest the camera.
func _over(arena: CombatArena) -> void:
	var glow: CanvasLayer = CanvasLayer.new()
	glow.layer = RenderLayers.canvas(&"emissive")
	glow.follow_viewport_enabled = true
	_strikes = AcidStrikes.make(rules, arena, stage.lights)
	_strikes.calm = stage.rig != null and stage.rig.reduced_motion
	_strikes.follow(stage.actor_layer())
	glow.add_child(_strikes)
	add_child(glow)
	var near: CanvasLayer = CanvasLayer.new()
	near.layer = RenderLayers.canvas(&"emissive")
	_front = AcidFront.make(rules, arena)
	near.add_child(_front)
	add_child(near)


## Held light_ink pools: they warm the floor and whoever stands in them.
func _lamps(arena: CombatArena) -> void:
	var lights: LightLayer = stage.lights
	for row: Dictionary in rules.rows("light_kinds"):
		var kind: Dictionary = row.duplicate()
		kind["color"] = rules.colour(row, "hex")
		kind["alt_color"] = rules.colour(row, "rim_hex")
		lights.kinds[StringName(rules.table.text(row, "id"))] = kind
	for row: Dictionary in rules.rows("lamps"):
		var at: Vector2 = rules.vec(row, "at") * LAMP_IN * SimConst.PX_PER_M
		@warning_ignore("return_value_discarded")
		lights.add(&"acid_lamp", at, 0.0, arena.tick)


func _process(_delta: float) -> void:
	_ink_figures()
	var xf: Transform2D = (
		get_viewport().get_final_transform() * get_viewport().get_canvas_transform()
	)
	_front.place(get_viewport().get_canvas_transform())
	_mat.set_shader_parameter(&"origin_px", xf.origin)
	_mat.set_shader_parameter(&"m_per_px", Vector2.ONE / (xf.get_scale() * SimConst.PX_PER_M))


## The `off` look drops the figures' print with the page's: put it back.
func _ink_figures() -> void:
	if stage.item_material().shader != null:
		return
	var inks: LookParams = LookProfiles.shared().resolve(&"d4", stage.zoom * SimConst.PX_PER_M)
	for m: ShaderMaterial in [stage.item_material(), stage.fx_material(), stage.cast_material()]:
		m.shader = load(PrintStage.ITEM_SHADER)
		inks.apply(null, m)
