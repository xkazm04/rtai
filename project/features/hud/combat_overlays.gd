class_name CombatOverlays
extends CanvasLayer
## n36 hudfx (the owner's n35 notes): the three HUD options of PlayerSettings over a fight, in
## screen px on the world UI layer (under the HUD and the kill beat): EnemyBars (`enemy_bars`: a
## bar over every multi-hp or hurt enemy's drawn head), DamageNumbers (`damage_numbers`: RPG
## numbers thrown off the drawn body) and Rivet's hit reaction (`hit_reaction`: HitTone's red
## edge tone plus FeelCam.hurt's kick). Each reads its setting every frame, so the pause card's
## toggles apply at once. One mount per view, for every mode: quest 1, the gauntlet, survival,
## the range (`CombatOverlays.attach(view, stage)`). Listens to CombatArena.damaged; view only.
## `--hud-fx=off` draws none of it whatever the settings (the before).

const FLAG: String = "--hud-fx"
const NODE_NAME: StringName = &"CombatOverlays"
## Car numbers merge per car under ids no fighter uses.
const CAR_ID_BASE: int = -1000

var settings: PlayerSettings
var view: CollectCallView
var arena: CombatArena
var tick_of: Callable = func() -> int: return 0
var figures: FigureTop
var bars: EnemyBars = EnemyBars.new()
var numbers: DamageNumbers = DamageNumbers.new()
var tone: HitTone = HitTone.new()
var vitals: HudVitals = HudVitals.new()


static func on() -> bool:
	return LaunchArgs.value(FLAG) != "off"


## Mounts the overlays on `p_view` for `p_stage`'s arena, once (a second call returns the first).
## `cast`: the arena rigs (found beside the view when null); `p_settings`: the settings object the
## mode holds (PlayerSettings.shared() when null). A view under reduced motion stays so.
static func attach(
	p_view: CollectCallView,
	p_stage: CollectCallStage,
	cast: ArenaRigs = null,
	p_settings: PlayerSettings = null
) -> CombatOverlays:
	var old: Node = p_view.get_node_or_null(NodePath(String(NODE_NAME)))
	if old is CombatOverlays:
		return old as CombatOverlays
	var o: CombatOverlays = CombatOverlays.new()
	o.name = NODE_NAME
	o.layer = RenderLayers.canvas(&"world_ui")
	o.settings = p_settings if p_settings != null else PlayerSettings.shared()
	o.view = p_view
	if o.settings.reduced_motion:
		p_view.fx_view.reduced_motion = true
	o.wire(p_stage.arena, func() -> int: return p_stage.tick, FigureTop.new(p_view, cast))
	p_view.add_child(o)
	feel_hits(p_view, p_stage, o)
	Log.info(
		"hudfx",
		(
			"overlays on: bars %s, numbers %s, hit reaction %s, --hud-fx %s"
			% [o.settings.enemy_bars, o.settings.damage_numbers, o.settings.hit_reaction, on()]
		)
	)
	return o


## n45 (--hit-felt-n45, HitFelt): a hard blow costs Rivet oil, and a view without these overlays
## (`mounted` null: the boss arena) gets the red edge and the push they would have given it.
static func feel_hits(
	p_view: CollectCallView, p_stage: CollectCallStage, mounted: CombatOverlays = null
) -> void:
	var cam_of: Callable = func() -> FeelCam: return p_view.feel_cam
	var felt: HitFelt = HitFelt.attach(p_view, p_stage.arena, p_view.blood, cam_of)
	if felt == null:
		return
	felt.reacts = mounted == null
	if felt.settings.reduced_motion:
		p_view.fx_view.reduced_motion = true


## Mounts the overlays on the CollectCallView among `node`'s siblings, if any (the gauntlet's
## and survival's HUD call it from their _ready; the arena rigs are found beside it later), with
## the first-time control hints (UX-09: test modes only).
static func mount_beside(node: Node, p_stage: CollectCallStage) -> void:
	if node.get_parent() == null or p_stage == null:
		return
	for child: Node in node.get_parent().get_children():
		if child is CollectCallView:
			var o: CombatOverlays = attach(child as CollectCallView, p_stage)
			o.write_whole()
			@warning_ignore("return_value_discarded")
			HintLayer.mount(  # UX-09, with 07's car state
				o,
				p_stage.arena,
				func() -> int: return p_stage.tick,
				func() -> VehicleService: return p_stage.vehicles
			)
			return


## n45 (--wanted-sign-n45): damage without half points, for a mode that tells no story: quest 1 and
## the prologue never call it and keep their numbers.
func write_whole() -> void:
	numbers.whole = HudWanted.on()


## Hands the arena, the stage clock and the figure finder to the three overlays and listens to
## the arena's hits (attach calls it; a test calls it with no view).
func wire(p_arena: CombatArena, p_tick_of: Callable, p_figures: FigureTop) -> void:
	arena = p_arena
	tick_of = p_tick_of
	figures = p_figures
	tone.tick_of = tick_of
	numbers.tick_of = tick_of
	numbers.figures = figures
	bars.figures = figures
	bars.tick_of = tick_of
	bars.arena = arena
	for child: CanvasItem in [tone, bars, numbers]:
		add_child(child)
	OverclockHeatView.mount(self)
	# UX-13: Rivet's health bottom-left (setting hud_vitals)
	vitals.rivet_of = func() -> Fighter: return arena.rivet
	add_child(vitals)
	@warning_ignore("return_value_discarded")
	arena.damaged.connect(_on_damaged)
	var cars: ArenaCarCombat = ArenaCarCombat.of(arena)  # 07: car hits show numbers too
	if cars != null:
		@warning_ignore("return_value_discarded")
		cars.car_damaged.connect(_on_car_damaged)
	StanceMarks.mount(self)  # weekend lab: tells, stance bars and finishers (--stance)


func _process(_delta: float) -> void:
	var lit: bool = on()
	bars.visible = lit and settings.enemy_bars
	numbers.visible = lit and settings.damage_numbers
	tone.visible = lit and settings.hit_reaction


func _on_damaged(
	victim: Fighter, amount: float, _weapon: StringName, _at: Vector2, k: float
) -> void:
	if not on():
		return
	if victim == arena.rivet:
		if settings.hit_reaction:
			tone.hit(amount, victim.max_hp)
			if view != null and view.feel_cam != null:
				var now: int = tick_of.call()
				@warning_ignore("return_value_discarded")
				view.feel_cam.hurt(amount, victim.max_hp, victim.hurt_dir, now)
	elif settings.damage_numbers:
		numbers.add(victim, amount, k, not victim.alive())


## attach() for a mode that keeps no handle (UX-05: the prologue mounts the HUD options too).
static func mount(p_view: CollectCallView, p_stage: CollectCallStage, cast: ArenaRigs) -> void:
	@warning_ignore("return_value_discarded")
	attach(p_view, p_stage, cast)


## 07 VC-03: a car hit (car hp, not fighter hp) as a damage number on its hull.
func _on_car_damaged(car_id: int, amount: float, _weapon: StringName, at: Vector2) -> void:
	if on() and settings.damage_numbers and amount > 0.0:
		numbers.add_at(CAR_ID_BASE - car_id, amount, at * SimConst.PX_PER_M)
