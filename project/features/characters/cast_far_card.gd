class_name CastFarCard
extends Sprite2D
## Same five-facing projection and foot anchors as the full rig, after it leaves the rig pool.

var _contact: StreetCopWalk.Contact
var _base_scale: Vector2
var _fighter: Fighter
var _source_weapon: StringName
var _source_tick: int = -1
var _hp_seen: float = -1.0
var _hurt_seen: int = -1000000
var _blow_class: StringName = MachineJolt.LIGHT
var _jolt_age: int = -1
var _jolt_blow: Vector2 = Vector2.ZERO
var _jolt_at: Vector2 = Vector2.ZERO
## wk03 CB-04 (--robot-jolt): the hit's whole factor and the card's current blow (null = n33 jolt).
var _source_k: float = 1.0
var _jolt: MachineJoltBlow = MachineJoltBlow.new() if RobotHitJolt.on() else null


func _ready() -> void:
	var robots: ArenaRobotRigs = get_parent() as ArenaRobotRigs
	if MachineJolt.on() and robots != null and robots.arena != null:
		if _jolt != null:
			@warning_ignore("return_value_discarded")
			robots.arena.damaged.connect(_read_hit)
			return
		@warning_ignore("return_value_discarded")
		robots.arena.wounded.connect(_read_weapon)


func _read_hit(victim: Fighter, _amount: float, weapon: StringName, _at: Vector2, k: float) -> void:
	_read_weapon(victim, weapon)
	if victim == _fighter:
		_source_k = k


func _read_weapon(victim: Fighter, weapon: StringName) -> void:
	if victim == _fighter:
		_source_weapon = weapon
		_source_tick = (get_parent() as ArenaRobotRigs).arena.tick


## The hit flash of the rig it stands in for (rig.is_tinted()): tint material while lit, raw after.
func sync_tint(on: bool) -> void:
	var want: Material = tint_of(on)
	if material != want:
		material = want


## The one hit-flash rule every card view shares: the card's own drawing lifted toward cream while
## lit (InkHit.flash_material; n33 03i: the parts' print pass posterised a raw card), null after.
static func tint_of(on: bool) -> Material:
	return InkHit.flash_material() if on else CardKeyline.material()  # n39 gfx: null when off


func draw_pose(pose: CastCardPose, h: Fighter, moving: bool, tick: int) -> void:
	var path: String = pose.locomotion()
	var row: int = StreetWalkerCards.stride_frame(pose.walked / StreetQuestCards.STRIDE_M, moving)
	var angle: float = h.facing.angle()
	var since_hit: float = (tick - h.hurt_tick) * SimClock.TICK_DT
	var blow: Vector2 = h.hurt_dir if h.hurt_dir != Vector2.ZERO else -h.facing
	var jolt: bool = h.machine and h.alive() and MachineJolt.on()
	if not h.alive():
		var progress: float = clampf(since_hit / pose.death_length, 0.0, 1.0)
		if progress < StreetWalkerFall.FALL_AT[1] and pose.opens_on_hit:
			path = pose.sheets.hit
			row = 0
			angle = (-blow).angle()
		else:
			path = pose.sheets.fall
			row = StreetWalkerFall.fall_frame(progress)
			angle = blow.angle()
	elif pose.flinch != null and not pose.living_hit(tick).is_empty():
		path = pose.living_hit(tick)
		row = 0
		angle = (-pose.flinch.direction).angle()
	elif since_hit >= 0.0 and since_hit < pose.hit_hold and not jolt and not pose.resumed:
		path = pose.sheets.hit
		row = 0
		angle = (-blow).angle()
	elif pose.attack >= 0 or RiotAttackCard.far_row(pose.sheets.strike, h) >= 0:
		path = RiotAttackCard.far_path(pose, h)
		row = RiotAttackCard.far_attack_row(pose, h)
	if texture == null or texture.resource_path != path:
		_configure(pose, path)
	var face: Vector2i = RigHeadCard.frame_of(angle)
	frame_coords = Vector2i(face.x, row)
	flip_h = face.y == 1
	if path.get_file() == StreetMulroneyHit.HIT and h.alive():
		StreetMulroneyHit.anchor(self)
	_place(h.pos * SimConst.PX_PER_M, face, moving, pose)
	_jolt_age = _watch_blow(h, tick) if jolt else -1
	_jolt_blow = blow
	_jolt_at = h.pos * SimConst.PX_PER_M
	show()


## The ticks since this machine's latest blow, and its class once per new blow (-1 = none).
func _watch_blow(h: Fighter, tick: int) -> int:
	_fighter = h
	if _jolt != null:
		return _jolt.watch(h, tick, _source_weapon, _source_k, _source_tick)
	if h.hurt_tick != _hurt_seen:
		_hurt_seen = h.hurt_tick
		_blow_class = MachineJolt.class_of(
			maxf(_hp_seen - h.hp, 0.0) if _hp_seen >= 0.0 else h.max_hp - h.hp,
			_source_weapon if _source_tick == h.hurt_tick else &""
		)
	_hp_seen = h.hp
	return tick - h.hurt_tick


## After the view's own placement (a halted card restores its planted transform in the view):
## the jolt of the blow just drawn, applied once to the placed transform.
func _process(_delta: float) -> void:
	settle_jolt()


func settle_jolt() -> void:
	if _jolt_age < 0 or _jolt_age >= MachineJolt.TICKS:
		_jolt_age = -1
		return
	var robots: ArenaRobotRigs = get_parent() as ArenaRobotRigs
	if robots != null and _fighter != null and StreetPerformance.quiet(_fighter, robots.arena):
		_jolt_age = -1
		return
	if _jolt != null:
		transform = MachineJolt.jolted_gain(
			transform, _jolt_at, _jolt.gain, _jolt_blow, _jolt_age, SimConst.PX_PER_M
		)
	else:
		transform = MachineJolt.jolted(
			transform, _jolt_at, _blow_class, _jolt_blow, _jolt_age, SimConst.PX_PER_M
		)
	_jolt_age = -1


func _place(at: Vector2, face: Vector2i, moving: bool, pose: CastCardPose) -> void:
	var running: bool = texture.resource_path == pose.sheets.run
	if pose.contact_step and _contact != null and _contact.registered != null:
		if not visible:
			_contact.reset()
		if pose.contact_steps != null:
			pose.contact_steps.follow(_contact, pose.actor_id)
		var hint: Vector2 = pose.run_velocity * SimConst.PX_PER_M / SimClock.TICK_RATE
		transform = FoeFootprint.place(_contact, at, face, _base_scale, hint)
		frame_coords.y = _contact.cell
		FoeFootprint.publish(self, _contact.support)
		return
	FoeFootprint.publish(self)
	if _contact != null and _contact.support != null:
		_contact.reset()
	if _contact != null and (moving or running):
		pose.prime_run(_contact, texture.resource_path)
		if running and at == _contact.last and face == _contact.face:
			transform = _contact.placed
		else:
			transform = _contact.place(at, face, _base_scale, SimConst.PX_PER_M)
		frame_coords.y = posmod(_contact.cell, vframes)
	else:
		if _contact != null:
			_contact.reset()
		transform = Transform2D(0.0, _base_scale, 0.0, at)


func _configure(pose: CastCardPose, path: String) -> void:
	texture = StreetStrips.get_tex(path)
	centered = false
	hframes = RigHeadCard.FRAMES
	var fall: bool = path == pose.sheets.fall
	vframes = StreetCopWalk.rows_of(path)
	_contact = null
	if CastCards.anchored(path):
		_contact = StreetCopWalk.Contact.new()
		_contact.configure(path)
	if fall or StreetWalkerHit.is_grid(path):
		vframes = StreetWalkerFall.FALL_FRAMES if fall else 1
	var cell: Vector2 = texture.get_size() / Vector2(hframes, vframes)
	var seated: bool = _contact != null or CastCards.padded(path)
	var foot_y: float = (
		CastCardKinds.foot_y(path, StreetCopWalk.FOOT_Y) if seated else StreetWalkerCards.FOOT_Y
	)
	offset = -cell * Vector2(0.5, 0.5 if fall else foot_y)
	var art: String = ViewMode.shared().art
	var height: float = StreetWalkerCards.HEIGHT_BY_ART.get(art, StreetWalkerCards.HEIGHT_M)
	var k: float = pose.sheets.scale_of(pose.actor_id)
	if _contact != null or CastCards.padded(path):
		k *= CastCardKinds.cell_ratio(path, StreetCopWalk.CELL_RATIO)
	_base_scale = (
		Vector2.ONE
		* (height * SimConst.PX_PER_M * k / (StreetWalkerFall.STILL_PX if fall else cell.y))
	)
