class_name BossRoom
extends Node
## n43 light (`--light-n43`): each boss arena's own light, per phase of the fight
## (data/tables/boss_rooms.json, gtai.boss_rooms/1): a grade of its own and a handful of lights on
## the ordinary LightLayer, which LampShadows reads like any street lamp. The next phase's light
## comes up through the phase change (he cannot be hurt then), one lamp after another. When he
## falls the lights that followed him find Rivet. On the gauntlet's street there is no room to
## light: the sky falls to the phase's grade over FALL_S, only the lights that follow the fighters
## come with it (the street has its own lamps), and LEAVE_S after his fall the street gets its sky
## back. Render only: it reads the fight each tick and writes nothing back.

const TABLE: String = "res://data/tables/boss_rooms.json"
const SCHEMA: String = "gtai.boss_rooms/1"
## The most lights one phase may hold (the light pool's budget is the street's too).
const MAX_LAMPS: int = 12
## A car this near its parking place (m) is the row's car.
const PARKED_M: float = 0.6
## On the street: the sky's fall as he arrives, and how long his light outlasts him (s).
const FALL_S: float = 1.5
const LEAVE_S: float = 3.0

var hook: BossHook = null
var lights: LightLayer = null
var stage: ArenaStage = null
var props: RoomProps = null
var hull: RoomHull = RoomHull.new(null)
## The room's phase shown now (-1 = none yet).
var shown: int = -1
var lamps: Array[RoomLamp] = []
var phases: Array[Dictionary] = []
var _tick: int = -1
var _since: int = 0
var _down: int = 0
var _left: bool = false
var _cars: Dictionary[int, VehicleBody] = {}
var _before: StringName = SkyN39.DAY


## BossView's hook: the room's light on `page`'s light layer, its props beside `floor`; nothing with
## the flag off, without a printed page, or for an arena without a row.
static func mount(floor: Node2D, page: PrintStage, p_stage: ArenaStage, p_hook: BossHook) -> void:
	if page == null or not LightN43.on():
		return
	var rows: Array[Dictionary] = phases_of(p_hook.fight.spec.arena.id)
	if rows.is_empty():
		return
	var room: BossRoom = BossRoom.new()
	room.hook = p_hook
	room.lights = page.lights
	room.phases = rows
	room.stage = p_stage
	room.hull = RoomHull.new(LampShadows.on_layer(page.actor_layer()))
	if not p_hook.embedded and not ViewMode.shared().is_flat():
		room.props = RoomProps.beside(floor, page.actor_layer(), p_hook.origin)
	page.add_child(room)


## The phase rows of arena `arena_id`, in the fight's order; empty when the room has none.
static func phases_of(arena_id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	for row: Dictionary in t.array(t.raw, "rooms"):
		if row["id"] == String(arena_id):
			out.assign(t.array(row, "phases"))
	return out


func _ready() -> void:
	_before = lights.grade


func _exit_tree() -> void:
	_dark(lamps)
	hull.drop()
	if not is_instance_valid(lights):
		return
	RoomFigures.clear(lights)
	if shown >= 0 and not _left:
		lights.set_grade(_before)


func _process(_delta: float) -> void:
	var fight: BossFight = hook.fight
	var tick: int = fight.now()
	if tick == _tick or _left:
		return
	var ticks: int = clampi(tick - _tick, 1, 8) if _tick >= 0 else 1
	_tick = tick
	if hook.embedded and fight.state == BossFight.State.DEFEATED:
		_down += ticks
		if _down * SimClock.TICK_DT >= LEAVE_S:
			_leave()
			return
	var changing: bool = fight.state == BossFight.State.TRANSITION
	var want: int = mini(fight.phase + int(changing), phases.size() - 1)
	if want != shown:
		_show(want, fight)
	_since += ticks
	var who: Dictionary[StringName, Vector2] = _who(fight)
	for l: RoomLamp in lamps:
		if l.lit(_since):
			_step(l, ticks, who)
		elif l.handle >= 0:
			_dark([l])
	hull.move_to(fight.body.pos)
	RoomFigures.show_on(lights, fight, hook.rivet_pos())
	if props != null:
		props.show_at(lamps, tick)


## Phase `index`'s lights: the grade falls through the phase change; a light of the same kind that
## followed someone stays lit and goes on from where it is.
func _show(index: int, fight: BossFight) -> void:
	var row: Dictionary = phases[index]
	var grade: StringName = StringName(str(row["grade"]))
	if shown < 0 and hook.embedded:
		lights.fade_grade(grade, roundi(FALL_S / SimClock.TICK_DT))
	elif shown < 0:
		lights.set_grade(grade)
	else:
		lights.fade_grade(grade, maxi(fight.spec.phases[index].transition, 30))
	shown = index
	_since = 0
	var old: Array[RoomLamp] = lamps
	lamps = []
	var rows: Array = row["lights"]
	for r: Dictionary in rows.slice(0, MAX_LAMPS):
		var l: RoomLamp = RoomLamp.of(r)
		if MotionPolicy.reduced():
			l.hold()
		if hook.embedded and l.follow == &"":
			continue
		for o: RoomLamp in old:
			if o.handle >= 0 and o.kind == l.kind and o.at == l.at and o.car == l.car:
				l.take_over(o)
				l.handle = o.handle
				l.after = 0
				o.handle = -1
				break
		lamps.append(l)
	_dark(old)
	var size_m: Array = row.get("hull_m", [])
	hull.size_to(size_m)
	hull.move_to(fight.body.pos)


## The street's own sky again; the room is done.
func _leave() -> void:
	_left = true
	hull.drop()
	RoomFigures.clear(lights)
	_dark(lamps)
	lights.fade_grade(_before, roundi(FALL_S / SimClock.TICK_DT))
	set_process(false)


func _dark(which: Array[RoomLamp]) -> void:
	for l: RoomLamp in which:
		if l.handle >= 0 and is_instance_valid(lights):
			lights.remove(l.handle)
		l.handle = -1


func _step(l: RoomLamp, ticks: int, who: Dictionary[StringName, Vector2]) -> void:
	var at: Vector2
	var angle: float
	if l.car >= 0:
		var body: VehicleBody = _car(l.car)
		if body == null:
			_dark([l])
			return
		at = body.pos + l.at.rotated(body.head.angle())
		angle = body.head.angle() + l.heading
	else:
		l.step(ticks, hook.origin, who)
		at = l.spot()
		angle = l.angle()
	if l.handle < 0:
		l.handle = lights.add(l.kind, at * SimConst.PX_PER_M, angle, _tick)
	else:
		lights.move(l.handle, at * SimConst.PX_PER_M, angle)


## The arena row's parked car `i`, found once where the hook parked it; null once it is a wreck.
func _car(i: int) -> VehicleBody:
	if not _cars.has(i) and stage != null and stage.vehicles != null:
		var parked: Array[BossSpec.Parked] = hook.fight.spec.arena.parked
		for b: VehicleBody in stage.vehicles.cars:
			if i < parked.size() and b.pos.distance_to(hook.origin + parked[i].at) < PARKED_M:
				_cars[i] = b
	var body: VehicleBody = _cars.get(i)
	return body if body != null and body.state != VehicleBody.State.WRECK else null


func _who(fight: BossFight) -> Dictionary[StringName, Vector2]:
	var rivet: Vector2 = hook.rivet_pos()
	var down: bool = fight.state == BossFight.State.DEFEATED
	var boss: Vector2 = rivet if down else fight.body.pos
	return {&"boss": boss, &"rivet": rivet, &"mid": (boss + rivet) * 0.5}
