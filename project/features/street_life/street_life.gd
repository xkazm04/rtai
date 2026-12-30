class_name StreetLife
extends Node2D
## The street's own life (n43 street, `--street-n43`): people at their business before the fronts of
## the gauntlet's blocks and the city's buildings, who bolt when shots start behind shutters that
## come down, and return when it is quiet. Draw only: it reads the fight and the clock and
## writes nothing back, draws no RNG stream (StreetEnv.unit hashes the place), and is never made
## headless, so a replay cannot tell whether it was there.

const FLAG: String = "--street-n43"
const STEPS_FLAG: String = "--bystander-steps-n45"
const PX: float = SimConst.PX_PER_M
const MAX_STEPS: int = 4
## A living foe this near keeps a frightened place shut (px).
const THREAT_PX: float = 22.0 * PX
## No parapet between the pavement and the fight: a foe this close empties it before any shot.
const BOLT_PX: float = 7.0 * PX

var env: StreetEnv = StreetEnv.new()
var ears: StreetEars = StreetEars.new()
var places: Array[StreetPlace] = []
var cast: StreetCast = StreetCast.new()
var air: StreetAir = StreetAir.new()
## The sim's tick, Rivet (world px) and, in the city, the crowd's last snapshot.
var tick_of: Callable = Callable()
var rivet_of: Callable = Callable()
var snap_of: Callable = Callable()
## Brings places in and drops them round the city's focus; held here (a Callable holds nothing).
var chunks: StreetChunks = null
var blocks: StreetBlocks = null
## Whether the police want him (the city); then its own officers count as a fight about to start.
var wanted_of: Callable = Callable()
## Over the city's own crowd; null in the gauntlet, which has none.
var umbrellas: StreetUmbrellas = null
var _walls: Dictionary[StreetPlace, StreetWallArt] = {}
var _wall_root: Node2D = Node2D.new()
var _last: int = -1
var _steps: int = 0
var _snap: PackedFloat64Array = PackedFloat64Array()


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The gauntlet's hook (GauntletView): null with the flag off.
static func mount_street(
	stage: PrintStage, street: GauntletStreet, fight: ArenaStage
) -> StreetLife:
	if not on() or stage == null:
		return null
	var life: StreetLife = StreetLife.new()
	life.tick_of = func() -> int: return fight.tick
	life.rivet_of = func() -> Vector2: return fight.arena.rivet.pos * PX
	life.ears.listen(fight.arena)
	stage.add_child(life)
	life._actors(stage.actor_layer())
	life.blocks = StreetBlocks.new(life, street)
	return life


## The city's hook (CityView.setup): null with the flag off.
static func mount_city(view: CityView, city: CitySystem) -> StreetLife:
	if not on():
		return null
	var life: StreetLife = StreetLife.new()
	life.name = "StreetLife"
	life.z_index = RenderLayers.z(&"ground_decals")
	life._wall_root.z_as_relative = false
	life._wall_root.z_index = RenderLayers.z(&"roofs") + 1
	life.tick_of = func() -> int: return view.clock.tick() if view.clock != null else 0
	life.rivet_of = func() -> Vector2: return city.focus * PX
	life.snap_of = func() -> PackedFloat64Array: return view.fx_feed.last_snap
	life.chunks = StreetChunks.new(life, view, city)
	view.add_child(life)
	life._actors(view.actor_layer())
	life.env.open_street = true
	life.wanted_of = func() -> bool: return city.sim.heat_level() > 0
	life.umbrellas = StreetUmbrellas.new()
	life.umbrellas.z_index = RenderLayers.z(&"actors") + 1
	view.actor_layer().add_child(life.umbrellas)
	var roofs: StreetRoofs = StreetRoofs.of(view, city)
	if roofs != null:
		life.umbrellas.roofed = roofs.hides
	return life


## The city's full rigs (slot -> rig or null), so each umbrella knows how its walker is drawn.
static func bind_rigs(view: CityView, rig_of: Callable) -> void:
	var life: StreetLife = view.get_node_or_null(^"StreetLife") as StreetLife
	if life != null and life.umbrellas != null:
		life.umbrellas.rig_of = rig_of


## The fight on the city's streets (quest 1, roam): its shots are heard too.
static func hear_fight(view: CityView, arena: CombatArena) -> void:
	var life: StreetLife = view.get_node_or_null(^"StreetLife") as StreetLife
	if life != null:
		life.ears.listen(arena)


func _init() -> void:
	z_index = RenderLayers.z(&"props")
	env.give_way = LaunchArgs.on(STEPS_FLAG)
	air.env = env
	cast.env = env
	add_child(_wall_root)
	add_child(air)


func _actors(layer: CanvasLayer) -> void:
	cast.z_index = RenderLayers.z(&"actor_shadows")
	layer.add_child(cast)


func add_places(more: Array[StreetPlace]) -> void:
	for p: StreetPlace in more:
		places.append(p)
		_walls[p] = StreetWallArt.mount(_wall_root, p)
		cast.add_place(p)
		air.add_place(p)
		StreetCast.warm(p)


func drop_places(gone: Array[StreetPlace]) -> void:
	for p: StreetPlace in gone:
		places.erase(p)
		_walls[p].queue_free()
		@warning_ignore("return_value_discarded")
		_walls.erase(p)
		cast.drop_place(p)
		air.drop_place(p)


func _process(_delta: float) -> void:
	if tick_of.is_valid() and advance():
		_show()


## Catches up with the sim's tick (at most MAX_STEPS); false when it has not moved.
func advance() -> bool:
	var now: int = tick_of.call()
	var steps: int = clampi(now - _last, 0, MAX_STEPS) if _last >= 0 else 1
	_last = now
	_steps = steps
	if steps == 0:
		return false
	_notice(now)
	for i: int in steps:
		env.tick = now - steps + 1 + i
		step()
	return true


## One tick: the news, then every place, then the wind.
func step() -> void:
	for place: StreetPlace in places:
		for at: Vector2 in ears.bangs:
			place.hear(env.tick, at)
		for foe: Vector2 in ears.threats:
			if foe.distance_squared_to(place.centre) < THREAT_PX * THREAT_PX:
				place.alarm.hold(env.tick)
				if (
					env.open_street
					and place.alarm.calm()
					and place.strip.grow(BOLT_PX).has_point(foe)
				):
					place.hear(env.tick, foe)
		place.step(env)
	air.step()
	ears.bangs.clear()


func _notice(tick: int) -> void:
	env.tick = tick
	env.rain = StreetWear.rain_now()
	var at: Vector2 = rivet_of.call() if rivet_of.is_valid() else StreetEnv.NOWHERE
	env.see_rivet(at, _steps)
	if snap_of.is_valid():
		_snap = snap_of.call()
	var wanted: bool = wanted_of.call() if wanted_of.is_valid() else false
	ears.gather(_snap, env.rivet, wanted)
	env.foes = ears.threats
	if chunks != null:
		chunks.sync()


func _show() -> void:
	var on_screen: Rect2 = (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(
		64.0
	)
	cast.places = places
	air.places = places
	cast.view = on_screen
	air.view = on_screen
	for p: StreetPlace in places:
		_walls[p].refresh(on_screen)
	cast.refresh()
	air.refresh()
	if umbrellas != null:
		umbrellas.step(_snap, env, on_screen, _steps)
