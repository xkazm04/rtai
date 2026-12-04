class_name AcidFront
extends Node2D
## Dark, out-of-focus rigging between the camera and the acid yard: cranes, cables and pipe bridges
## hung at fixed places over the deck. They sit nearer than the ground, so they slide past faster
## than it, and they live at the frame's edge only: a shape thins out toward the middle of the
## screen and opens up around every living hostile (acid_front.gdshader). View only.

const SHADER: Shader = preload("res://features/fx/acid/acid_front.gdshader")
## Hostiles the shapes open up around, and how far (m).
const FOES: int = 12
const CLEAR_M: float = 2.4


class Piece:
	var card: Sprite2D = Sprite2D.new()
	var at: Vector2
	var w_m: float
	var near: float


var arena: CombatArena
var _pieces: Array[Piece] = []
var _mat: ShaderMaterial = ShaderMaterial.new()


static func make(rules: AcidRules, p_arena: CombatArena) -> AcidFront:
	var out: AcidFront = AcidFront.new()
	out.arena = p_arena
	out._mat.shader = SHADER
	for row: Dictionary in rules.rows("front"):
		var p: Piece = Piece.new()
		p.card.texture = rules.art(row, "art")
		p.card.rotation = rules.num(row, "turn")
		p.card.material = out._mat
		p.at = rules.vec(row, "at")
		p.w_m = rules.num(row, "w_m")
		p.near = rules.num(row, "near")
		out.add_child(p.card)
		out._pieces.append(p)
	return out


## `xf`: the world canvas on screen this frame.
func place(xf: Transform2D) -> void:
	var screen: Vector2 = get_viewport_rect().size
	var eye: Vector2 = xf.affine_inverse() * (screen * 0.5) / SimConst.PX_PER_M
	var m_px: Vector2 = xf.get_scale() * SimConst.PX_PER_M
	for p: Piece in _pieces:
		p.card.position = screen * 0.5 + (p.at - eye) * p.near * m_px
		p.card.scale = Vector2.ONE * p.w_m * m_px.x / p.card.texture.get_width()
		var half: Vector2 = p.card.texture.get_size() * p.card.scale * 0.5
		var frame: Rect2 = Rect2(Vector2.ZERO, screen).grow(half.length())
		p.card.visible = frame.has_point(p.card.position)
	_mat.set_shader_parameter(&"foes", _foes(xf, screen))
	_mat.set_shader_parameter(&"clear_px", CLEAR_M * m_px.x)


## Where the living hostiles on screen stand (px); unused slots lie far off.
func _foes(xf: Transform2D, screen: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for foe: Fighter in arena.hostiles:
		var at: Vector2 = xf * (foe.pos * SimConst.PX_PER_M)
		if foe.alive() and out.size() < FOES and Rect2(Vector2.ZERO, screen).has_point(at):
			@warning_ignore("return_value_discarded")
			out.append(at)
	while out.size() < FOES:
		@warning_ignore("return_value_discarded")
		out.append(Vector2.ONE * -1.0e5)
	return out
