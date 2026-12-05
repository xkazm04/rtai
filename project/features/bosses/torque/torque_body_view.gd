class_name TorqueBodyView
extends BossView
## Torque in the arena (found by BossView.make at this path). A placeholder body from existing
## robot parts (the night's rule: fight first): the robot thug's cutout rig at torque.json
## view.size_k of Rivet's skeleton, so he stands under Rivet's height, with his olive cooling
## pack and its two stacks drawn on his back. The heat shows on his own body: the stacks glow
## amber and steam as it builds, the whole pack burns and trails steam while he is overheated,
## and a white plume stands over him through the vent. The dash and the hop leave ghosts of his
## body behind (his speed is the read). Render only (SIM-03): posed from the fight each frame.

const OLIVE: Color = Color("#6B7340")
const OLIVE_DARK: Color = Color("#3F4526")
const STEEL: Color = Color("#8E8B86")
const STEAM: Color = Color(0.95, 0.93, 0.88, 0.55)
const HIT_SHOVE: float = 26.0
const MAX_STEPS: int = 4
## A body moving faster than this leaves ghosts (m/s): the dash, the hop, the lunge, the kick.
const GHOST_MPS: float = 11.0
const GHOSTS: int = 5
const PUFFS: int = 7
## Which arm strikes per attack (BodyPlan.L / R); the others swap by tick.
const ARMS: Dictionary[StringName, int] = {&"jab": BodyPlan.L, &"cross": BodyPlan.R}

var _rig: CutRig = null
var _tick: int = -1
var _last: Vector2 = Vector2.ZERO
var _hurt_seen: int = 0
var _was: int = -1
var _trail: Array[Vector2] = []
var _frame: int = 0


func moves() -> TorqueMoves:
	return fight.moves as TorqueMoves


func _process(_delta: float) -> void:
	super._process(0.0)  # the base reads no delta (render only)
	if fight == null or moves() == null:
		return
	_frame += 1
	var at: Vector2 = Ink.px(fight.body.pos)
	if _rig == null:
		_rig = CutRig.new()
		add_child(_rig)
		_rig.setup(ThugPlan.build(moves().tuning.size_k), RigVariant.rivet())
		_rig.actor_id = fight.body.id
		_rig.position = at
		_rig.snap_facing(fight.body.facing.angle())
		_last = at
		_hurt_seen = fight.body.hurt_tick
	var steps: int = 0 if _tick < 0 else clampi(fight.now() - _tick, 0, MAX_STEPS)
	_tick = fight.now()
	if steps > 0:
		_pose(at, steps)
	_react()


func _pose(at: Vector2, steps: int) -> void:
	var vel: Vector2 = (at - _last) / (SimClock.TICK_DT * float(steps))
	if vel.length() > GHOST_MPS * Ink.PX_PER_M:
		_trail.append(_last)
	elif not _trail.is_empty():
		_trail.remove_at(0)
	while _trail.size() > GHOSTS:
		_trail.remove_at(0)
	_last = at
	_rig.position = at
	_rig.vel_in = vel
	_rig.face_to = fight.body.facing.angle()
	_rig.aim_at = at + fight.body.facing * 4.0 * Ink.PX_PER_M
	for _k: int in steps:
		_rig.drive(SimClock.TICK_DT)
	RigDetail.sync(_rig)


## A new hurt shoves the frame; each attack plays on the rig from its tell; a break or the vent
## bows him; death powers him down.
func _react() -> void:
	var b: Fighter = fight.body
	if b.hurt_tick > _hurt_seen and b.alive():
		_rig.hit(-b.facing, HIT_SHOVE)
	_hurt_seen = b.hurt_tick
	if fight.state == BossFight.State.WINDUP and _was != BossFight.State.WINDUP:
		var a: BossAttack = fight.attack
		var dt: float = SimClock.TICK_DT
		var arm: int = ARMS.get(a.id, fight.now() % 2)
		_rig.clips.strike(_rig, a.windup * dt, a.active * dt, a.recovery * dt, arm)
	_rig.clips.fleeing = fight.state == BossFight.State.WINDUP and fight.attack.tier == &"heavy"
	_was = fight.state
	var bowed: bool = fight.state == BossFight.State.DOWN or fight.dazed > 0
	_rig.c_tuck = move_toward(_rig.c_tuck, 1.0 if bowed else 0.0, 0.12)
	if fight.state == BossFight.State.DEFEATED and not _rig.clips.down:
		_rig.clips.down = true
		_rig.clips.die(false)


func _draw() -> void:
	if fight == null or moves() == null:
		return
	var r: float = fight.body.radius_m * Ink.PX_PER_M
	for i: int in _trail.size():  # the ghosts of a dash: pale discs along the way he came
		var k: float = float(i + 1) / float(_trail.size() + 1)
		draw_circle(_trail[i], r * (0.5 + 0.4 * k), Color(STEEL, 0.12 + 0.2 * k))
	var heat: TorqueHeat = moves().heat
	var at: Vector2 = Ink.px(fight.body.pos)
	var back: Vector2 = -fight.body.facing
	var hot: bool = heat.state != TorqueHeat.State.COOL
	var glow: float = 1.0 if hot else heat.level
	_pack(at + back * r * 0.75, back, r, glow)
	if fight.state != BossFight.State.DEFEATED:
		_steam(at + back * r * 0.9, r, glow, heat.state == TorqueHeat.State.VENT)


## The olive pack and its two stacks, glowing amber with the heat.
func _pack(at: Vector2, back: Vector2, r: float, glow: float) -> void:
	var side: Vector2 = back.orthogonal()
	var box: PackedVector2Array = PackedVector2Array()
	for c: Vector2 in [
		Vector2(-0.5, -0.7), Vector2(0.45, -0.7), Vector2(0.45, 0.7), Vector2(-0.5, 0.7)
	]:
		@warning_ignore("return_value_discarded")
		box.append(at + back * c.x * r + side * c.y * r)
	draw_colored_polygon(box, OLIVE.lerp(Ink.AMBER, glow * 0.5))
	draw_polyline(box + PackedVector2Array([box[0]]), OLIVE_DARK, 2.0)
	for s: float in [-0.42, 0.42]:
		var stack: Vector2 = at + back * r * 0.2 + side * s * r
		draw_circle(stack, r * 0.26, Ink.INK)
		draw_circle(stack, r * 0.17, STEEL.lerp(Ink.AMBER, glow))


## Steam off the stacks: a few puffs that drift back and up; a standing plume through the vent.
func _steam(at: Vector2, r: float, glow: float, venting: bool) -> void:
	if glow < 0.4:
		return
	var n: int = PUFFS if glow >= 1.0 else 3
	for i: int in n:
		var t: float = fmod(float(_frame) * 0.035 + float(i) / float(n), 1.0)
		var sway: float = sin(float(_frame) * 0.11 + float(i) * 1.9) * r * 0.5
		var rise: float = (2.6 if venting else 1.3) * r * t
		var p: Vector2 = at + Vector2(sway, -rise)
		var size: float = r * (0.3 + (0.9 if venting else 0.5) * t)
		draw_circle(p, size, Color(STEAM, STEAM.a * (1.0 - t)))
