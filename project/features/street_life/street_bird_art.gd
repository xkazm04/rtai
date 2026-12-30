class_name StreetBirdArt
extends Node2D
## One pigeon's drawing (n45: a bird on the ground keeps its shape and is only moved; before, every
## bird was drawn anew every tick). In the air the wings beat, so there it is drawn each tick.

enum Shape { NONE, UPRIGHT, PECKING, FLYING }

## Paint past the bird's own point, px.
const MARGIN_PX: float = 24.0

var bird: StreetFlock.Bird
var shape: Shape = Shape.NONE


static func mount(parent: Node, of: StreetFlock.Bird) -> StreetBirdArt:
	var art: StreetBirdArt = StreetBirdArt.new()
	art.bird = of
	parent.add_child(art)
	return art


## `near` = its pavement is near enough to be drawn at all.
func refresh(view: Rect2, near: bool) -> void:
	var box: Rect2 = Rect2(bird.pos - Vector2(0.0, bird.z), Vector2(0.0, bird.z))
	visible = near and bird.shown and view.intersects(box.grow(MARGIN_PX))
	if not visible:
		return
	if bird.beat >= 0.0:
		shape = Shape.FLYING
		transform = Transform2D.IDENTITY
		queue_redraw()
		return
	transform = Transform2D(Vector2(-1.0 if bird.left else 1.0, 0.0), Vector2(0.0, 1.0), bird.pos)
	var now: Shape = Shape.PECKING if bird.peck else Shape.UPRIGHT
	if shape != now:
		shape = now
		queue_redraw()


func _draw() -> void:
	if shape == Shape.FLYING:
		StreetFlock.draw_up(self, bird, StreetAir.PAPER, StreetAir.INK, StreetAir.SHADE)
	elif shape != Shape.NONE:
		var peck: bool = shape == Shape.PECKING
		StreetFlock.draw_down(self, peck, StreetAir.PAPER, StreetAir.INK, StreetAir.SHADE)
