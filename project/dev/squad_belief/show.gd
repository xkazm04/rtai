extends Node
## n43 hunters film: the loading bay, one squad and one Rivet who walks a fixed script, so the
## flag on and off can be filmed from the same first tick and the same camera. Rivet's moves are
## staged; every move of the squad is the game's.
##   --case=hide|away|camp|turtle|kite   --ticks=<n>   --ppm=<n>   --trace
##   --guns: contractors and swat, men with a move of their own

const KNOWN_FLAGS: PackedStringArray = ["--case", "--guns", "--ppm", "--ticks", "--trace"]
const Pad = preload("res://dev/squad_belief/show_pad.gd")
## x, y and whether he carries the riot shield.
const CAST: Array[Vector3] = [
	Vector3(17, 0.5, 0),
	Vector3(19, -1.5, 0),
	Vector3(20, 2.5, 0),
	Vector3(22, 0, 0),
	Vector3(18.5, 3.5, 1)
]

var bus: EventBus = EventBus.new()
var data: DataStore = DataStore.new()
var session: GauntletSession
var street: GauntletView
var input: Pad = Pad.new()
var rigs: ArenaRigs
var _ticks: int = 900
var _trace: bool = false


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_ticks = args.text("--ticks", "900").to_int()
	_trace = args.has("--trace")
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	run.controls = &"wheel"
	session = GauntletSession.open_street(bus, data, run, input)
	if session == null or not input.choose(args.text("--case", "hide")):
		Log.error("show", "no such case or no street")
		get_tree().quit(2)
		return
	add_child(session.world)
	session.world.set_process(false)
	input.stage = session.stage
	_cast(args.has("--guns"))
	street = GauntletView.new(session.street)
	street.px_per_m = args.text("--ppm", "44").to_int()
	street.focus = Vector2(13.0, 0.0)
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	rigs = ArenaRigs.new()
	add_child(rigs)
	if not rigs.attach(session.stage, street, session.world.context()):
		Log.error("show", "no rigs")
		get_tree().quit(2)


func _cast(guns: bool) -> void:
	var arena: CombatArena = session.stage.arena
	for p: ArenaStation.Prop in session.street.current().station.props:
		if p.kind == "cover_high":
			p.at.y += 0.6  # room for Rivet between the cargo and the wall
	session.street.rebuild(session.stage)
	arena.rivet.pos = input.start()
	arena.rivet.max_hp = 2000.0
	arena.rivet.hp = 2000.0
	for row: Vector3 in CAST:
		var at: Vector2 = Vector2(row.x, row.y)
		at.x = 2.0 * Pad.MIDDLE_X - at.x if input.west else at.x
		var kind: StringName = &"riot_cop" if row.z > 0.0 else &"patrol_cop"
		if guns:
			kind = &"contractor" if row.z > 0.0 or row.y > 1.0 else &"swat"
		var h: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
		h.pos = at
		h.hp = 2000.0
		h.max_hp = 2000.0


func _process(_delta: float) -> void:
	if session == null:
		return
	session.step()
	var arena: CombatArena = session.stage.arena
	if _trace and session.stage.tick % 30 == 0:
		_trace_line(arena)
	if session.stage.tick >= _ticks:
		set_process(false)
		get_tree().quit()


func _trace_line(arena: CombatArena) -> void:
	var parts: PackedStringArray = PackedStringArray()
	for e: EnemyAgent in arena.squad_ai.pit.agents:
		@warning_ignore("return_value_discarded")
		parts.append("%d%s%.1f,%.1f" % [e.id, "+" if e.sees else "-", e.pos.x, e.pos.y])
	var at: Vector2 = arena.rivet.pos
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	var knows: SquadMemory = tactics.memory if tactics != null else null
	var spot: Vector2 = knows.spot if knows != null else at
	var plan: String = "-"
	if tactics != null and tactics.playbook != null:
		plan = String(tactics.playbook.plan)
	var head: Array = [arena.tick, at.x, at.y, spot.x, spot.y, plan, " ".join(parts)]
	Log.info("show", "%d R%.1f,%.1f B%.1f,%.1f %s %s" % head)


func _exit_tree() -> void:
	if session != null:
		session.close()
	if is_instance_valid(bus):
		bus.free()
	if is_instance_valid(data):
		data.free()
