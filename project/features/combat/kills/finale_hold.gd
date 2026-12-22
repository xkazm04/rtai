class_name FinaleHold
extends RefCounted
## n43 claw: the victim's side of a finisher that takes hold. While Rivet holds (ClawHold) the
## body hangs by the neck from his drawn claw; let go, it flies its arc, lands and folds on the
## pavement as every finale does. Pixels of the actor layer; no authority over anything.

## Bodies too big or bolted down: they keep their own finale.
const TOO_BIG: Array[StringName] = [&"sentry_turret", &"war_machine"]
const REACH_M: float = 2.8
const SHORT_M: float = 0.9
const MIN_M: float = 1.2
const RING_M: float = 3.6
const FAN: float = 0.35  # cos of the widest throw off his facing
const WHIP: int = 3  # the throw's first ticks: the body still rides the claw, over and down
const FLIGHT: int = 14
const SETTLE: int = 10
const CLAW_PX: float = 26.0

var hold: ClawHold
var rig: CutRig
var end: Vector2
var landed: int = -1
var machine: bool = false
var _neck: Vector2 = Vector2(0.0, -34.0)
var _middle: Vector2 = Vector2(0.0, -24.0)
var _ground: Vector2
var _side: float
var _from: Vector2
var _over: Vector2
var _let_go: int = 0
var _from_turn: float
var _grip: Vector2
var _fingers: Polygon2D


## A hold for the finisher that just killed `h`, or null when this kill is not one to hold.
static func make(h: Fighter, e: KillEvent, host: ArenaRigs, stage: ArenaStage) -> FinaleHold:
	var melee: PlayerMelee = stage.pilot.melee
	if melee.finish == null or melee.finish.victim() != h or e.weapon != &"claw":
		return null
	if melee.last_land_tick != stage.arena.tick or TOO_BIG.has(h.archetype):
		return null
	if not LaunchArgs.on("--claw-n43") or ViewMode.shared().art != "p70":
		return null
	var arena: CombatArena = stage.arena
	var rivet: CutRig = host.rigs.rig_for(arena.rivet.id)
	if rivet == null or rivet.head_card == null:
		return null
	var f: FinaleHold = FinaleHold.new()
	var to: Vector2 = target(arena, h)
	f.rig = rivet
	f.machine = FinaleCue.MACHINES.has(h.archetype)
	f.hold = ClawHold.begin(rivet, arena, melee, arena.rivet.pos.direction_to(to))
	f._ground = h.pos * SimConst.PX_PER_M
	f.end = (to - h.pos) * SimConst.PX_PER_M
	f._side = 1.0 if to.x >= arena.rivet.pos.x else -1.0
	return f


## Where the body comes down (m): short of the nearest other enemy in the throw's fan (the ring
## already took stance from him), else straight on; never through a wall.
static func target(arena: CombatArena, h: Fighter) -> Vector2:
	var line: Vector2 = arena.rivet.facing
	var best: float = RING_M
	var run: float = REACH_M
	for f: Fighter in arena.hostiles:
		var gap: float = h.pos.distance_to(f.pos)
		if f == h or not f.alive() or gap >= best or gap < MIN_M:
			continue
		if h.pos.direction_to(f.pos).dot(arena.rivet.facing) < FAN:
			continue
		best = gap
		line = h.pos.direction_to(f.pos)
		run = maxf(gap - SHORT_M, MIN_M * 0.6)
	while run > 0.3 and arena.walls != null and arena.walls.blocks(h.pos, h.pos + line * run):
		run -= 0.4
	return h.pos + line * maxf(run, 0.0)


## The body's own grip points, once its last drawing is known. It hangs from where that drawing
## stood (a stagger shoves it, a winch's card has its origin higher). No body: no hold to mime.
func bind(body: FinaleBody) -> void:
	if body == null:
		rig.remove_meta(ClawHold.META)
		return
	_ground = body.ground
	if body._reg != null:
		_middle = body._reg._standing
		_neck = _middle * Vector2(1.0, 1.12)


func sample(m: FinaleMotion, cue: FinaleCue, age: int) -> FinaleMotion:
	m.heading = cue.facing.angle()
	if age >= FinaleMotion.SPAN:
		m.shift = end
		m.fold = 1.0
		return m
	if hold.released < 0:
		_carry(m, age)
	else:
		_fly(m, age - hold.released)
	return m


func _carry(m: FinaleMotion, age: int) -> void:
	var card: Sprite2D = rig.head_card
	if RivetClawSheet.shows(card, RivetClawSheet.GRAB):
		_grip = RivetClawSheet.grip(card) - _ground
	var over: float = smoothstep(ClawHold.OVER_AT - 2.0, ClawHold.OVER_AT + 2.0, float(age))
	var hang: float = smoothstep(ClawHold.HOIST_AT - 1.0, ClawHold.HOIST_AT + 3.0, float(age))
	m.turn = -_side * (hang * 0.2 + over * 1.25)
	var hang_at: Vector2 = _grip - (_neck.rotated(m.turn))
	var lie_at: Vector2 = _grip - (_middle.rotated(m.turn))
	m.shift = hang_at.lerp(lie_at, over) * smoothstep(-2.0, 1.0, float(age))
	m.lift = maxf(0.0, rig.global_position.y - _ground.y - m.shift.y)
	_from = m.shift
	_over = m.shift
	_from_turn = m.turn


## The whip: from overhead to the drawn claw of the throw, which opens on its last tick.
func _whip(m: FinaleMotion, t: int) -> bool:
	var card: Sprite2D = rig.head_card
	if t >= WHIP or not RivetClawSheet.shows(card, RivetClawSheet.GRAB):
		return false
	var u: float = (t + 1) / float(WHIP)
	var claw: Vector2 = RivetClawSheet.grip(card) - _ground
	m.turn = _from_turn * (1.0 - u * 0.4)
	m.shift = _over.lerp(claw - _middle.rotated(m.turn), u * u)
	m.shift.y -= sin(u * PI) * 10.0
	m.lift = maxf(0.0, rig.global_position.y - _ground.y - m.shift.y)
	_from = m.shift
	_let_go = t + 1
	return true


func _fly(m: FinaleMotion, t: int) -> void:
	if _whip(m, t):
		return
	var u: float = clampf((t - _let_go) / float(FLIGHT - _let_go), 0.0, 1.0)
	var rest: float = clampf((t - FLIGHT) / float(SETTLE), 0.0, 1.0)
	var gone: float = 1.0 - pow(1.0 - u, 1.7)  # fastest off the claw
	m.shift = _from.lerp(end, gone * 0.88 + 0.12 * smoothstep(0.0, 1.0, rest))
	m.lift = sin(u * PI) * 12.0
	m.shift.y -= m.lift
	m.turn = _from_turn * 0.6 - _side * u * 1.1
	if t >= FLIGHT:
		if landed < 0:
			_thud(m.shift)
		landed = hold.released + FLIGHT
		m.landed = landed
		m.turn = 0.0
		m.fold = lerpf(0.72, 1.0, rest)


## The body meets the pavement: its own dull thud, where it lands (the kill's sounds are over).
func _thud(shift: Vector2) -> void:
	if not hold.arena.has_meta(ImpactSound.KEY):
		return
	var play: Callable = hold.arena.get_meta(ImpactSound.KEY)
	if play.is_valid():
		var at: Vector2 = (_ground + shift) / SimConst.PX_PER_M
		play.call(&"impact_wreck_thud" if machine else &"body_fall", at, hold.arena.tick)


## The claw again over the neck it holds, and the body over Rivet unless he faces up the screen.
func layer(body: FinaleBody) -> void:
	var card: Sprite2D = rig.head_card
	var held: bool = hold.released < 0 and RivetClawSheet.shows(card, RivetClawSheet.GRAB)
	var flying: bool = landed < 0
	body.z_as_relative = not flying
	body.z_index = 0
	if flying:
		body.z_index = _z_of(card) + (-1 if hold.octant() in [5, 6, 7] and held else 1)
	if _fingers == null:
		_fingers = Polygon2D.new()
		_fingers.z_as_relative = false
		body.add_sibling(_fingers)
	_fingers.visible = held
	if held:
		_overlay(card)


func _overlay(card: Sprite2D) -> void:
	var cell: Vector2 = card.texture.get_size() / Vector2(card.hframes, card.vframes)
	var fist: Vector2 = RivetClawSheet.fist_px(card.frame_coords)
	var ring: PackedVector2Array = PackedVector2Array()
	var texels: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		var p: Vector2 = fist + Vector2.from_angle(TAU * i / 20.0) * CLAW_PX
		p = p.clamp(Vector2.ZERO, cell)
		@warning_ignore_start("return_value_discarded")
		texels.append(p + Vector2(card.frame_coords) * cell)
		ring.append(card.offset + (Vector2(cell.x - p.x, p.y) if card.flip_h else p))
		@warning_ignore_restore("return_value_discarded")
	_fingers.texture = card.texture
	_fingers.polygon = ring
	_fingers.uv = texels
	_fingers.global_transform = card.global_transform
	_fingers.z_index = _z_of(card) + 2
	_fingers.self_modulate = card.self_modulate


## A thrown body bleeds where it comes down, not where it was seized.
func bleed(body: FinaleBody, ground: KillGround, ppm: float) -> void:
	ground.visible = landed >= 0
	ground.position = body.ground + end - ground.mark.at * ppm


static func _z_of(item: CanvasItem) -> int:
	var z: int = 0
	var at: CanvasItem = item
	while at != null:
		z += at.z_index
		if not at.z_as_relative:
			break
		at = at.get_parent() as CanvasItem
	return z
