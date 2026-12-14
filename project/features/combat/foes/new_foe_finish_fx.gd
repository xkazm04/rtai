class_name NewFoeFinishFx
extends RobotDeathFx
## n40 foes: the finisher kill of an n39 street kind (--foes-n40). The blow throws its body back
## along the blow in its drawn DYING pose, it lands in its drawn WRECK pose (NewFoeDown), and the
## part its question was built on goes with it (NewFoeFinishParts): the pouncer's springs fly out,
## the winch's cable lashes out and drops, the lobber's canisters cook off and roll, the snapper's
## jaw claps shut and its tongs collapse. Render only, like every RobotDeathFx.

const KIND: StringName = &"new_foe_finish"
## Ticks the dying drawing flies before the wreck lands, the throw (m) and the arc's top (m).
const FLY_TICKS: int = 18
const THROW_M: float = 1.5
const ARC_M: float = 0.5
const POP_TICKS: int = 4

var _cell: Sprite2D
var _face: int = 0


## True when kind `h` died to a finisher on its death tick and has a down card to die in.
static func claims(arena: CombatArena, h: Fighter) -> bool:
	if arena == null or not NewFoes.is_kind(h.archetype) or not DuelParry.on(arena):
		return false
	if not NewFoesN40.on() or NewFoeDown.texture(h.archetype) == null:
		return false
	return arena.duel.stance.tally.finish_tick == h.hurt_tick


## The death fighter `h` dies by under the flag: its finisher kill, an electric power-down made
## a shutdown into its wreck (NewFoeFallFx.death_for), else `death` as the machines play it.
static func death_for(arena: CombatArena, h: Fighter, death: StringName) -> StringName:
	return KIND if claims(arena, h) else NewFoeFallFx.death_for(h, death)


## The fx that draws death `death` of an n39 kind under the flag, or null (the machines' own):
## the finisher's (play marked it KIND) or a fall that lands in the kind's wreck.
static func own(archetype: StringName, death: StringName) -> RobotDeathFx:
	if death == KIND:
		return NewFoeFinishFx.new()
	return NewFoeFallFx.new() if NewFoeFallFx.takes(archetype, death) else null


func build() -> void:
	_cell = sprite_of(body)
	if _cell == null:
		return
	_face = _cell.frame_coords.x
	_cell.texture = NewFoeDown.texture(archetype)
	_cell.hframes = RigHeadCard.FRAMES
	_cell.vframes = NewFoeDown.ROWS
	_cell.frame_coords = Vector2i(_face, NewFoeDown.DYING)


func pose(a: int) -> void:
	if _cell == null:
		return
	var k: float = ease_out(span(a, 0, FLY_TICKS))
	_cell.frame_coords.y = NewFoeDown.DYING if a < FLY_TICKS else NewFoeDown.WRECK
	var lift: float = sin(PI * k) * ARC_M if a < FLY_TICKS else 0.0
	var bounce: float = 0.0
	if not still and a >= FLY_TICKS:
		bounce = maxf(0.0, sin(float(a - FLY_TICKS) * 0.5)) * exp(-float(a - FLY_TICKS) / 5.0)
	var slide: Vector2 = Vector2(dir.x, dir.y * 0.5) * THROW_M * k * ppm
	pivot.position = slide - Vector2(0.0, (lift + 0.08 * bounce) * ppm)
	var pop: float = 1.0 + 0.1 * exp(-float(a) / 2.0) if a < POP_TICKS and not still else 1.0
	pivot.scale = Vector2(pop, pop)
	pivot.rotation = 0.0
	body.modulate = Color.WHITE.lerp(Color(0.72, 0.7, 0.7), span(a, FLY_TICKS, 90))


func paint_over(a: int) -> void:
	NewFoeFinishParts.paint(self, a)


## Where the body lies now (px, this node's space).
func rest() -> Vector2:
	return pivot.position


static func sprite_of(root: Node) -> Sprite2D:
	for ch: Node in root.get_children():
		if ch is Sprite2D:
			return ch as Sprite2D
	return null
