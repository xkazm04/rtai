class_name TorqueStateFx
extends Node2D
## The states of Torque's body that a player must read at a glance (render only, the cast's px),
## drawn over him: the steam ring of the opening beat and of a phase change, the stars round his
## head while a parry has left him open, the steel spark of a round turned on his forearms, and
## the blow-out of the pack when he is beaten. Steam and stars are pale; only fired rivets are
## amber.

const AMBER: Color = Color("#edab42")
const INK: Color = Color("#17131B")
const STEAM: Color = Color(0.95, 0.93, 0.88, 0.6)
## A turned round's spark: pale steel (not amber: nothing burns), this many ticks.
const SPARK: Color = Color(0.96, 0.95, 0.9)
const SPARK_TICKS: int = 7
## The steam ring: its period (ticks) and how far it runs (body radii).
const BURST_TICKS: int = 36
const BURST_REACH: float = 7.0
## The blow-out when he is beaten lasts this long (ticks).
const BLOWOUT_TICKS: int = 150
const PUFFS: int = 10
## The pack sits this share of the way up his shoulder line.
const PACK_UP: float = 0.85

var _fight: BossFight = null
var _moves: TorqueMoves = null
## His shoulder line above his ground point (px); zero without a card.
var _up: Vector2 = Vector2.ZERO
var _frame: int = 0
var _dead: int = -1
var _zones: bool = true


func _ready() -> void:
	_zones = BossTellView.zones_shown()


## Once per frame, after the body is posed.
func follow(f: BossFight, moves: TorqueMoves, up: Vector2) -> void:
	_fight = f
	_moves = moves
	_up = up
	_frame += 1
	queue_redraw()


func _draw() -> void:
	if _fight == null:
		return
	var at: Vector2 = _fight.body.pos * SimConst.PX_PER_M
	var r: float = _fight.body.radius_m * SimConst.PX_PER_M
	if _fight.state == BossFight.State.DEFEATED:
		_dead = _fight.now() if _dead < 0 else _dead
		_blowout(at, r, _fight.now() - _dead)
		return
	if _zones and (_fight.state == BossFight.State.TRANSITION or _moves.squaring_up(_fight)):
		_burst(at, r)
	if _moves.reeling():
		_stars(at + _up + Vector2(0.0, -r * 1.5), r)
	var age: int = _fight.now() - _moves.ward.turn_tick
	if age < SPARK_TICKS:
		_spark(at + _up * 0.6 + _fight.body.facing * r * 0.9, r, age)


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
## lot, and a plume stands over the wreck until it thins (`age` ticks since he fell). The rings run
## from his ground point; the rivets and the plume leave the pack (his shoulder line: lying on his
## side after TorqueTopple, it lies beside him).
func _blowout(at: Vector2, r: float, age: int) -> void:
	if age > BLOWOUT_TICKS:
		return
	var pack: Vector2 = at + _up * PACK_UP
	var k: float = float(age) / float(BLOWOUT_TICKS)
	for i: int in 3:
		var ring: float = k * 3.0 - float(i) * 0.35
		if _zones and ring > 0.0 and ring < 1.0:
			var pts: PackedVector2Array = PackedVector2Array()
			for j: int in 33:
				var a: float = TAU * float(j) / 32.0
				@warning_ignore("return_value_discarded")
				pts.append(at + Vector2(cos(a), sin(a)) * r * (1.0 + BURST_REACH * ring))
			draw_polyline(pts, Color(STEAM, STEAM.a * (1.0 - ring)), 6.0 * (1.0 - ring) + 1.0)
	for i: int in 10:
		var way: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 10.0 + 0.2)
		var fly: float = minf(k * 5.0, 1.0)
		var tip: Vector2 = (
			pack + way * r * (1.0 + 5.0 * fly) - Vector2(0.0, r * 2.0 * sin(PI * fly))
		)
		draw_line(tip - way * r * 0.5, tip, Color(AMBER, 1.0 - fly), 3.0)
	for i: int in PUFFS:
		var t: float = fmod(k * 2.0 + float(i) / float(PUFFS), 1.0)
		var sway: float = sin(float(age) * 0.07 + float(i) * 1.9) * r * 0.8
		var puff: Vector2 = pack + Vector2(sway, -r * (0.5 + 4.0 * t))
		draw_circle(puff, r * (0.4 + 1.0 * t), Color(STEAM, (1.0 - t) * (1.0 - k * k)))
