class_name JumpScene
extends RefCounted
## Everybody down or dead in a running fight, and what throws bodies there, handed to a JumpWatch
## once a tick: the arena's fighters and, in the city, the crowd of the sim. It reads, never writes.

var watch: JumpWatch
var rise: RiseWatch = RiseWatch.new()
var boards: BoardWatch = BoardWatch.new()
var stage: ArenaStage
var cast: ArenaRigs
var service: VehicleService
## The kills' own copies (null: a fight without them).
var kill_view: KillView
## The city only: its crowd and its rigs.
var city: CitySystem
var people: CharacterRigs
var _blasts: int = -1


func _init(p_watch: JumpWatch, p_stage: ArenaStage, p_cast: ArenaRigs) -> void:
	watch = p_watch
	stage = p_stage
	cast = p_cast
	service = p_stage.vehicles
	@warning_ignore("return_value_discarded")
	stage.arena.struck.connect(_on_struck)
	@warning_ignore("return_value_discarded")
	stage.arena.damaged.connect(_on_damaged)


func _on_damaged(h: Fighter, _hp: float, weapon: StringName, _at: Vector2, _k: float) -> void:
	h.set_meta(&"jump_hurt", "%s at %d" % [weapon, stage.tick])


func _on_struck(victim: Fighter, _dir: Vector2, _lethal: bool, _weapon: StringName) -> void:
	var id: String = "foe %d" % victim.id
	watch.throw(id, "blow", stage.tick)


func see(tick: int) -> void:
	var cars: Array[Vector2] = _moving_cars()
	for h: Fighter in stage.arena.hostiles:
		var id: String = "foe %d" % h.id
		if not h.alive() and not h.machine and not h.brain_owned:
			boards.see(h, cast, tick)  # n45 no-boards: also the bodies a kill took over
		if h.brain_owned or cast.hidden.has(h.id) or cast.gone.has(h.id):
			continue
		_rise(h, id, tick)
		var fx: FighterFx = stage.arena.areas.effect(h) if stage.arena.areas != null else null
		if h.alive() and (fx == null or fx.down_ticks <= 0):
			watch.forget(id)
			continue
		var kind: String = String(h.archetype) + ("" if not h.alive() else " (down)")
		var t: JumpWatch.Track = watch.see(id, kind, h.pos, DrawnBody.of_foe(cast, h), tick)
		t.kind = kind
		t.weapon = h.get_meta(&"jump_hurt", "")
		_thrown(id, h.pos, cars, tick)
	if kill_view != null:
		rise.see_copies(kill_view, tick)
	if city != null:
		_crowd(cars, tick)


## n45 dead-stand: the dead stay down.
func _rise(h: Fighter, id: String, tick: int) -> void:
	var drawn: DrawnBody = DrawnBody.of_foe(cast, h)
	var rig: CutRig = cast.rigs.rig_for(h.id)
	if h.alive():
		rise.alive(id, cast.react.state_family(h), rig, drawn)
	elif not h.machine:
		var hurt: String = h.get_meta(&"jump_hurt", "")
		rise.see(id, String(h.archetype), hurt, drawn, tick)
		rise.plays(id, rig)


func _crowd(cars: Array[Vector2], tick: int) -> void:
	var snap: PackedFloat64Array = city.sim.snapshot()
	var here: Dictionary[String, bool] = {}
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var kind: int = int(snap[r + 1])
		var mode: int = int(snap[r + 2])
		var down: bool = mode == SimConst.M_DEAD or mode == SimConst.M_DOWN
		if down and (kind == SimConst.K_PED or kind == SimConst.K_COP):
			var slot: int = int(snap[r])
			var id: String = "crowd %d" % slot
			var at: Vector2 = Vector2(snap[r + 4], snap[r + 5])
			var who: String = "officer" if kind == SimConst.K_COP else "passer-by"
			who += "" if mode == SimConst.M_DEAD else " (down)"
			var drawn: DrawnBody = DrawnBody.of_person(people, slot)
			var t: JumpWatch.Track = watch.see(id, who, at, drawn, tick)
			t.kind = who
			if mode == SimConst.M_DEAD:
				rise.see(id, who, "city", drawn, tick)
				rise.plays(id, people.rig_for(slot))
			_thrown(id, at, cars, tick)
			here[id] = true
		r += SimConst.SNAP_STRIDE
	watch.keep_only("crowd ", here)


func _thrown(id: String, at: Vector2, cars: Array[Vector2], tick: int) -> void:
	for c: Vector2 in cars:
		if c.distance_to(at) < JumpWatch.CAR_M:
			watch.throw(id, "car", tick)
	var areas: FightAreas = stage.arena.areas
	if areas == null:
		return
	for i: int in areas.blasts.size():
		var b: Vector3 = areas.blasts[i]
		if areas.blast_ticks[i] >= tick - 1 and Vector2(b.x, b.y).distance_to(at) < b.z + 1.0:
			watch.throw(id, "blast", tick)


func _moving_cars() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if service != null:
		for b: VehicleBody in service.cars:
			if b.speed() > JumpWatch.CAR_MPS:
				out.append(b.pos)
	if city == null:
		return out
	var way: Vector2 = Vector2(JumpWatch.CAR_MPS, INF)
	for c: Vector4 in RoamCars.near(city.sim.snapshot(), city.target, RoamCars.NEAR_M, way):
		out.append(Vector2(c.x, c.y))
	return out
