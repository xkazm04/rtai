class_name PropPaste
extends Node2D
## n45 who-nearer (render only): a piece somebody stands behind, laid over him as it is printed.
## PropOcclusion draws it anew among the actors, past the print: the crates turned pale and coarse
## for as long as a boss stood behind them. As on the street (GauntletPropFront) the floor's picture
## is copied before any body is drawn and laid back inside the piece's outline, all on the graphics
## card. The ink figures of the hidden stay PropOcclusion's, over this.

var _pieces: PropOcclusion = null
var _copy: BackBufferCopy = BackBufferCopy.new()
var _cuts: Array[PackedVector2Array] = []


## Under `pieces`' own drawing; the copy it takes from lies on the actor `layer`, over the blood.
static func put(pieces: PropOcclusion, layer: Node) -> void:
	var paste: PropPaste = PropPaste.new()
	paste._pieces = pieces
	paste.show_behind_parent = true
	var ink: ShaderMaterial = ShaderMaterial.new()
	ink.shader = GauntletPropFront.SHADER
	paste.material = ink
	paste._copy.z_index = RenderLayers.z(&"blood") + 1
	paste._copy.copy_mode = BackBufferCopy.COPY_MODE_DISABLED
	layer.add_child(paste._copy)
	pieces.add_child(paste)
	pieces.paste = paste


## The pieces of `hits` for this frame, `base` the arena's corner (m).
func lay(hits: Array[PropOcclusion.Hit], base: Vector2) -> void:
	_cuts.clear()
	var done: Dictionary[ArenaStation.Prop, bool] = {}
	for h: PropOcclusion.Hit in hits:
		if done.has(h.prop):
			continue
		done[h.prop] = true
		var size: Vector2 = h.prop.size
		var at: Vector2 = BossView.ink_px(base + h.prop.at - size * 0.5)
		var r: Rect2 = Rect2(at, size * BossView.INK_PX_PER_M)
		_cuts.append_array(_pieces.cut_of(r, h.prop, _pieces.drawn_area(r, h.prop)))
	_copy.copy_mode = (
		BackBufferCopy.COPY_MODE_DISABLED if _cuts.is_empty() else BackBufferCopy.COPY_MODE_VIEWPORT
	)
	queue_redraw()


func _draw() -> void:
	for line: PackedVector2Array in _cuts:
		draw_colored_polygon(line, Color.WHITE)
