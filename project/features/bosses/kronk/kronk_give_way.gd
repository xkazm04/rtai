class_name KronkGiveWay
extends RefCounted
## n45 (`--kronk-scrap-n45`, render only, with KronkSeen): what is round Rivet in the Kronk fight
## gives way to him; he is not touched. Two things:
## - The orbiting scrap. A chunk that comes over Rivet or a cultist is printed once more under
##   everybody, whole, and the print over them goes: all of it where the man stands nearer the
##   camera, down to THIN where the chunk is truly in front of him. So it stays whole beside him.
##   The chunks' shadows lie on the ground, not on the men.
## - Kronk behind him (kronk_seen.gdshader, `give`): close round his figure the bright paint of the
##   body, the crane and the magnet goes to plain soot: stripes, lamps, edge lights, pale steel.
## The hurl's gathering keeps its look: it tells the blow.

const FLAG: String = "--kronk-scrap-n45"
## What is left of a chunk over a man it is in front of.
const THIN: float = 0.25
## A chunk's middle this near a man's figure (m) covers him, this far it does not touch him.
const TOUCH_M: Vector2 = Vector2(1.1, 1.75)
## How far one must stand before the other for "nearer the camera" to be sure (m).
const DEPTH_M: float = 0.5
## The drawn figures: how high their middle line begins and ends over the feet (m).
const RIVET_M: Vector2 = Vector2(0.4, 2.2)
const CULT_M: Vector2 = Vector2(0.3, 1.8)
## Round Rivet's middle line (m): all of the bright paint gone, none of it gone.
const ROUND_M: Vector2 = Vector2(0.9, 1.9)
const NOWHERE: Vector4 = Vector4(-1.0e6, -1.0e6, -1.0e6, 1.0)

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1

var view: KronkBodyView = null
## By chunk (KronkHalo.list): how strong its print over the men is, and the one under them.
var over: PackedFloat32Array = PackedFloat32Array()
var under: PackedFloat32Array = PackedFloat32Array()
var _soft: Array[ShaderMaterial] = []


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Null and nothing touched when off. The two layers under the men go before KronkCult's.
static func attach(seen: KronkSeen, ground: Node2D) -> KronkGiveWay:
	if not on():
		return null
	var w: KronkGiveWay = KronkGiveWay.new()
	w.view = seen.view
	w._soft = [seen.body, seen.soot, seen.dull, seen.steel]
	for behind: bool in [true, false]:
		var under_men: Node2D = ground if behind else seen.view
		seen._layer(under_men, seen.dull, w._draw_under.bind(behind))
		under_men.move_child(seen.layers[-1], 0)
	return w


func step() -> void:
	var halo: KronkHalo = view.moves().halo
	var men: Array[Vector4] = figures()
	var keep: float = smoothstep(0.0, 0.4, KronkRing.gathered(view.fight, halo))
	over = PackedFloat32Array()
	under = PackedFloat32Array()
	for i: int in halo.list().size():
		var is_far: bool = halo.list()[i].pos.y < view.fight.body.pos.y
		var got: Vector2 = shares(halo.list()[i].pos, men, is_far, view.fight.body.pos.y)
		over = over + PackedFloat32Array([lerpf(got.x, 1.0, keep)])
		under = under + PackedFloat32Array([got.y * (1.0 - keep)])
	_soften()


## Everybody a chunk can cover: x, y (m, the feet), then where the figure's middle line begins and
## ends over them (m). Rivet first.
func figures() -> Array[Vector4]:
	var out: Array[Vector4] = []
	if view.arena != null and view.arena.rivet.alive():
		var at: Vector2 = view.arena.rivet.pos
		out.append(Vector4(at.x, at.y, RIVET_M.x, RIVET_M.y))
	for f: BossFight in view.standing_adds():
		out.append(Vector4(f.body.pos.x, f.body.pos.y, CULT_M.x, CULT_M.y))
	return out


## A chunk over `at`: x = the print over the men, y = the one under them. `is_far`: it passes
## behind Kronk (his feet at `line`), where only the men behind him can be under it.
static func shares(at: Vector2, men: Array[Vector4], is_far: bool, line: float) -> Vector2:
	var out: Vector2 = Vector2(1.0, 0.0)
	for m: Vector4 in men:
		if is_far and m.y >= line:
			continue
		var c: float = covers(at, m)
		if c <= 0.0:
			continue
		var nearer: float = smoothstep(-DEPTH_M, DEPTH_M, m.y - at.y)
		out.x = minf(out.x, 1.0 - c * lerpf(1.0 - THIN, 1.0, nearer))
		out.y = 1.0
	return out


## 0..1: how much a chunk over `at` lies on the figure `m`, as both are drawn.
static func covers(at: Vector2, m: Vector4) -> float:
	var mid: Vector2 = at - Vector2(0.0, KronkRing.HANG_M)
	var foot: Vector2 = Vector2(m.x, m.y)
	var on_line: Vector2 = Vector2(m.x, clampf(mid.y, foot.y - m.w, foot.y - m.z))
	return 1.0 - smoothstep(TOUCH_M.x, TOUCH_M.y, mid.distance_to(on_line))


## Where Kronk's paint gives way: Rivet's middle line on the canvas and how wide round it (px).
func _soften() -> void:
	var line: Vector4 = NOWHERE
	var width: Vector2 = Vector2.ONE
	if view.arena != null and view.arena.rivet.alive():
		var to: Transform2D = view.get_global_transform()
		var at: Vector2 = view.arena.rivet.pos
		var low: Vector2 = to * KronkDraw.px(at - Vector2(0.0, RIVET_M.x))
		var high: Vector2 = to * KronkDraw.px(at - Vector2(0.0, RIVET_M.y))
		line = Vector4(low.x, low.y, high.x, high.y)
		width = ROUND_M * KronkDraw.PX * to.get_scale().x
	for paint: ShaderMaterial in _soft:
		paint.set_shader_parameter(&"him", line)
		paint.set_shader_parameter(&"him_px", width)


func _draw_under(ci: Node2D, behind: bool) -> void:
	if view.fight == null or view.moves() == null:
		return
	KronkRing.under(ci, view.fight, view.moves().halo, behind, under)
