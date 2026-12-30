class_name CrowdUprightBaker
extends Node
## Fills CrowdUpright's atlas at load: eleven real rigs, one a person, each stood in every facing
## and felled as a near one is; the cards they draw are copied as they stand to their feet, laid out
## on one sheet and rendered once. So a far figure is the near one's own drawing.

const TICK: float = 1.0 / 60.0
## The fall's tick halfway down, and the ticks after its end until he lies still.
const FALLS_AT: int = 5
const STILL: int = 6

var _rigs: Array[CutRig] = []
var _sheet: SubViewport = null
var _image: Image = null
var _readback: CrowdReadback = CrowdReadback.new()
var _carried: float = 0.0


## False: these rigs draw no whole figures under this view, or the sheet never came back from the
## graphics card; the plain atlas has to do.
func bake(atlas: CrowdAtlas) -> bool:
	_sheet = SubViewport.new()
	_sheet.size = CrowdUpright.SIZE
	_sheet.transparent_bg = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_sheet)
	var stage: Node2D = Node2D.new()
	add_child(stage)
	stage.visible = false
	for person: int in CrowdUpright.PEOPLE:
		_people(stage, person)
	if not _fill():
		return false
	await RenderingServer.frame_post_draw
	_readback.request(_sheet, _take)
	await _drain()
	if _image == null or _image.is_empty():
		return false
	_image.convert(Image.FORMAT_RGBA8)
	atlas.texture = ImageTexture.create_from_image(_image)
	atlas.upright = true
	atlas.carried = _carried
	return true


func _take(shot: Image) -> void:
	_image = shot


## Waits (rendered frames, at most CrowdBaker.WAIT_FRAMES) for the sheet, as CrowdBaker does.
func _drain() -> void:
	var waited: int = 0
	while _readback.pending > 0 and waited < CrowdBaker.WAIT_FRAMES:
		await RenderingServer.frame_post_draw
		waited += 1
	if _image == null:
		Log.warn("characters", "crowd sheet: not read back")


func _people(stage: Node2D, person: int) -> void:
	var look: RigVariant = RigVariant.crowd(CrowdUpright.LOOK[person])
	var rig: CutRig = CutRig.new()
	stage.add_child(rig)
	rig.setup(RigPool.plan_of(look.kind), look)
	rig.actor_id = CrowdUpright.actor_of(person)
	_rigs.append(rig)


func _fill() -> bool:
	for person: int in _rigs.size():
		var rig: CutRig = _rigs[person]
		for facing: int in CrowdUpright.FACING_DEG.size():
			if not _walk(rig, person, facing):
				return false
		for facing: int in CrowdUpright.FACING_DEG.size():
			_fall(rig, person, facing)
	StreetDeadPlan.reset()  # the felled rigs are no neighbours of the city's dead
	return true


## Standing, then the four strides: the same card on the same spot with another drawing, as a near
## walker's is. (An officer's near card also rides on its planted boot, up to a hand to and fro;
## at the far layer's own cadence that would be a lurch at every step.)
func _walk(rig: CutRig, person: int, facing: int) -> bool:
	rig.global_position = Vector2.ZERO
	rig.reset_state(deg_to_rad(CrowdUpright.FACING_DEG[facing]))
	rig.drive(TICK)
	rig.drive(TICK)
	if not StreetWalkerCards.hides_parts(rig):
		return false
	for pose: int in CrowdUpright.POSES:
		var at: Vector2i = CrowdUpright.tile_at(person, facing, pose) + CrowdUpright.FEET
		var copy: Sprite2D = _put(rig, _holder(rig, at))
		if copy.material == CardKeyline.material():
			copy.material = null  # drawn by the crowd's own shader, one pixel at any zoom
		if pose > 0:
			copy.frame_coords.y = floori((pose - 1) * copy.vframes / 4.0)
	return true


## A bullet's fall along each facing: halfway down (the side view only), then lying. The fallen
## lie alike: one id for all, so nobody's own pose is remembered for a slot of the city.
func _fall(rig: CutRig, person: int, facing: int) -> void:
	var way: Vector2 = Vector2.from_angle(deg_to_rad(CrowdUpright.FACING_DEG[facing]))
	StreetDeadPlan.reset()
	rig.global_position = Vector2.ZERO
	rig.actor_id = CrowdUpright.actor_of(person)
	rig.reset_state(way.angle())
	rig.drive(TICK)
	rig.actor_id = -1
	rig.clips.die(false)
	HumanReact.on(rig).play(rig, &"death_bullet", way, ReactTable.shipped())
	for tick: int in ceili(rig.react.length / TICK) + STILL:
		rig.global_position = Vector2.ZERO
		rig.drive(TICK)
		if tick == FALLS_AT and way.x == 1.0:
			_put_fallen(rig, person, 0)
	_put_fallen(rig, person, 1 + facing)
	_carried = rig.global_position.length()


func _put_fallen(rig: CutRig, person: int, tile: int) -> void:
	var feet: Vector2i = Vector2i(CrowdUpright.FALL_FEET[tile])
	var at: Vector2i = CrowdUpright.fall_at(person, tile) + feet
	@warning_ignore("return_value_discarded")
	_put(rig, _holder(rig, at, CrowdAtlas.Clip.DEATH))


## Where a figure's feet stand on the sheet: his own build taken out (the shader puts it back).
func _holder(rig: CutRig, feet: Vector2i, clip: CrowdAtlas.Clip = CrowdAtlas.Clip.IDLE) -> Node2D:
	var holder: Node2D = Node2D.new()
	holder.position = Vector2(feet)
	var zoom: Vector2 = CrowdAtlas.bake_scale(ViewMode.shared(), clip)
	holder.scale = zoom / StreetCrowdCards.body_scale_of(rig)
	_sheet.add_child(holder)
	return holder


## The rig's card as it is drawn now, its lying sprites with it, placed from the walker's spot (the
## origin: a blow carries the rig off it, and the near body lies there).
func _put(rig: CutRig, holder: Node2D) -> Sprite2D:
	var card: Sprite2D = rig.head_card
	var copy: Sprite2D = card.duplicate(0) as Sprite2D
	copy.transform = card.global_transform
	copy.self_modulate = Color(1.0, 1.0, 1.0, card.self_modulate.a)
	holder.add_child(copy)
	return copy
