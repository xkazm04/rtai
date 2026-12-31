class_name RoamWorld
extends RefCounted
## Composition-root glue for night n40 roam (--roam-fight, or --n40=on): the free-roam World gets
## hands and a fight. RoamStage (the arena's player Rivet, StagePilot with wheel controls: claw,
## guard, timed parry, roll) runs after the city, the cars and the heat; the live devices drive
## it (a dev probe may set its own input after); quest 1's CollectCallView draws the fight on the
## World's CityView with the cast rigs (ArenaRigs), and the city's own Rivet rig stands down.
## Null from mount() with the flag off: the World is byte for byte as before.

const AUDIO_SEED: int = 20261214

var stage: RoamStage
var pilot: StagePilot
var actions: PlayerActions
var live: LiveInput
var view: CollectCallView = null
var cast: ArenaRigs = null
var _world: World


## The stage on `world` over its city, cars and heat; null when RoamFight is off.
static func mount(
	world: World, city: CitySystem, service: VehicleService, heat: CityHeat
) -> RoamWorld:
	if not RoamFight.on():
		return null
	var r: RoamWorld = RoamWorld.new()
	r._world = world
	r.actions = PlayerActions.shipped(true)  # wheel controls: the guard and its timed parry
	r.actions.install()
	r.stage = stage_for(city, service)
	if LaunchArgs.on("--free-spot-n45"):
		service.world.fighters = r.foes
	r.stage.vehicles = service  # he collides with the cars; the souls' powers find them
	r.pilot = StagePilot.new(r.actions)
	r.stage.pilot = r.pilot
	# the story's ghost locks, as quest 1 (a soul is the act's reward, not a sandbox toy)
	r.pilot.ghosts.forms.apply_locks(Quest1Session.acts_done.duplicate())
	r.stage.pocket.heat = heat
	if heat != null and heat.foot_hunt != null:  # n45: the street's officers keep clear of the fight
		heat.foot_hunt.fighters = r.foes
	if heat != null:  # the officers fighting him in the pocket left the sim but still see him
		var before: Callable = heat.also_seen
		var pocket: RoamPocket = r.stage.pocket
		heat.also_seen = func() -> bool:
			return pocket.open or (before.is_valid() and before.call() == true)
	world.add_system(CityScare.new(r.stage, city))  # the street hears the fight
	world.add_system(r.stage)
	r.live = PadAimAssist.wired(LiveInput.new(r.actions), r.stage.get.bind(&"arena"))
	world.loop().set_input(r.live)
	Log.info("roam", "roam fight on: Rivet on foot is the stage's fighter at %s" % city.target)
	return r


## The roam stage over `city`, built as the gauntlet builds its street stage (boot names ArenaArgs).
static func stage_for(city: CitySystem, service: VehicleService) -> RoamStage:
	var plan: ArenaPlan = ArenaPlan.new()
	plan.rivet_start = city.target
	var options: ArenaArgs = ArenaArgs.new()
	options.values["--enemy-brain"] = "guard"
	var s: RoamStage = RoamStage.new(plan, ArenaStations.new(), options)
	return s.bind(city, service)


## n45: where the living hostiles of the roam fight stand, m (VehicleWorld.fighters).
func foes() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if stage.arena == null:
		return out
	for f: Fighter in stage.arena.hostiles:
		if f.alive():
			@warning_ignore("return_value_discarded")
			out.append(f.pos)
	return out


## The World's city view: plain (`r` null), or under quest 1's CollectCallView with the cast rigs.
static func add_view(r: RoamWorld, world: World, city_view: CityView, city: CitySystem) -> void:
	if r == null:
		world.add_child(city_view)
		city_view.setup(city)
		return
	r.view = CollectCallView.new()
	r.view.city = city
	r.view.city_view = city_view
	r.view.bind(r.stage, CollectCallWorld.new(r.stage), null)
	world.add_child(r.view)
	r.cast = ArenaRigs.new()
	world.add_child(r.cast)
	Log.info("roam", "cast rigs: %s" % r.cast.attach(r.stage, r.view, world.context()))
	_as_quest_one(r, world)
	@warning_ignore("return_value_discarded")
	RoamNotice.attach(world, r.stage, r.view.notice)
	@warning_ignore("return_value_discarded")
	RoamSquadAhead.attach(r.view, r.stage.pocket)  # n45: the squad's sheets, from wanted 3 on
	if city_view.rig != null:
		@warning_ignore("return_value_discarded")
		RoamCam.attach(world, city_view.rig, r.stage, world.context().clock)
	r.live.viewport = world.get_viewport()
	r.live.origin_px = func() -> Vector2: return world.get_viewport().get_visible_rect().size / 2.0
	r.live.px_per_m = func() -> float: return city_view.zoom * SimConst.PX_PER_M


## What quest 1 mounts over its fight: the HUD overlays (enemy bars, damage numbers, Rivet's hurt
## edge), the tilted view's pitch ease, and the fight's sound (each gun, the hit, the claw).
static func _as_quest_one(r: RoamWorld, world: World) -> void:
	var clock: SimClock = world.context().clock
	var overlays: CombatOverlays = CombatOverlays.attach(r.view, r.stage, r.cast, null)
	if LaunchArgs.on("--roam-health-n45"):  # the city's health card; quest 1's mount stays
		overlays.vitals.enter_city(
			overlays.tick_of,
			HudSeeCalm.watcher(r.stage.arena, r.view.cast_view, Ink.PX_PER_M),
			overlays.settings.reduced_motion
		)
	_wanted_sign(r, overlays)
	overlays.write_whole()
	@warning_ignore("return_value_discarded")
	ViewPitchQuest.attach(r.view, r.stage.arena, clock)
	if DisplayServer.get_name() != "headless":
		@warning_ignore("return_value_discarded")
		StageAudio.attach(world, r.stage, null, world.context().events, AUDIO_SEED)


## n45 (--wanted-sign-n45): the wanted level on its own paper; the city has no headline over it.
static func _wanted_sign(r: RoamWorld, overlays: CombatOverlays) -> void:
	var heat: CityHeat = r.stage.pocket.heat
	if heat == null:
		return
	var still: bool = overlays.settings.reduced_motion
	var sign_up: HudWanted = HudWanted.mount(r.view.hud_view, heat.meter.max_level, still)
	if sign_up == null:
		return
	feed_sign(sign_up, heat)
	sign_up.tick_of = overlays.tick_of
	sign_up.under_of = HudSeeCalm.watcher(r.stage.arena, r.view.cast_view, Ink.PX_PER_M)


## The paper asks what the level itself asks: thin says that the level cools.
static func feed_sign(sign_up: HudWanted, heat: CityHeat) -> void:
	sign_up.level_of = func() -> int: return heat.meter.level
	sign_up.hunted_of = func() -> bool: return heat.held


## The city's characters: the cast draws Rivet, so the city's rig of him stands down.
static func bind_characters(r: RoamWorld, characters: CityCharacters) -> void:
	if r == null:
		return
	characters.rivet_on_foot = false
	characters.shields = ShieldTrue.make()  # n45: drawn as what the pocket makes of him
	if r.cast != null:
		r.cast.crowd = characters.crowd


## Forwards the World's input events (the wheel notch latch, which device aims).
func note_event(event: InputEvent) -> void:
	live.note_event(event)
