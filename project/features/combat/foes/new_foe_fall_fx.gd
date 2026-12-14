class_name NewFoeFallFx
extends RobotDeathFall
## n40 foes (--foes-n40): a gunned, clubbed or burnt n39 kind dies as every machine does
## (RobotDeathFall: the rounds and holes, the dent, the flames), but lands in its own drawn body
## (NewFoeDown): the dying drawing as it goes over, then its wreck, instead of its standing card
## lying tipped on its side. The holes are on the standing card, so they go with it.
## An electric kill (the machines' standard power-down, which only the hidden rig played: the
## card stood on, dead) is SHUTDOWN here: it seizes in short spark bursts (the machines' own
## RobotDeathArt sparks), its plates grey, it goes over.

## The tick the wreck lands, by death; the dying drawing shows for DYING_TICKS before it.
const SHUTDOWN: StringName = &"new_foe_shutdown"
const LAND: Dictionary[StringName, int] = {
	&"robot_riddled": 32, &"robot_crumpled": 32, &"robot_burnt": 86, SHUTDOWN: 30
}
## Ticks the shutdown seizes standing before it goes over.
const SEIZE_TICKS: int = 20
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


## The death n39 kind `h` dies by under the flag: the machines' standard power-down (`death`)
## becomes SHUTDOWN; any other death stays what it is.
static func death_for(h: Fighter, death: StringName) -> StringName:
	if death != RobotDeathType.STANDARD or not NewFoes.is_kind(h.archetype):
		return death
	return SHUTDOWN if takes(h.archetype, SHUTDOWN) else death


func pose(a: int) -> void:
	if kind == SHUTDOWN:
		_seize(a)
	else:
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


func paint_over(a: int) -> void:
	if kind != SHUTDOWN:
		super.paint_over(a)
		return
	for burst: int in [0, 7, 14]:  # three short bursts while it seizes
		var at: Vector2 = pivot.transform * on_body(0.45 + 0.1 * float(burst) / 7.0, 0.3)
		over_art.sparks(at, Vector2.UP, a - burst, 5)


## The power-down: it stands locked in a fine shudder while its plates go dark.
func _seize(a: int) -> void:
	var shake: float = (
		0.0 if still else sin(float(a) * 2.3) * 0.035 * (1.0 - span(a, 0, SEIZE_TICKS))
	)
	lay(shake, 1.0, 0.0)
	body.modulate = Color.WHITE.lerp(Color(0.6, 0.6, 0.62), span(a, 0, SEIZE_TICKS))
