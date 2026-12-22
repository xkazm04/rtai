class_name RoomFigures
extends RefCounted
## n43 light: the two fighters of a boss room, told to the grade (grade_ink.gdshader `figures`): it
## lifts over their whole bodies, so a boss taller than the pool at his feet, or one who steps out
## of it, keeps the colours and the edge his wind-up is read by. Render only.

const RIVET: Vector2 = Vector2(0.9, 2.0)
## The boss's half-width, from his body's radius (m).
const HALF_K: float = 1.6
## His drawn height when BossBody has no row.
const TALL_M: float = 4.0


static func show_on(lights: LightLayer, fight: BossFight, rivet: Vector2) -> void:
	var gk: float = maxf(ViewMode.shared().ground_k(), 0.05)
	var at: Vector2 = fight.body.pos
	var half: float = fight.body.radius_m * HALF_K
	var shape: BossBody = BossBody.shipped()
	var tall: float = shape.drawn_h_m(fight.spec.id, BossBody.phase_of(fight), TALL_M)
	var rows: PackedVector4Array = PackedVector4Array(
		[
			Vector4(at.x, at.y, half, maxf(tall - half, 0.0) / gk),
			Vector4(rivet.x, rivet.y, RIVET.x, (RIVET.y - RIVET.x) / gk),
		]
	)
	var mat: ShaderMaterial = lights.grade_material()
	mat.set_shader_parameter(&"figures", rows)
	mat.set_shader_parameter(&"figure_n", rows.size())


static func clear(lights: LightLayer) -> void:
	lights.grade_material().set_shader_parameter(&"figure_n", 0)
