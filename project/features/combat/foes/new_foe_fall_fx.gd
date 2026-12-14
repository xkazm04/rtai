class_name NewFoeFallFx
extends RobotDeathFall
## n40 foes (--foes-n40): a gunned, clubbed or burnt n39 kind dies as every machine does
## (RobotDeathFall: the rounds and holes, the dent, the flames), but lands in its own drawn body
## (NewFoeDown): the dying drawing as it goes over, then its wreck, instead of its standing card
## lying tipped on its side. The holes are on the standing card, so they go with it.

## The tick the wreck lands, by death; the dying drawing shows for DYING_TICKS before it.
const LAND: Dictionary[StringName, int] = {
	&"robot_riddled": 32, &"robot_crumpled": 32, &"robot_burnt": 86
}
const DYING_TICKS: int = 8

var _cell: Sprite2D
var _face: int = 0


static func takes(archetype: StringName, death: StringName) -> bool:
	if not NewFoesN40.on() or not NewFoes.is_kind(archetype) or not LAND.has(death):
		return false
	return NewFoeDown.texture(archetype) != null


func build() -> void:
	super.build()
	_cell = NewFoeFinishFx.sprite_of(body)
	if _cell != null:
		_face = _cell.frame_coords.x


func pose(a: int) -> void:
	super.pose(a)
	var land: int = LAND.get(kind, 32)
	if _cell == null or a < land - DYING_TICKS:
		return
	if _cell.texture != NewFoeDown.texture(archetype):
		_cell.texture = NewFoeDown.texture(archetype)
		_cell.hframes = RigHeadCard.FRAMES
		_cell.vframes = NewFoeDown.ROWS
	_cell.frame_coords = Vector2i(_face, NewFoeDown.DYING if a < land else NewFoeDown.WRECK)
	pivot.rotation = 0.0
	pivot.scale = Vector2.ONE
	marks.visible = false
