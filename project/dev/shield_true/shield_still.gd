extends Node
## n45 shield-true (dev, windowed): one picture of officers near (rigs, left) and far (the crowd the
## sim writes, right). Upper row the city's ordinary officers, lower row a squad's: riot, SWAT,
## riot, SWAT. Only the riot officers of the lower row may carry a shield.
## Usage: node tools/dev/run.mjs shield_still --windowed --still-out=<abs .png>
##   [--shield-true-n45=on] [--n45=on]

const KNOWN_FLAGS: PackedStringArray = ["--still-out"]
const AT: Vector2 = Vector2(64.0 * 8 + 42.0, 64.0 * 8 + 8.0)
const NEAR: Array[float] = [-9.0, -7.5, -6.0, -4.5]
const FAR: Array[float] = [14.8, 16.1, 17.4, 18.7]
const ROWS: Array[float] = [-2.0, 2.0]
const TICKS: int = 8


func _ready() -> void:
	var world: World = World.new()
	world.start(Events, Data, 91)
	add_child(world)
	world.set_process(false)
	var city: CitySystem = CitySystem.new(true)
	world.add_system(city)
	city.steer_by_input = false
	city.focus = AT
	city.target = AT
	city.spawner.targets = CityTargets.riot(0, 0)
	var view: CityView = CityView.new()
	view.zoom = 1.0
	add_child(view)
	view.setup(city)
	var people: CityCharacters = CityCharacters.new(city, view, world.context())
	people.shields = ShieldTrue.make()
	people.rivet_on_foot = false
	await people.bake()
	await view.prewarm()
	world.loop().step()
	_line_up(city.sim)
	for tick: int in TICKS:
		world.loop().step()
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var out: String = ArenaArgs.parse().text("--still-out")
	get_tree().quit(0 if img != null and img.save_png(out) == OK else 1)


func _line_up(sim: CitySimBackend) -> void:
	for x: float in NEAR + FAR:
		for row: int in ROWS.size():
			var k: int = NEAR.find(x) if x < 0.0 else FAR.find(x)
			var squad: int = ShieldTrue.RIOT if k % 2 == 0 else RigVariant.SWAT
			var look: int = SimConst.ART_COP if row == 0 else squad
			var at: Vector2 = AT + Vector2(x, ROWS[row])
			var spec: Array = [SimConst.K_COP, at.x, at.y, 1.0, 0.0, look, 0, 0.0, 0.0, 0.0]
			var slot: int = sim.spawn(PackedFloat64Array(spec))
			var by_number: int = RigVariant.crowd_index_for(slot, BodyPlan.Kind.COP)
			Log.info("shield", "%.1f row %d slot %d number %d" % [x, row, slot, by_number])
