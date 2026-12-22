class_name KronkXray
extends Node2D
## Rivet behind the giant (n38): his drawn body is 8 m tall, so a Rivet anywhere up the floor
## behind him used to fade the whole giant out (half of a close fight he was a ghost). Now the
## body stays near solid and Rivet is drawn over it as the arena's own occlusion mark: an ink
## silhouette with a cream rim (PropOcclusion's), as strong as he is hidden. Render only.

## Rivet's drawn height (m) from his feet to the top of his head.
const RIVET_H_M: float = 1.8
## The rim's width (px), PropOcclusion's (half the print's line).
const RIM_PX: float = 1.5

var view: KronkBodyView = null


static func attach(to: KronkBodyView) -> void:
	if RivetSeen.on() and ViewMode.shared().cards:
		return  # n44 seen: he prints through every boss
	var x: KronkXray = KronkXray.new()
	x.view = to
	x.z_index = 3
	to.add_child(x)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if view == null or view.fight == null or view.arena == null:
		return
	var k: float = view.hides_rivet()
	if k <= 0.05 or not view.arena.rivet.alive():
		return
	var feet: Vector2 = KronkDraw.px(view.arena.rivet.pos)
	var head: Vector2 = feet + Vector2(0.0, -RIVET_H_M * KronkDraw.PX)
	var fig: PackedVector2Array = PropOcclusion.silhouette(feet, head)
	draw_colored_polygon(fig, Color(PropOcclusion.SILHOUETTE, PropOcclusion.SILHOUETTE.a * k))
	@warning_ignore("return_value_discarded")
	fig.append(fig[0])
	draw_polyline(fig, Color(PropOcclusion.RIM, PropOcclusion.RIM.a * k), RIM_PX)
