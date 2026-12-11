class_name TorqueFx
extends Node2D
## What Torque's body shows beside the placeholder card or rig (render only), in the cast's px:
## the olive cooling pack on his back with its two stacks, glowing amber as the heat builds;
## steam off the stacks, a standing white plume while he vents; pale ghosts of his body along a
## dash, a hop, a lunge or a kick (his speed is the read). The heat is on his own body, never on
## the floor.

const OLIVE: Color = Color("#6B7340")
const OLIVE_DARK: Color = Color("#3F4526")
const STEEL: Color = Color("#8E8B86")
## The palette's amber (fire, heat) and ink.
const AMBER: Color = Color("#edab42")
const INK: Color = Color("#17131B")
const STEAM: Color = Color(0.95, 0.93, 0.88, 0.6)
## A body moving faster than this leaves ghosts (m/s).
const GHOST_MPS: float = 11.0
const GHOSTS: int = 6
const PUFFS: int = 7
## The pack's half size against his radius.
const PACK_K: float = 0.75
## A turned round's spark: pale steel (not amber: nothing burns), this many ticks.
const SPARK: Color = Color(0.96, 0.95, 0.9)
const SPARK_TICKS: int = 7
## The phase change's steam ring: its period (ticks) and how far it runs (body radii).
const BURST_TICKS: int = 36
const BURST_REACH: float = 7.0
## The blow-out when he is beaten lasts this long (ticks).
const BLOWOUT_TICKS: int = 150

## The card's shoulder line in this node's space (the pack sits there); INF = no card (the rig).
var shoulders: Vector2 = Vector2.INF
var _fight: BossFight = null
var _moves: TorqueMoves = null
var _standing: bool = false
var _trail: Array[Vector2] = []
var _last: Vector2 = Vector2.INF
var _tick: int = -1
var _frame: int = 0
var _dead: int = -1


## Once per frame, after the body is posed: `standing` = the pitched card (the pack rides his
## back at pack_h_m), else the top-down rig (the pack lies behind him).
func follow(f: BossFight, moves: TorqueMoves, standing: bool) -> void:
	_fight = f
	_moves = moves
	_standing = standing
	_frame += 1
	var at: Vector2 = f.body.pos * SimConst.PX_PER_M
	if f.now() != _tick:
		var steps: int = maxi(f.now() - _tick, 1)
		var mps: float = at.distance_to(_last) / SimConst.PX_PER_M / (SimClock.TICK_DT * steps)
		if _last != Vector2.INF and mps > GHOST_MPS:
			_trail.append(_last)
		elif not _trail.is_empty():
			_trail.remove_at(0)
		while _trail.size() > GHOSTS:
			_trail.remove_at(0)
		_last = at
		_tick = f.now()
	# over the card when his back is to the camera, under it when he faces it
	z_index = 1 if not standing or f.body.facing.y < 0.0 else -1
	if f.state == BossFight.State.DEFEATED:
		z_index = 3  # the blow-out is the fight's last word: over the wreck
	queue_redraw()


func _draw() -> void:
	if _fight == null:
		return
	var r: float = _fight.body.radius_m * SimConst.PX_PER_M
	var up: Vector2 = Vector2.ZERO
	if _standing and shoulders.is_finite():
		up = shoulders - _last
	for i: int in _trail.size():  # the ghosts: pale bodies along the way he came
		var k: float = float(i + 1) / float(_trail.size() + 1)
		var ghost: Vector2 = _trail[i] + up * 0.6
		draw_circle(ghost, r * (0.5 + 0.4 * k), Color(STEEL, 0.1 + 0.22 * k))
	if _fight.state == BossFight.State.DEFEATED:
		_dead = _fight.now() if _dead < 0 else _dead
		_blowout(_last, r, _fight.now() - _dead)
		return
	var heat: TorqueHeat = _moves.heat
	var glow: float = 1.0 if heat.state != TorqueHeat.State.COOL else heat.level
	var back: Vector2 = -_fight.body.facing
	var at: Vector2 = _last + up + back * r * (0.3 if _standing else 0.75)
	_pack(at, back, r * PACK_K, glow)
	_steam(at + (Vector2(0.0, -r * 0.7) if _standing else Vector2.ZERO), r, glow, _venting())
	if _fight.state == BossFight.State.TRANSITION or _moves.squaring_up(_fight):
		_burst(_last, r)
	if _moves.reeling() and _standing:
		_stars(_last + up + Vector2(0.0, -r * 1.5), r)
	var age: int = _fight.now() - _moves.ward.turn_tick
	if age < SPARK_TICKS:
		var arms: Vector2 = ViewMode.shared().lift_at(
			to_global(_last), _moves.tuning.pack_h_m * 0.7
		)
		_spark(_last + arms + _fight.body.facing * r * 0.9, r, age)


## The olive pack and its two stacks, glowing amber with the heat. Standing (the pitched card)
## it is a box on his shoulders with the stacks rising from it; straight down it lies behind him.
func _pack(at: Vector2, back: Vector2, r: float, glow: float) -> void:
	var olive: Color = OLIVE.lerp(AMBER, glow * 0.55)
	if _standing:
		var box: Rect2 = Rect2(at + Vector2(-r * 0.62, -r * 0.4), Vector2(r * 1.24, r * 0.8))
		draw_rect(box, olive)
		draw_rect(box, OLIVE_DARK, false, 1.5)
		for s: float in [-0.36, 0.36]:
			var stack: Rect2 = Rect2(
				at + Vector2(s * r - r * 0.16, -r * 1.0), Vector2(r * 0.32, r * 0.62)
			)
			draw_rect(stack, STEEL.lerp(AMBER, glow))
			draw_rect(stack, INK, false, 1.5)
		return
	var side: Vector2 = back.orthogonal()
	var lid: PackedVector2Array = PackedVector2Array()
	for c: Vector2 in [Vector2(-0.6, -1), Vector2(0.6, -1), Vector2(0.6, 1), Vector2(-0.6, 1)]:
		@warning_ignore("return_value_discarded")
		lid.append(at + back * c.x * r + side * c.y * r)
	draw_colored_polygon(lid, olive)
	draw_polyline(lid + PackedVector2Array([lid[0]]), OLIVE_DARK, 1.5)
	for s: float in [-0.55, 0.55]:
		var stack: Vector2 = at + side * s * r
		draw_circle(stack, r * 0.42, INK)
		draw_circle(stack, r * 0.28, STEEL.lerp(AMBER, glow))


## A round turned on his forearms: a short steel spark where it met them.
func _spark(at: Vector2, r: float, age: int) -> void:
	var k: float = 1.0 - float(age) / float(SPARK_TICKS)
	for i: int in 6:
		var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 6.0 + 0.4)
		draw_line(at + way * r * 0.2, at + way * r * (0.5 + 0.7 * (1.0 - k)), Color(SPARK, k), 2.0)
	draw_circle(at, r * 0.22 * k, Color(SPARK, k))


## Between phases the pack blows: a ring of steam off him across the lot, twice.
func _burst(at: Vector2, r: float) -> void:
	var k: float = fmod(float(_fight.t) / float(BURST_TICKS), 1.0)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 33:
		var a: float = TAU * float(i) / 32.0
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2(cos(a), sin(a)) * r * (1.0 + BURST_REACH * k))
	draw_polyline(pts, Color(STEAM, STEAM.a * (1.0 - k)), 5.0 * (1.0 - k) + 1.0)


## Rebuffed: three pale stars go round his head (he is open: the parry's reward, at a glance).
func _stars(at: Vector2, r: float) -> void:
	for i: int in 3:
		var a: float = float(_frame) * 0.12 + TAU * float(i) / 3.0
		var p: Vector2 = at + Vector2(cos(a) * r * 0.9, sin(a) * r * 0.3)
		draw_circle(p, r * 0.26, Color(INK, 0.85))
		draw_circle(p, r * 0.19, Color(SPARK, 0.95))


## Beaten, the pack blows out: rivets and sparks fly, three rings of steam run out across the
## lot, and a plume stands over the wreck until it thins (`age` ticks since he fell).
func _blowout(at: Vector2, r: float, age: int) -> void:
	if age > BLOWOUT_TICKS:
		return
	var k: float = float(age) / float(BLOWOUT_TICKS)
	for i: int in 3:
		var ring: float = k * 3.0 - float(i) * 0.35
		if ring > 0.0 and ring < 1.0:
			var pts: PackedVector2Array = PackedVector2Array()
			for j: int in 33:
				var a: float = TAU * float(j) / 32.0
				@warning_ignore("return_value_discarded")
				pts.append(at + Vector2(cos(a), sin(a)) * r * (1.0 + BURST_REACH * ring))
			draw_polyline(pts, Color(STEAM, STEAM.a * (1.0 - ring)), 6.0 * (1.0 - ring) + 1.0)
	for i: int in 10:
		var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 10.0 + 0.2)
		var fly: float = minf(k * 5.0, 1.0)
		var tip: Vector2 = at + way * r * (1.0 + 5.0 * fly) - Vector2(0.0, r * 2.0 * sin(PI * fly))
		draw_line(tip - way * r * 0.5, tip, Color(AMBER, 1.0 - fly), 3.0)
	for i: int in PUFFS + 3:
		var t: float = fmod(k * 2.0 + float(i) / float(PUFFS + 3), 1.0)
		var sway: float = sin(float(age) * 0.07 + float(i) * 1.9) * r * 0.8
		var puff: Vector2 = at + Vector2(sway, -r * (0.5 + 4.0 * t))
		draw_circle(puff, r * (0.4 + 1.0 * t), Color(STEAM, (1.0 - t) * (1.0 - k * k)))


func _venting() -> bool:
	return _moves.heat.state == TorqueHeat.State.VENT


## Steam off the stacks: puffs that drift up; a tall standing plume through the vent.
func _steam(at: Vector2, r: float, glow: float, venting: bool) -> void:
	if glow < 0.4:
		return
	var n: int = PUFFS if glow >= 1.0 else 3
	for i: int in n:
		var t: float = fmod(float(_frame) * 0.03 + float(i) / float(n), 1.0)
		var sway: float = sin(float(_frame) * 0.11 + float(i) * 1.9) * r * 0.5
		var rise: float = (3.2 if venting else 1.6) * r * t
		var size: float = r * (0.3 + (1.0 if venting else 0.55) * t)
		draw_circle(at + Vector2(sway, -rise), size, Color(STEAM, STEAM.a * (1.0 - t)))
