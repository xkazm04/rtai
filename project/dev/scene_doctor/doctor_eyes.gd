class_name DoctorEyes
extends RefCounted
## Finds what draws cars and people in a running scene, whatever scene it is, and reads all of it
## into one DoctorSample a tick: the street's traffic, the service's cars and the kerb's parked
## ones, the crowd, the people at their business, the fighters. It writes nothing back.

const NEAR_M: float = 60.0
const PROP_NEAR_M: float = 45.0
const BOSS_ID: int = 9000  # BossHook.engage

var world: World = null
var city: CitySystem = null
var service: VehicleService = null
var stage: ArenaStage = null
var life: StreetLife = null
var cast: ArenaRigs = null
var view: CityView = null
var boss: DoctorBoss = DoctorBoss.new()
## The cards the cars are drawn on, whichever view owns them.
var cards: Array[VehicleCards] = []
var crowd: DoctorCrowd = DoctorCrowd.new()
var _props: DoctorProps = null
var _walls: DoctorWalls = DoctorWalls.new()
var _looked: int = -1


## True once the scene has a world and something to look through.
func open(root: Node) -> bool:
	if world == null or not is_instance_valid(world):
		world = null
		_find(root)
	if world == null or world.loop() == null or _canvas() == null:
		return false
	for sys: WorldSystem in world.loop()._systems:
		city = sys as CitySystem if sys is CitySystem else city
		service = sys as VehicleService if sys is VehicleService else service
		stage = sys as ArenaStage if sys is ArenaStage else stage
	return true


func tick() -> int:
	return world.context().clock.tick()


## World metres to a pixel of the window's image `size` large.
func to_pixel(at: Vector2, size: Vector2) -> Vector2:
	var item: CanvasItem = _canvas()
	var on_view: Vector2 = item.get_global_transform_with_canvas() * (at * SimConst.PX_PER_M)
	return on_view * size / item.get_viewport_rect().size


func sample(root: Node) -> DoctorSample:
	var s: DoctorSample = DoctorSample.new()
	s.tick = tick()
	if s.tick - _looked > 60 or _looked < 0:  # a boss's own cars come with him
		_looked = s.tick
		cards.clear()
		_find(root)
	s.seen = VehicleCull.screen_m(_canvas(), 0.0)
	_walls.city = city
	s.wall_depth = _walls.depth
	var middle: Vector2 = s.seen.get_center()
	if service != null:
		for b: VehicleBody in service.cars:
			_car(s, DoctorThing.car("own car %d" % b.id, b.art, b.pos, b.head))
	if city != null:
		crowd.read(s, city, view, world, middle)
		_kerb(s, middle)
		_props = DoctorProps.new(view) if _props == null and view != null else _props
		if _props != null:
			_props.read(s, city, middle, PROP_NEAR_M)
	if life != null and is_instance_valid(life):
		_life(s)
	if stage != null:
		_walls.read(stage, s.cars)
		_fighters(s)
		s.people.append_array(boss.riders())
	return s


func _kerb(s: DoctorSample, middle: Vector2) -> void:
	if not VehicleParked.live:
		return
	for parked: PackedVector4Array in VehicleParked._chunks.values():
		for c: Vector4 in parked:
			var at: Vector2 = Vector2(c.x, c.y)
			var art: int = VehicleParked.row(int(c.w))
			if art >= 0 and at.distance_to(middle) < NEAR_M:
				var id: String = "kerb %.1f,%.1f" % [c.x, c.y]
				var t: DoctorThing = DoctorThing.car(id, art, at, Vector2.from_angle(c.z))
				t.fixed = true
				_car(s, t)


func _car(s: DoctorSample, t: DoctorThing) -> void:
	for c: VehicleCards in cards:
		if is_instance_valid(c) and c.is_visible_in_tree():
			t.over_people = not c.front.blocks(t.pos)
	s.cars.append(t)


func _life(s: DoctorSample) -> void:
	for place: StreetPlace in life.places:
		for p: StreetPerson in place.people:
			if p.hidden():
				continue
			var id: String = "bystander %d" % p.get_instance_id()
			var t: DoctorThing = DoctorThing.person(id, "bystander", p.pos / SimConst.PX_PER_M)
			t.who = "bystander (%s, %s)" % [p.who, p.pose]
			t.pose = hash([p.pose, p.frame, p.face])
			var by_door: bool = p.door != StreetEnv.NOWHERE and p.pos.distance_to(p.door) < 48.0
			t.fades = p.state == StreetPerson.State.INSIDE or p.seen < 1.0 or by_door
			s.people.append(t)


func _fighters(s: DoctorSample) -> void:
	var arena: CombatArena = stage.arena
	var pilot: StagePilot = stage.pilot
	if arena.rivet != null and not arena.rivet.get_meta(ArenaCarSeat.SEATED, false):
		var t: DoctorThing = DoctorThing.person("rivet", "rivet", arena.rivet.pos)
		t.alive = arena.rivet.alive()
		t.busy = _thrown(arena.rivet, arena) or (pilot != null and _acting(pilot))
		var rig: CutRig = cast.rigs.rig_for(arena.rivet.id) if cast != null else null
		t.pose = DoctorPose.of_rig(rig)
		DoctorTorn.read(t, rig)
		s.people.append(t)
	for h: Fighter in arena.hostiles:
		if _is_part(h) or (cast != null and cast.gone.has(h.id)) or _body_lost(h):
			continue
		var kind: String = String(h.archetype) if h.archetype != &"" else String(h.body_class)
		kind = "boss" if h.id == BOSS_ID else kind
		var t: DoctorThing = DoctorThing.person("foe %d" % h.id, kind, h.pos)
		# A kill that draws its victim itself hides him first; a corpse decays where it may.
		var hidden: bool = cast != null and cast.hidden.has(h.id)
		t.alive = h.alive() and not hidden
		t.fades = not t.alive and (cast == null or cast.decay != null or hidden)
		var swings: bool = h.tell_left > 0 or h.swing_left > 0
		t.busy = h.brain_owned or swings or _thrown(h, arena) or _leaps(h, arena)
		if boss.fight_of(h.id) != null:
			_boss(t, h, arena.tick)
		else:
			t.pose = _pose_of(h)
		s.people.append(t)


func _boss(t: DoctorThing, h: Fighter, now: int) -> void:
	t.who = "%s (%s)" % [boss.name_of(h.id), t.id]
	t.busy = boss.busy(h, now)
	t.pose = boss.pose(h.id)


## A dead man of the squad whom nothing draws any more: no rig, no sprites kept where he lay.
func _body_lost(h: Fighter) -> bool:
	if h.alive() or cast == null or cast.hidden.has(h.id) or cast.decay != null:
		return false
	if cast.robots != null and ArenaRobotRigs.takes(h):
		return false
	return cast.rigs.rig_for(h.id) == null and cast.rigs.rest.top_sprite(h.id) == null


## A boss's loose pieces (Kronk's scrap halo, Servo's drones) are hostiles without a kind: no
## people, and drawn by their boss.
static func _is_part(h: Fighter) -> bool:
	return h.brain_owned and h.id >= ServoDroneBodies.FIRST_ID


func _pose_of(h: Fighter) -> int:
	if cast == null:
		return 0
	if cast.robots != null and ArenaRobotRigs.takes(h):
		return DoctorPose.of_rig(cast.robots.rig_for(h.id))
	var far: Sprite2D = cast.wave_cards.card_for(h.id) if cast.wave_cards != null else null
	if far != null and far.is_visible_in_tree():
		return DoctorPose.of_sprite(far)
	return DoctorPose.of_rig(cast.rigs.rig_for(h.id))


## A pouncer in the air, a winch on its line: an attack's one drawing carries the body.
static func _leaps(h: Fighter, arena: CombatArena) -> bool:
	var brain: NewFoeBrain = NewFoes.brain_for(arena, h) if h.alive() else null
	return brain != null and brain.phase != NewFoeBrain.P_STALK


static func _thrown(h: Fighter, arena: CombatArena) -> bool:
	return arena.tick - h.hurt_tick < 45


static func _acting(pilot: StagePilot) -> bool:
	return (
		pilot.motion.phase != PlayerMotion.Phase.FREE
		or pilot.melee.busy()
		or pilot.ghosts.deploy.phase != GhostDeploy.Phase.IDLE
		or not pilot.ghosts.forms.settled()
		or pilot.ghosts.forms.form_id() != GhostForms.BASE
	)


func _canvas() -> CanvasItem:
	if cast != null and is_instance_valid(cast) and cast.rigs.is_inside_tree():
		return cast.rigs
	if view != null and is_instance_valid(view) and view.is_inside_tree():
		return view
	return null


func _find(node: Node) -> void:
	if node is World:
		world = node
	elif node is CityView:
		view = node
	elif node is ArenaRigs:
		cast = node
	elif node is BossView:
		boss.view = node
	elif node is StreetLife:
		life = node
	elif node is VehicleCards:
		cards.append(node as VehicleCards)
	for child: Node in node.get_children():
		_find(child)
