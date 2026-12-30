class_name StreetSteam
extends Node2D
## A grate in the pavement and its plume (n43 street): paper puffs that thin out as they climb and
## lean with the wind. n45: the puffs share one round shape instead of sending sixteen new ones to
## the graphics card a tick, and a grate off the screen is not drawn.

const PUFFS: int = 8
const PUFF_TICKS: float = 190.0
## Where the plume can be, from its grate.
const REACH: Rect2 = Rect2(-66.0, -96.0, 132.0, 108.0)
## As many corners as the engine gives draw_circle.
const CORNERS: int = 64

static var _round: ArrayMesh = null

var _at: Vector2
var _salt: float
var _env: StreetEnv


static func mount(parent: Node, place: StreetPlace, env: StreetEnv) -> StreetSteam:
	var s: StreetSteam = StreetSteam.new()
	s._at = place.vent
	s._salt = StreetEnv.unit(place.key, 65)
	s._env = env
	parent.add_child(s)
	return s


func refresh(view: Rect2) -> void:
	visible = view.intersects(Rect2(_at + REACH.position, REACH.size))
	if visible:
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(_at - Vector2(13.0, 5.0), Vector2(26.0, 10.0)), StreetAir.INK)
	for i: int in 5:
		draw_rect(Rect2(_at + Vector2(-11.0 + i * 5.0, -3.5), Vector2(2.0, 7.0)), StreetAir.SHADE)
	var lean: float = 10.0 + 34.0 * StreetAir.gust(_env.tick)
	var puffs: Array[Vector3] = []
	for i: int in range(PUFFS, 0, -1):
		var t: float = fposmod(_env.tick / PUFF_TICKS + float(i) / PUFFS + _salt, 1.0)
		var r: float = (2.5 + 9.5 * sqrt(t)) * (1.0 - smoothstep(0.62, 1.0, t))
		var sway: float = sin(t * 8.0 + _salt * 30.0 + i) * 5.0 * t
		if r >= 1.0:
			puffs.append(Vector3(_at.x + lean * t * t + sway, _at.y - 74.0 * t, r))
	for p: Vector3 in puffs:  # one ink line round the whole plume, not round each puff
		_disc(Vector2(p.x, p.y), p.z + 1.3, StreetAir.INK)
	for p: Vector3 in puffs:
		_disc(Vector2(p.x, p.y), p.z, StreetAir.PAPER)
	for p: Vector3 in puffs:
		draw_arc(Vector2(p.x, p.y), p.z * 0.6, 0.4, 2.3, 8, StreetAir.SHADE, 1.3, true)


func _disc(at: Vector2, r: float, ink: Color) -> void:
	draw_mesh(round_shape(), null, Transform2D(Vector2(r, 0.0), Vector2(0.0, r), at), ink)


## A disc of radius 1.
static func round_shape() -> ArrayMesh:
	if _round != null:
		return _round
	var rim: PackedVector2Array = PackedVector2Array([Vector2.ZERO])
	var cuts: PackedInt32Array = PackedInt32Array()
	for i: int in CORNERS:
		var a: float = TAU * i / CORNERS
		@warning_ignore("return_value_discarded")
		rim.append(Vector2(cos(a), sin(a)))
		cuts.append_array(PackedInt32Array([0, 1 + i, 1 + (i + 1) % CORNERS]))
	var arrays: Array = []
	@warning_ignore("return_value_discarded")
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = rim
	arrays[Mesh.ARRAY_INDEX] = cuts
	_round = ArrayMesh.new()
	_round.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _round
