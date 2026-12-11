class_name KingMoves
extends BossMoves
## King's own movement (docs/bosses/king.md). Phase 1, the procession: the throne-car keeps its
## distance down the boulevard (keep_m 12) so its ram has room. Phase 2 (the court): the car has
## stalled and King rules from it. Phase 3 (on foot): he closes in (keep_m 3.5) so the slam reaches.

const CAR_KEEP_M: float = 12.0
const FOOT_KEEP_M: float = 3.5
const STALLED_KEEP_M: float = 1000.0  # phase 2, the court: King rules from the stalled car
## The throne-car's hit radius (its 6.6 x 2.5 m body, round enough for a first pass).
const CAR_RADIUS_M: float = 2.0
## Phase 3: King steps down off the car's right side this far; the car stays where it stalled.
const STEP_DOWN_M: float = 2.4
## Phase 3: the stalled wreck is cover (true: it pushes bodies out and stops shots both ways, as
## the arena's cover; false: paint only, an owner call). Three boxes along the car's length.
const WRECK_SOLID: bool = true
const WRECK_BOX_M: float = 2.3
const WRECK_STEP_M: float = 2.15

## Where the stalled car rests from phase 3 on (KingBodyView draws the wreck there).
var car_at: Vector2 = Vector2.INF
var car_facing: Vector2 = Vector2.RIGHT
## The way the car points once it stalls (the court): it no longer turns, only its cannon does.
var stall_facing: Vector2 = Vector2.INF
## The phase King is on foot from: 2, or the court (1) once the duel is armed (king.json).
var foot_phase: int = 2
## --boss-brain: King's duel numbers (KingDuel); null = today's fight.
var duel: KingDuel = null
var stride: KingStride = KingStride.new()  # n37: his velocity on foot (mass); inert until armed
var drive: KingCarDrive = KingCarDrive.new()  # n37: the car drives on its own heading
var wits: KingWits = KingWits.new()  # n37: rhythm, memory, per-phase reactions; inert until armed
var steps: KingSteps = KingSteps.new()  # n37: the sidestep and the cut-off
var detour: KingDetour = KingDetour.new()  # n37: he walks round his stalled car
var _spin_from: Vector2 = Vector2.RIGHT


func _init() -> void:
	keep_m = CAR_KEEP_M


## Under --boss-brain the duel is armed here (BossHook binds before the fight starts).
func bind(f: BossFight, _rng: RngRegistry) -> void:
	if LaunchArgs.on(BossBrain.FLAG):
		arm(f, KingDuel.shipped())


## Arms the duel on `f`: its spec and body are retuned, the court becomes the step-down.
func arm(f: BossFight, d: KingDuel) -> void:
	duel = d
	foot_phase = d.apply(f)
	stride = KingStride.new(d.stride)
	drive = KingCarDrive.new(d.car, d.turn)
	wits = KingWits.new(d)
	steps = KingSteps.new(d.steps)
	drive.heading = f.body.facing


func phase_entered(f: BossFight, phase: int) -> void:
	keep_m = [CAR_KEEP_M, STALLED_KEEP_M, FOOT_KEEP_M][mini(phase, 2)]
	if duel != null:
		duel.enter(f, phase)
		var row: Dictionary = duel.phases.get(f.spec.phases[phase].id, {})
		wits.enter(f, row)
	f.body.radius_m = CAR_RADIUS_M if phase < foot_phase else f.spec.radius_m
	if duel != null:  # n37: a heavy body is not batted about by a blade
		f.body.shove_k = duel.shove_car if phase < foot_phase else duel.shove_foot
	if phase == 1 and stall_facing == Vector2.INF:
		stall_facing = drive.heading if drive.on() else f.body.facing
	if phase >= foot_phase and car_at == Vector2.INF:
		car_at = f.body.pos
		car_facing = stall_facing if stall_facing != Vector2.INF else f.body.facing
		f.body.pos += step_down(car_facing)


## The wreck's solid boxes from phase 3 on (BossHook keeps them in the stage's walls).
func solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not WRECK_SOLID or car_at == Vector2.INF:
		return out
	var half: Vector2 = Vector2.ONE * WRECK_BOX_M * 0.5
	for k: int in [-1, 0, 1]:
		out.append(Rect2(car_at + car_facing * WRECK_STEP_M * k - half, half * 2.0))
	return out


## The step-down offset from the car's centre (the throne's right-hand side).
static func step_down(facing: Vector2) -> Vector2:
	return facing.orthogonal() * STEP_DOWN_M + facing * KingRigs.THRONE_M


## --boss-brain. Armed (the duel): the car hunts with the mover's dash but turns like a car, and
## on foot the dash and strafe run. Not armed: the car moves as before, the brain only on foot.
func brain_step(f: BossFight, brain: BossBrain) -> void:
	if car_at != Vector2.INF and steps.step(f, brain, stride):
		brain.mover.hold = true  # mid-step: no blow
	elif car_at != Vector2.INF and wits.idle(f, brain, stride):
		brain.mover.hold = false  # a breath: he circles, and still answers an opening
	elif car_at != Vector2.INF:
		var before: Vector2 = f.body.pos
		var rel: Vector2 = detour.lend(brain.seen, before, car_at, car_facing, f.body.radius_m)
		super.brain_step(f, brain)
		brain.seen.rel = rel
		var keep: float = BossAttack.opt(f.spec.brain, "keep_m", keep_m)
		f.body.pos = stride.carry(before, f.body.pos, brain.seen.dist - keep)
		brain.mover.hold = stride.vel.length() > KingStride.RUN_MPS  # no blow out of a full run
	elif duel == null:
		idle_step(f, f.body.pos + brain.seen.rel)
	elif drive.on():
		_drive(f, brain)
	else:
		var was: Vector2 = f.body.facing
		super.brain_step(f, brain)
		if not brain.mover.lunging():  # a dash points the nose; else the car turns at its rate
			var to: float = was.angle_to(f.body.facing)
			f.body.facing = was.rotated(clampf(to, -duel.turn, duel.turn))


## n37: the mover says how fast it wants to go (the walk, the burst); the car does the going.
func _drive(f: BossFight, brain: BossBrain) -> void:
	var before: Vector2 = f.body.pos
	super.brain_step(f, brain)
	var want: float = f.body.pos.distance_to(before) / SimClock.TICK_DT
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else drive.heading
	var keep: float = BossAttack.opt(f.spec.brain, "keep_m", keep_m)
	f.body.pos = drive.drive(before, to, want, read.dist - keep)
	f.body.facing = drive.heading
	brain.mover.hold = absf(drive.speed) > KingCarDrive.TELL_MPS  # it brakes before it fires


## The spin row whips the car through one full turn over its active window. (A hail waiting out
## a roll is the fight's own rule now: BossFight.step holds any blow met by i-frames.)
func active_step(f: BossFight, target: Vector2, target_r: float) -> bool:
	if duel != null and f.attack.id == duel.spin:
		if f.t <= 1:  # n37: it whips round from where it points, not from a snap onto the aim
			_spin_from = drive.heading if drive.on() else f.aim
		f.body.facing = _spin_from.rotated(TAU * float(f.t) / float(maxi(f.attack.active, 1)))
		drive.heading = f.body.facing
	var from: Vector2 = f.body.pos
	var struck: bool = super.active_step(f, target, target_r)
	if f.attack.shape == BossAttack.Shape.CHARGE:
		var mps: float = f.body.pos.distance_to(from) / SimClock.TICK_DT
		if car_at != Vector2.INF:
			stride.vel = f.aim * mps  # the charge's speed carries on into the stumble
		elif mps > 0.0:
			drive.rammed(f.aim, mps, f.attack.id == duel.shunt if duel != null else false)
		else:
			drive.halt()  # the lane's end, or the boulevard's edge
	return struck


## n37: off the walk (a tell, a blow, a recovery) he sheds his speed; while a tell's aim still
## tracks, the last of it is a planting step (a locked tell's zone never moves: the d8 rule), and
## his charge ends in a stumble past the lane's end instead of a dead stop.
func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	var a: BossAttack = f.attack
	wits.watch(f)
	if f.state != BossFight.State.IDLE and a != null:
		var charged: bool = a.shape == BossAttack.Shape.CHARGE
		var skid: bool = charged and f.state == BossFight.State.RECOVER
		if car_at == Vector2.INF:
			_car_tick(f, charged, skid)
		elif skid:
			f.body.pos += stride.coast(true, INF) / KingStride.STUMBLE_K
		else:
			var planting: bool = f.state == BossFight.State.WINDUP and not f.locked
			f.body.pos += stride.coast(planting and a.leap_m <= 0.0)
	return super.tick(f, target, target_r)


## n37, the car through a blow: it rolls to a stop (hard: under a metre from TELL_MPS), a ram's
## tell turns the nose onto its lane, and the ram ends in a skid past the lane's end.
func _car_tick(f: BossFight, charged: bool, skid: bool) -> void:
	if not drive.on() or f.phase >= foot_phase:
		return
	if skid or f.state != BossFight.State.ACTIVE:
		f.body.pos = drive.roll(f.body.pos, 0.0, KingCarDrive.SKID_K)  # it rolls to a stop
	if charged and f.state == BossFight.State.WINDUP and f.attack.id == duel.shunt:
		drive.steer_axis(f.aim)
	elif charged and f.state == BossFight.State.WINDUP:
		drive.steer(f.aim)


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	if duel != null:  # the flag-off fight hashes as it always did
		stride.write_state(out)
		drive.write_state(out)
		wits.write_state(out)
		steps.write_state(out)
		out.put_float(_spin_from.angle())
		detour.write_state(out)


func telemetry() -> Dictionary:
	if duel == null:
		return {}
	var out: Dictionary = wits.telemetry()
	out.merge(steps.telemetry())
	return out
