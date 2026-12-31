class_name BossSoulsClear
extends Node
## n45 wanted-sign: the panel of the four souls makes way for a boss as his bar does. While he, a
## helper or Rivet is drawn where it stands it sinks to the picture's lower edge, the names and the
## upper half of the faces with their cooldown still up, and it rises when the place has been free
## (BossBarClear's rule, asked for the panel's own box). Arena only: quest 1 keeps its strip. View
## only.

## The share of the panel's height that stays in the picture.
const STAYS: float = 0.46
const GROUP: StringName = &"soul_strip"

var clear: BossBarClear = BossBarClear.new()
## Sim metres to screen px (BossView's).
var world: Callable = Callable()


static func mount(layer: CanvasLayer, hook: BossHook, p_world: Callable) -> void:
	if not HudWanted.on():
		return
	var c: BossSoulsClear = BossSoulsClear.new()
	c.clear.hook = hook
	c.world = p_world
	layer.add_child(c)


## Where the panel stands when nobody is under it, screen px.
static func box(strip: GhostFormHud) -> Rect2:
	var l: GhostFormLayout = strip.layout
	var card: Vector2 = Vector2(l.card_w(strip.shown_chips().size()), l.card_h)
	return Rect2(strip.corner(), card).grow(GhostChipNumber.STRIP_GROW)


## How far down it goes at `k` of the way.
static func sink(strip: GhostFormHud, k: float) -> float:
	var l: GhostFormLayout = strip.layout
	return (l.card_h * (1.0 - STAYS) + l.margin) * k


func _process(_delta: float) -> void:
	var strip: GhostFormHud = get_tree().get_first_node_in_group(GROUP) as GhostFormHud
	if strip == null:
		return
	var xf: Transform2D = world.call()
	clear.watch(box(strip), xf)
	strip.position.y = sink(strip, clear.eased())
