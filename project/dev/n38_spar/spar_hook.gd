class_name SparHook
extends BossHook
## Installed only in the dev scene, in the slot normally used by the empty arena boss hook.

const TABLE: String = "res://dev/n38_spar/spar.json"
const ID: StringName = &"latch"

var spring: SparMoves
var _in_line: bool = false
var _standing: int = 0
var _in_reach: int = 0
var _before: Vector2 = Vector2.INF


static func spec_of() -> BossSpec:
	return BossSpec.from_table(DataTable.open(TABLE, BossSpec.SCHEMA), ID)


static func install(session: ArenaSession, phase: int = 0) -> SparHook:
	if not LaunchArgs.on(BossBrain.FLAG):
		return null
	var spec: BossSpec = spec_of()
	var stage: ArenaStage = session.stage
	if spec == null or stage.plan.area(String(spec.arena.area)) == null:
		return null
	for i: int in stage.hooks.size():
		var old: BossHook = stage.hooks[i] as BossHook
		if old == null or old.fight != null:
			continue
		var hook: SparHook = SparHook.new()
		hook.station = old.station
		stage.hooks[i] = hook
		hook.mount(session, spec, phase)
		return hook
	return null


func mount(session: ArenaSession, spec: BossSpec, phase: int) -> void:
	var stage: ArenaStage = session.stage
	var floor_rect: Rect2 = stage.plan.area(String(spec.arena.area)).rect
	var at: Vector2 = floor_rect.get_center()
	BossFloor.clear(stage)
	clear_pit(stage)
	spec.apply_repair(stage.arena.tuning)
	stage.arena.rivet.pos = at + spec.arena.rivet_at
	stage.plan.rivet_start = stage.arena.rivet.pos
	engage(stage, session.world.context().rng, spec, at + spec.arena.boss_at, floor_rect)
	spring = SparMoves.new()
	fight.moves = spring
	fight.body.facing = fight.body.pos.direction_to(rivet_pos())
	fight.start(phase)
	_last_hp = fight.body.hp
	stage.arena.announce_boss(ID)


## BossFloor removes occupants but leaves the pit's stacked crates and cover in place.
## Rebuild only this session's static collisions, retaining the shared walls object.
static func clear_pit(stage: ArenaStage) -> void:
	for site: ArenaStation in stage.stations.stations:
		if site.id == "pit":
			site.props.clear()
	var floor_walls: ArenaWalls = ArenaWalls.from_stations(stage.stations, stage.plan.base)
	stage.walls.boxes.assign(floor_walls.boxes)
	stage.walls.kinds.assign(floor_walls.kinds)


## The pit is a starting mark. Only real cover stops pursuit beyond it.
func _keep_in(f: BossFight) -> void:
	f.body.pos = _arena.walls.push_out(f.body.pos, f.body.radius_m)


func step(stage: ArenaStage, tick: int) -> void:
	var r: Fighter = stage.arena.rivet
	if fight.body.hp < _last_hp and fight.state != BossFight.State.DOWN:
		spring.impact(tick)
	var was_active: bool = fight.state == BossFight.State.ACTIVE
	if fight.state == BossFight.State.WINDUP and not fight.locked:
		_in_line = false
	super.step(stage, tick)
	var read: BossRead = fight.brain.seen
	if fight.locked and fight.state == BossFight.State.WINDUP and not read.rolling:
		_in_line = BossZone.hits(fight.attack, fight.origin, fight.aim, r.pos, r.radius_m)
	var perfect: bool = was_active and read.rolling and not r.exposed and r.alive()
	var due: bool = fight.attack != null and fight.attack.id != SparMoves.DRIVE and fight.t == 1
	var dodge: bool = perfect and (fight.met or (_in_line and due))
	spring.settle(fight, stance != null and stance.parry_tick == tick, dodge)
	fight.met = false  # do not count contact again during DOWN
	_watch(r)


func _watch(r: Fighter) -> void:
	var free: bool = fight.state in [BossFight.State.IDLE, BossFight.State.RECOVER]
	var close: bool = fight.body.pos.distance_to(r.pos) <= fight.spec.attacks[SparMoves.KNOCK].max_m
	if r.alive() and free and close:
		_in_reach += 1
		_standing += int(_before.is_equal_approx(fight.body.pos))
	_before = fight.body.pos


func telemetry() -> Dictionary:
	var out: Dictionary = super.telemetry()
	out["standing"] = _standing
	out["free_in_reach"] = _in_reach
	return out


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(int(_in_line))


func attach_view(view: Node) -> void:
	var v: CollectCallView = view as CollectCallView
	if v == null:
		return
	var body: SparBody = SparBody.new()
	body.fight = fight
	body.blood = v.blood
	body.arena = _arena
	body.stance = stance
	if stance != null:
		body.add_child(BossParryFlash.of(stance, fight, BossView.INK_PX_PER_M))
	if v.print_stage != null:
		body.z_index = RenderLayers.z(&"actors")
		body.scale = v.cast_view.scale
		v.print_stage.actor_layer().add_child(body)
	else:
		v.add_child(body)
	BossView._attach_bars(v, self)
	var cam: BossCam = BossCam.new()
	cam.view = v
	cam.hook = self
	v.add_child(cam)
