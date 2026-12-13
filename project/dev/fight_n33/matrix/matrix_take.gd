class_name MatrixTake
extends Node
## Fresh street, RNG and view per take. Suppress voluntary enemy movement/fire at its AI
## step, keeping squad enrollment, armour, stun, area effects, shoves and kill processing.

const HIT: Array[int] = [0, 2, 6, 12, 24]
const DEATH: Array[int] = [0, 6, 15, 30, 50, 70, 90]
const READY_FRAMES: int = 5
const MAX_CONTACT: int = 140
## n36 routes2 W3: a lethal melee take stands the victim this far round from Rivet's right toward
## the camera (same reach, Rivet aims at it), so his figure stands up-left of the victim and its
## death instead of filling the space behind it. `--matrix-frame=line` = the before (due right).
const MELEE_TURN_DEG: float = 40.0

var weapon: StringName
var kind: StringName
var lethal: bool
var ppm: int
var out: String
var session: GauntletSession
var view: GauntletView
var facts: MatrixFacts = MatrixFacts.new()
var pilot: MatrixInput = MatrixInput.new()
var victim: Fighter
var frames: Array[int] = []
var ended: bool = false
var error: String = ""
var flank: bool = false
## W3: the before's straight-right framing (react_matrix `--matrix-frame=line`).
var line_frame: bool = false
var primed: bool = false
var snap: int = -1
var _age: int = 0
var _shooting: bool = true
var _oil: int = 0
var _blood: int = 0
var _cast: ArenaRigs = ArenaRigs.new()
var _crop: MatrixCrop = MatrixCrop.new()
var _start_ms: int = Time.get_ticks_msec()
var _events: EventBus = EventBus.new()


func start() -> void:
	var run: GauntletRun = GauntletRun.new()
	run.seed = 1
	run.controls = &"wheel"
	add_child(_events)
	session = GauntletSession.open_street(_events, Data, run, pilot)
	pilot.actions = session.actions
	var arena: CombatArena = session.stage.arena
	pilot.hold_squad(arena, run.mods)
	add_child(session.world)
	session.world.set_process(false)
	session.step()
	if weapon == RivetCarry.RIFLE:
		arena.rifle_drops.append(arena.rivet.pos)
		if not StageActions.interact(session.stage):
			error = "rifle pickup failed"
	elif weapon != MeleeTable.CLAW and not session.bonuses.apply({"kind": "weapon", "ref": weapon}):
		error = "weapon grant failed"
	for i: int in 45:
		session.step()
	if session.pilot.wheel.selected() != (RivetWheel.HANDS if weapon == &"claw" else weapon):
		error = "wheel drew %s for %s" % [session.pilot.wheel.selected(), weapon]
	_place()
	_add_view()
	frames = DEATH if lethal else HIT
	process_priority = 101  # After RigDepthSort poses overlapping fighters.
	set_process(weapon in MeleeWound.MELEE_IDS)


func _place() -> void:
	var arena: CombatArena = session.stage.arena
	var melee: bool = weapon in MeleeWound.MELEE_IDS
	var reach: float = 1.15 if melee else 3.2
	if weapon == &"flamethrower":
		reach = 1.45  # Keep the first seeded puff inside the body despite the hose sway.
	var toward: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(turn_deg(melee, lethal, line_frame)))
	pilot.aim = toward
	var at: Vector2 = arena.rivet.pos + toward * reach
	victim = arena.squad_ai.spawn_member(arena, at, kind)
	victim.pos = at
	if arena.squad_ai.mounts.anchors.has(victim):
		arena.squad_ai.mounts.anchors[victim] = at
	flank = (
		lethal
		and kind == &"riot_cop"
		and melee
		and session.pilot.melee.combo.table.vs_shield == &"blocked"
	)
	victim.facing = toward if flank else -toward
	victim.max_hp = maxf(victim.max_hp, 8.0)
	victim.hp = 0.001 if lethal else victim.max_hp
	var machine: bool = kind in [&"shield_robot", &"sentry_turret"] or NewFoes.is_kind(kind)
	if lethal and weapon == &"electro_baton" and machine:  # n39 foes: their kinds are machines
		primed = pilot.prime(session, victim)
		if not primed:
			error = "first baton strike did not prime the machine"
	facts.bind(session, victim, weapon)


## W3: how far (deg, toward the camera) the victim stands round from Rivet's right.
static func turn_deg(melee: bool, p_lethal: bool, line: bool) -> float:
	return MELEE_TURN_DEG if melee and p_lethal and not line else 0.0


func _add_view() -> void:
	view = GauntletView.new(session.street)
	view.px_per_m = ppm
	view.focus = facts.contact_ground
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	view.hud_view.visible = false
	add_child(_cast)
	if not _cast.attach(session.stage, view, session.world.context()):
		error = "gauntlet rigs did not attach"
	if _cast.ghost_view != null:
		_cast.ghost_view.hud.visible = false


func advance() -> void:
	if ended or snap >= 0 or not error.is_empty():
		return
	_age += 1
	if _age <= READY_FRAMES:
		session.step()
		_oil = _drops()
		_blood = view.blood.blood.drops if view.blood != null else 0
		return
	var arena: CombatArena = session.stage.arena
	pilot.pressing = _shooting
	session.step()
	if weapon != &"gatling" or (arena.gun != null and arena.gun.shots_fired > 0):
		_shooting = false
	facts.observe()
	var event: int = facts.death if lethal else facts.contact
	if event >= 0:
		var elapsed: int = session.stage.tick - event
		view.focus = facts.crop_focus()
		if elapsed in frames:
			snap = frames.find(elapsed)
	elif _age > MAX_CONTACT:
		error = (
			"no %s after one %s press (%s, hp %s)"
			% ["kill" if lethal else "contact", weapon, kind, victim.hp]
		)


func _process(_delta: float) -> void:
	if snap >= 0:
		_crop.put_attacker_behind(_cast, session.stage.arena.rivet.id)


func capture() -> void:
	if snap < 0:
		return
	_crop.keep(get_viewport().get_texture().get_image(), _cast, facts)
	facts.oil_drops = facts.oil_drops or _drops() > _oil
	facts.blood_drops = (
		facts.blood_drops or (view.blood != null and view.blood.blood.drops > _blood)
	)
	if snap == frames.size() - 1:
		ended = true
	snap = -1


func finish() -> Dictionary:
	var fields: Dictionary = facts.readings(_cast.rigs.rig_for(victim.id))
	fields["last_frame_tick"] = session.stage.tick
	# Only sim state is needed after the last requested frame.
	for i: int in 420:
		if not lethal and not facts.held:
			break
		pilot.pressing = false
		session.step()
		facts.observe()
		if lethal and i > 24 and (facts.serial < 0 or facts.settle >= 0):
			break
	fields["stagger_ticks"] = facts.stagger
	fields["settle_ticks"] = facts.settled()
	fields["angle"] = "rear" if flank else "front"
	fields["primed_by_prior_contact"] = primed
	fields["capture_seconds"] = float(Time.get_ticks_msec() - _start_ms) / 1000.0
	fields["status"] = "instant_kill" if not lethal and facts.contact == facts.death else "ok"
	var mode: String = "death" if lethal else "hit"
	var path: String = out.path_join("%s_%s_%s.png" % [weapon, kind, mode])
	var strip: Image = _crop.strip(kind, ppm * 3, lethal)
	fields["tile_px"] = [strip.get_width() / frames.size(), strip.get_height()]
	if strip.save_png(path) != OK:
		error = "could not save %s" % path
	return fields


func _drops() -> int:
	return view.blood.oil.drops if view.blood != null and view.blood.oil != null else 0


func close() -> void:
	session.close()
