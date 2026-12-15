class_name RivetPlant
extends RefCounted
## Move only the printed grid inside its card. The rig, collar overlay, guard's
## ground point and distance phase stay in their ordinary coordinate systems.

const FLAG: String = "--rivet-n41"
const META: StringName = &"rivet_plant"
const LIMIT_PX: float = 4.0
const LEAN: float = 0.075
const KEEP: float = 0.73

var _last: float = -1.0
var _carry: float = 0.0


static func apply(rig: CutRig, card: Sprite2D) -> void:
	if not RivetWalk.is_grid(card) or card.hframes != 8 or not LaunchArgs.on(FLAG):
		return
	var path: String = card.get_meta(RivetFrames.ON, "")
	if path.get_file() not in [RivetWalk.STRIP, RivetWalk.RUN]:
		return
	var cell: Vector2 = card.texture.get_size() / 8.0
	card.offset = Vector2(-cell.x * 0.5, RivetStrips.foot_px(path) - cell.y)
	if MotionPolicy.reduced() or rig.dead or rig.gun_out:
		return
	if not rig.has_meta(META):
		rig.set_meta(META, RivetPlant.new())
	var plant: RivetPlant = rig.get_meta(META)
	var row: int = card.frame_coords.y
	var angle: float = plant.lean(rig.t_alive, rig.vel_in.x)
	if row not in [1, 2, 5, 6]:
		return
	var ph: float = rig.get_meta(RivetWalk.META_PH, 0.0)
	var running: bool = RivetWalk.is_run(path)
	var art: String = ViewMode.shared().art
	var scale_px: float = card.global_scale.x * RivetWalk.RES
	var lengths: Vector2 = RivetWalk._bare_cycles(card, art, rig, scale_px)
	var cycle: float = lengths.x if ph < 0.5 else lengths.y
	var sign_k: float = RivetStride.direction(rig, RivetFrames.oct_of(rig))
	var shift: Vector2 = offset(ph, running, cycle, rig.vel_in.normalized() * sign_k)
	# Counter the sideways travel at the collar with one rigid pivot at the boots.
	card.global_rotation += angle - shift.x / maxf(scale_px * RivetFrames.FIG_PX, 1.0)
	card.offset += shift.rotated(-card.global_rotation) / card.global_scale


## Centre each contact on its original placement. Through a held drawing the
## sole cancels the mover's travel up to the cap. Flight has no contact.
static func offset(phase: float, running: bool, cycle: float, dir: Vector2) -> Vector2:
	var frame: float = phase * 8.0
	if running and floori(frame) % 4 == 3:
		return Vector2.ZERO
	return (dir * (0.5 - fposmod(frame, 1.0)) * cycle / 8.0).limit_length(LIMIT_PX)


## Velocity memory lets the claw carry on into the turn. Same-time reposes
## cannot wind it up. A new or recycled rig starts settled.
func lean(now: float, speed: float) -> float:
	var ticks: int = roundi((now - _last) / SimClock.TICK_DT)
	if _last < 0.0 or ticks < 0 or ticks > 6:
		_carry = speed
	elif ticks > 0:
		_carry = lerpf(speed, _carry, pow(KEEP, ticks))
	_last = now
	return clampf((_carry - speed) / (CharacterRigs.PX_PER_M * 8.0), -1.0, 1.0) * LEAN
