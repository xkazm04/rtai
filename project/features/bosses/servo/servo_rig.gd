class_name ServoRig
extends Node2D
## Servo's cutout rig, top-down (docs/bosses/servo.md section 1): parts cut from the Codex part
## sheets (tools/art/servo_parts.py, art/ at ART_PPM), posed procedurally from the fight each tick.
## Layers, low to high: legs, arms, pads, pelvis, rack wings, torso, head. Motion: two legs
## planted on the floor that step (ServoLegs, ServoTread), the rotors carrying him when he is too
## fast for them (ServoHover); every tell leans back (anticipation) and the active window lunges
## (follow-through); the head tracks the aim and its visor glows vermilion only in a tell;
## the pads spin up for a dash and vent steam in the punish window; rack bays go dark while their
## drone is out; phase 3 loses a wing; a hit flashes the body and never touches the fight's state.

const ART_PPM: float = 96.0
const ART: String = "res://features/bosses/servo/art/%s.png"
const FLASH_TICKS: int = 5
## A docked drone: a cream body (metres square, ink rim) in each full rack cell (the wing art alone
## printed dark cells; the flying drone's sprite there was noise at 32 px/m). 0 = off.
const DOCKED_M: float = 0.34
## The docked drones on the art's bays (ServoBays: a hub and rotor rings over the art's printed
## quad drone, the sheet's bays); false = the it14 cream squares on the sim's cells.
const DOCKED_ON_BAYS: bool = true
## The hover pads, out from the centre and ahead of it: the sheet's top view hangs them in front
## of the wings' outer corners (render only; it8-it9: 2.6 out, 1.2 ahead, beside the wings).
const PAD_OUT_M: float = 2.35
const PAD_AHEAD_M: float = 2.0
## The legs' stance: how far each foot steps out past its hip, and the knee's outward bow
## (metres). The sheet's top view has two parallel legs under the torso (it13: 0.9 / 0.5, splayed).
const LEG_SPLAY_M: float = 0.25
const KNEE_OUT_M: float = 0.2
## The struts' width against their art: the sheet's chunky pad arms and legs (it19: 1.0).
const ARM_W_K: float = 1.6
const LEG_W_K: float = 1.3

## Pixels per metre of the canvas (32 in the dev view, Ink.PX_PER_M in the arena).
var px: float = 32.0
var fight: BossFight = null
var stance: BossStance = null
var rack: ServoRack = null
var tick: int = 0
var legs: ServoLegs = ServoLegs.new()
var hover: ServoHover = ServoHover.new()
var meter: ServoGaitMeter = ServoGaitMeter.new()
var slam: ServoSlam = ServoSlam.new()  # n45: drawn as far as he hits (--servo-slam-n45)
## The upper body's lift over the feet (canvas m; ServoArt.stand): now, and standing. ZERO in top.
var up: Vector2 = Vector2.ZERO
var up1: Vector2 = Vector2.ZERO
var _parts: ServoParts = ServoParts.new()  # n8: the view's parts, by art key
## This draw's body scale and tint.
var _k: float = 1.0
var _tint_now: Color = Color.WHITE
var _sim_tick: int = -1
var _spin: float = 0.0
var _seen_hurt: int = -1000000
var _flash: int = 0
var _pal: PaletteTokens = PaletteTokens.shared()
var _fall: ServoFall = ServoFall.new()
var _shift: ServoShift = ServoShift.new()
var _spine: ServoSpine = ServoSpine.new()
var _wings: ServoWings = ServoWings.new()
var _pad: ServoPad = ServoPad.new()
var _swing: ServoSwing = ServoSwing.new()  # n45: his blows travel (--servo-look-n45)


func _ready() -> void:
	_sync_art()


func _sync_art() -> void:  # n8: the view's parts, again on an art key change (combo's swap)
	if _parts.sync():
		_pad.tex = _parts.tex[ServoParts.PAD]
		_spine.cap = _parts.tex[&"cap"]  # n38: its own art (the head's visor read as a back face)
		_fall.drone_tex = _parts.tex[&"drone"]


## Called once per sim tick by the view: advances the gait and the pad spin, then redraws.
func pose(p_tick: int) -> void:
	tick = p_tick
	_sync_art()
	_fall.px = px
	_shift.px = px
	_spine.px = px
	_spine.gap_m = rack.spine_m()
	_shift.observe(fight)
	if fight.now() != _sim_tick:  # a held frame (hit-stop) moves nothing
		_sim_tick = fight.now()
		hover.step(fight, _sim_tick)
		_swing.step(fight)
		slam.step(fight)
		var faced: Vector2 = fight.body.facing.rotated(ServoSwing.flip(fight))
		var at: Vector2 = fight.body.pos + _swing.slip
		legs.step(at, faced, hover.level, _sim_tick)
		meter.step(at, fight.body.facing, legs, hover)
		if meter.ticks % ServoGaitMeter.LOG_TICKS == 0 or _down() == 0:
			Log.info("bosses", meter.line(legs, hover))
	if fight.body.hurt_tick != _seen_hurt:
		_seen_hurt = fight.body.hurt_tick
		_flash = FLASH_TICKS
		hover.kick(fight)
	_flash = maxi(_flash - 1, 0)
	if _low() >= 0:
		_pad.rate = ServoFall.spin(_low())
	else:
		var rev: bool = fight.state == BossFight.State.TRANSITION or _stage(&"active", true)
		_pad.rate = 0.9 if rev or _stage(&"windup", true) or hover.level > 0.2 else 0.15
	_spin += _pad.rate
	queue_redraw()


## Sim ticks since he went down, or -1 while he stands.
func _down() -> int:
	var m: ServoMoves = fight.moves as ServoMoves
	if m == null or m.defeated_at < 0:
		return -1
	return maxi(fight.now() - m.defeated_at, 0)


## Ticks on the collapse's curves: the defeat, or a stance break (ServoKneel); -1 = standing.
func _low() -> int:
	return _down() if _down() >= 0 else ServoKneel.ticks(fight)


func _draw() -> void:
	var fwd: Vector2 = ServoKneel.topple(fight, _swing.facing(fight).rotated(slam.turn(fight)))
	fwd = ServoRecoil.facing(fight, fwd)  # n39 r2: the counter-strike spins him
	var dt: int = _down()
	var low: int = _low()
	if low < 0:
		fwd = fwd.rotated(ServoHover.ROCK_RAD * legs.rock())
	var o: Vector2 = (
		fight.body.pos + _swing.slip + fwd * (_lean() if low < 0 else ServoFall.slump_m(low))
	)
	o += hover.lean if dt < 0 else Vector2.ZERO  # n37: a hit rocks him while he kneels too
	o += BossRecoilPose.shove_m(fight, stance)  # n39 r2: thrown back off the guard
	_k = 1.0 + ServoHover.TOP_SCALE_K * hover.level if low < 0 else ServoFall.scale_k(low)
	_k *= ServoShift.lift_k(fight) * ServoRecoil.scale_k(fight)
	_tint_now = ServoKneel.tint(fight, _tint()) if dt < 0 else ServoFall.tint(dt)
	var hk: float = hover.height_k(fight, fight.now()) if low < 0 else ServoFall.stand_k(low)
	hk -= ServoHover.THUD_K * legs.thud(fight.now(), ServoHover.THUD_TICKS) if low < 0 else 0.0
	hk -= ServoSlam.press_k(fight) if low < 0 else 0.0
	up1 = ServoArt.stand(self, o, fwd, px, hk, hover.level if low < 0 else 0.0)
	up = up1 * hk
	ServoTread.draw(self, legs, o, fwd, _tint_now)
	_pads(o, fwd, low)
	_upper(o + up, fwd, dt, low)  # the upper body stands over the feet


## The pad arms and pads, and under each pad what its rotor blows over the floor.
func _pads(o: Vector2, fwd: Vector2, low: int) -> void:
	var side: Vector2 = fwd.orthogonal()
	var pad_w: float = PAD_OUT_M - (ServoFall.pad_in_m(low) if low >= 0 else 0.0)
	var high: float = ServoStrike.lift(fight)
	var pad_k: float = _k * (ServoFall.pad_k(low) if low >= 0 else 1.0) * (1.0 + 0.2 * high)
	_pad.px = px
	_pad.spin = _spin
	_pad.tint = _tint_now
	for s: float in [-1.0, 1.0]:
		var pad_at: Vector2 = o + ServoStrike.pad(fight, s * pad_w, fwd, side)
		if _swing.side_of(fight) == s and low < 0:
			pad_at = _swing.pad(fight, s, o, fwd)
		pad_at += ServoRecoil.pad(fight, stance, s, fwd)
		hover.draw_wash(self, pad_at, px, fight, s)
		slam.scrape(fight, pad_at, s)
		var pad: Vector2 = pad_at + pad_up() + up1 / ServoArt.STAND_M * high
		_pad.read(fight, s)
		strut(&"arm", o + up + side * s * 0.9 + fwd * 0.2, pad, _tint_now, ARM_W_K)
		_pad.draw(self, pad, fwd.angle() - PI / 2, s, pad_k)
		if _stage(&"recovery", false) or ServoBreath.of(fight):
			_pad.steam(self, pad, tick)


## How high over the floor a pad hangs at rest (canvas m), less as it hits the floor (ServoSlam).
func pad_up() -> Vector2:
	return up * 0.5 * ServoSlam.hang_k(fight)


func _upper(o: Vector2, fwd: Vector2, dt: int, low: int) -> void:
	var k: float = _k
	var tint: Color = _tint_now
	_part(&"pelvis", o + fwd * 0.5, fwd.angle() - PI / 2, k, tint)
	_wings.px = px
	_wings.rack = rack
	_wings.parts = _parts
	_wings.fight = fight
	_wings.stance = stance
	_wings.k = k
	_wings.tint = tint
	_wings.draw(self, o, fwd)
	_spine.draw(self, o, fwd, k, tint)
	_shift.draw(self, fight, rack)
	if dt >= 0:
		_fall.spill(self, rack, dt, _wings.points(o, fwd))
		_fall.crashes(self, (fight.moves as ServoMoves).crashes, dt)
	_part(&"torso", o + fwd * 0.3, fwd.angle() - PI / 2, k, tint)
	var ahead: bool = _stage(&"windup", false) and ServoSwing.flip(fight) == 0.0
	var head_rot: float = (fight.aim if ahead else fwd).angle() - PI / 2
	if low >= 0:
		head_rot += ServoFall.head_droop(low)
	var head_m: float = (1.2 if low < 0 else 1.0) + ServoRecoil.head_m(fight, stance)
	_part(&"head", o + fwd * head_m, head_rot, k, tint)
	_visor(o + fwd * (head_m if low < 0 else 1.2), head_rot)
	if dt >= 0:
		_fall.smoke(self, rack, dt)


func _part(n: StringName, at: Vector2, rot: float, k: float, tint: Color) -> void:
	var t: Texture2D = _parts.tex[n]
	draw_set_transform(at * px, rot, Vector2(k, k) * px / ART_PPM)
	draw_texture(t, -t.get_size() * 0.5, tint)
	draw_set_transform(Vector2.ZERO)


## A strut part (art long axis down the page) stretched from a to b.
func strut(n: StringName, a: Vector2, b: Vector2, tint: Color, wk: float) -> void:
	var t: Texture2D = _parts.tex[n]
	var len_px: float = a.distance_to(b) * px
	var w: float = px / ART_PPM * wk
	draw_set_transform(
		(a + b) * 0.5 * px, (b - a).angle() - PI / 2, Vector2(w, len_px / t.get_height())
	)
	draw_texture(t, -t.get_size() * 0.5, tint)
	draw_set_transform(Vector2.ZERO)


func _visor(at: Vector2, rot: float) -> void:
	if _down() >= 0:  # the defeat: the visor stutters and dies (ServoFall.visor)
		_fall.visor(self, at, rot, _down())
		return
	if not _stage(&"windup", false):
		return
	var w: float = 6.0 if ServoTrack.locked(fight) else 3.0
	var dir: Vector2 = Vector2.from_angle(rot + PI / 2)
	var c: Vector2 = (at + dir * 0.32) * px
	var half: Vector2 = dir.orthogonal() * 0.25 * px
	draw_line(c - half, c + half, _pal.color(&"vermilion"), w)


## Anticipation and follow-through along the facing, metres.
func _lean() -> float:
	if fight.attack == null:
		return 0.0
	var a: BossAttack = fight.attack
	if fight.state == BossFight.State.WINDUP:
		var told: float = ServoStrike.lean(fight, minf(float(fight.t) / maxi(a.windup, 1), 1.0))
		var on: float = maxf(ServoStrike.hit_k(fight), ServoSwing.flip(fight) / PI)
		# n45: turning over Rivet he leans back all the way.
		return lerpf(told, ServoSlam.lunge_m(fight), on)
	if fight.state == BossFight.State.ACTIVE:
		return ServoSlam.lunge_m(fight)
	if fight.state == BossFight.State.RECOVER:
		var left: float = maxf(1.0 - float(fight.t) / maxi(a.recovery, 1), 0.0)
		return ServoSlam.lunge_m(fight) * left
	return 0.0


func _tint() -> Color:
	if fight.state == BossFight.State.DEFEATED:
		return Color(0.7, 0.7, 0.7)
	if _flash > 0:
		return Color(1.6, 1.5, 1.4)
	return Color.WHITE


## In `stage` of the current attack (windup: any tell; active: a dash, or any if `any`; recovery:
## inside the punish window).
func _stage(stage: StringName, any: bool) -> bool:
	if fight.attack == null:
		return false
	var dash: bool = any or String(fight.attack.id).begins_with("rotor_dash")
	match stage:
		&"windup":
			return fight.state == BossFight.State.WINDUP
		&"active":
			return fight.state == BossFight.State.ACTIVE and dash
		&"recovery":
			return fight.state == BossFight.State.RECOVER and fight.t <= fight.attack.punish
	return false
