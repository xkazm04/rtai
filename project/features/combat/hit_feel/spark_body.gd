class_name SparkBody
extends RefCounted
## n35 types2 Y1: where a typed hit's spark draws on the struck robot as the player sees it. The
## robot cards (CastFarCard, one per kind, children of ArenaRobotRigs) stand on the sim ground
## point and are drawn taller and wider than the sim radius, so a spark at the sim contact point sat
## on Rivet's blade. The foot is the card's placed origin (in the staged take a struck thug's card
## stood 1.9 m off its sim point, which sat 0.45 m from Rivet); the card's cell from its foot row up
## to its top edge (`offset.y` through the card's scale) gives the drawn height.
## The spark goes on the chest, nudged toward Rivet's side of the body, sized from that height.
## View only; returns metres in the sim's frame (FxView draws them through Ink.px at its scale).
## `--spark-body=off` is the before (the contact point, TypeSparks n35 T3).

const FLAG: String = "--spark-body"
## The cell's padding above the head: the drawn figure is about this share of foot-to-cell-top.
const FIGURE_OF_CELL: float = 0.85
## The chest: this share of the figure's height above the foot.
const CHEST_UP: float = 0.55
## Toward Rivet's side: this share of the figure's height off the centre line (the body's edge).
const SIDE: float = 0.1
## A rig drawn without a card (no sheet for the kind): its figure height (the cast's p55 height).
const RIG_HEIGHT_M: float = 2.0
## How long the search for the robots' layer waits after a miss (frames).
const RETRY_FRAMES: int = 60

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag

var _robots: ArenaRobotRigs = null
var _next_look: int = 0


## True when sparks anchor on the drawn body (the flag, default on; `mode` when a test set it).
static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) != "off"


## The chest point (x, y, metres) and the drawn figure height (z, metres) of a body whose foot is
## at `foot` and whose figure stands `height_m` tall (screen up is -y), nudged toward `toward`.
static func anchor(foot: Vector2, height_m: float, toward: Vector2) -> Vector3:
	var side: float = signf(toward.x) * height_m * SIDE if absf(toward.x) > 0.001 else 0.0
	return Vector3(foot.x + side, foot.y - height_m * CHEST_UP, height_m)


## A card's drawn figure height in metres: its cell from the foot row up, through its scale.
## A tall cell's extra head room (the gunner's barrel) is not figure.
static func height_of(card: Sprite2D) -> float:
	var room: float = 0.0
	if card.texture != null and CastCardKinds.tall(card.texture.resource_path):
		room = CastCardKinds.TALL_PX - CastCardKinds.CELL_PX
	var up: Vector2 = card.transform.basis_xform(Vector2(0.0, card.offset.y + room))
	return up.length() / SimConst.PX_PER_M * FIGURE_OF_CELL


## The shown card of robot rig `rig` (any CastFarCard kept in its meta), or null.
static func card_of(rig: CutRig) -> Sprite2D:
	for key: StringName in rig.get_meta_list():
		var v: Variant = rig.get_meta(key)
		if not v is CastFarCard:
			continue
		var card: CastFarCard = v
		if card.visible:
			return card
	return null


## The chest anchor of fighter `h` as drawn, toward `rivet_at` (metres); z = 0 when no robot body
## is drawn for it.
func locate(h: Fighter, rivet_at: Vector2) -> Vector3:
	if not is_instance_valid(_robots):
		return Vector3.ZERO
	var rig: CutRig = _robots.rig_for(h.id)
	if rig == null:
		return Vector3.ZERO
	var card: Sprite2D = card_of(rig)
	var foot: Vector2 = (rig.position if card == null else card.position) / SimConst.PX_PER_M
	return anchor(foot, RIG_HEIGHT_M if card == null else height_of(card), rivet_at - foot)


## Where the torso is in the card currently on screen. RobotDeaths also knows the
## turret and war machine, which have their own sprite classes and ground anchors.
func plate(h: Fighter) -> Vector3:
	if not is_instance_valid(_robots):
		return Vector3.ZERO
	var rig: CutRig = _robots.rig_for(h.id)
	var card: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if card == null:
		return Vector3.ZERO
	var cell: Rect2 = card.get_rect()
	var chest: Vector2 = cell.position + cell.size * Vector2(0.5, 0.49)
	var point: Vector2 = card.transform * chest / SimConst.PX_PER_M
	return Vector3(point.x, point.y, height_of(card))


## Finds the robots' layer beside `fx` (ArenaRigs adds it to the same actor layer); retried every
## RETRY_FRAMES after a miss. Quest 1 has none: every locate is then z = 0.
func find(fx: Node) -> void:
	if is_instance_valid(_robots) or Engine.get_process_frames() < _next_look:
		return
	_next_look = Engine.get_process_frames() + RETRY_FRAMES
	var layer: Node = fx.get_parent()
	if layer == null:
		return
	for child: Node in layer.get_children():
		if child is ArenaRobotRigs:
			_robots = child as ArenaRobotRigs
			return
