class_name HalvesRun
extends Node
## One take of the halves course: an empty street, a weapon in hand, one act on the run.

## A hit on the claw is a heavy one (his drawn hit, RivetBeatRows.HEAVY), with a gun a light one.
const HIT_HP: float = 8.0
const HEAVY_HP: float = 40.0

var hands: HalvesInput = HalvesInput.new()
var turn: float = 0.0
var speed: float = 1.0
var from: Vector2 = Vector2(7.0, 0.0)  ## Where he starts, m off the street's own start.
var rival: HalvesRival
var then: StringName = &""  ## What he presses `then_at` ticks after the roll's press.
var then_at: int = 0
var still: bool = false  ## The camera waits where he pressed.
var _act: String
var _session: GauntletSession
var _view: GauntletView
var _cast: ArenaRigs = ArenaRigs.new()
var _events: EventBus = EventBus.new()
var _home: Vector2


## `act` is the act, or act:weapon (a claw for claw, else a pistol).
func open(act: String, ppm: int) -> bool:
	process_priority = 2000  # the rival bends what every pose of the frame left
	_act = act.get_slice(":", 0)
	var weapon: StringName = MeleeTable.CLAW if _act in ["claw", "roll"] else &"pistol"
	if act.contains(":"):
		weapon = StringName(act.get_slice(":", 1))
	var run: GauntletRun = GauntletRun.new()
	run.controls = &"wheel"
	run.seed = 1
	add_child(_events)
	_session = GauntletSession.open_street(_events, Data, run, hands)
	hands.actions = _session.actions
	add_child(_session.world)
	_session.world.set_process(false)
	_session.step()
	if not _equip(weapon):
		return false
	for i: int in 45:
		_session.step()
	_home = _session.stage.arena.rivet.pos + from
	_view = GauntletView.new(_session.street)
	_view.px_per_m = ppm
	_view.focus = _home
	_view.bind(_session.stage, CollectCallWorld.new(_session.stage), null)
	add_child(_view)
	_view.hud_view.visible = false
	add_child(_cast)
	var ok: bool = _cast.attach(_session.stage, _view, _session.world.context())
	if _cast.ghost_view != null:
		_cast.ghost_view.hud.visible = false
	return ok


func _equip(weapon: StringName) -> bool:
	var arena: CombatArena = _session.stage.arena
	if weapon == RivetCarry.RIFLE:
		arena.rifle_drops.append(arena.rivet.pos)
		return StageActions.interact(_session.stage)
	if weapon == MeleeTable.CLAW:
		return true
	return _session.bonuses.apply({"kind": "weapon", "ref": weapon})


## One tick on `heading` (radians), `age` ticks from the act; `fresh` = back (a roll 2.5 m short).
func step(heading: float, age: int, fresh: bool) -> void:
	var arena: CombatArena = _session.stage.arena
	if fresh:
		arena.rivet.pos = _home - Vector2(0.0, sin(heading) * (2.5 if _act == "roll" else 0.0))
		arena.rivet.hp = arena.rivet.max_hp  # well before the hit: his view reads the drop
	var dir: Vector2 = Vector2.from_angle(heading)
	hands.move = dir * speed
	hands.aim = dir.rotated(turn)
	hands.press = &""
	match _act:
		"claw":
			hands.press = &"melee" if age in [0, 14, 28] else &""
		"reload":
			if age == -1 and arena.gun != null:
				arena.gun.trigger.ammo = 1
			hands.press = &"reload" if age == 0 else &""
		"fire":
			hands.press = &"fire" if age >= 0 and age % 16 < 2 else &""
		"roll":
			hands.press = &"roll" if age == 0 else then if age in [then_at, then_at + 1] else &""
		"hit":
			if age == 0:
				arena.hit_dir = dir.rotated(PI * 0.75)
				var hp: float = HIT_HP if arena.gun != null else HEAVY_HP
				arena.damage(arena.rivet, hp, 0, &"pistol")
	_session.step()
	if not still or age < 0:
		_view.focus = arena.rivet.pos + (dir * 1.6 if still else Vector2.ZERO)


func _process(_delta: float) -> void:
	if rival != null and _session != null:
		rival.apply(_cast.rigs.rig_for(_session.stage.arena.rivet.id))


## His rig on the screen (px).
func on_screen() -> Vector2:
	var rig: CutRig = _cast.rigs.rig_for(_session.stage.arena.rivet.id)
	return rig.get_canvas_transform() * rig.global_position


func close() -> void:
	_session.close()
	_session = null
