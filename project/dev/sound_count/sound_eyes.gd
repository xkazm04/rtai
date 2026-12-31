class_name SoundEyes
extends RefCounted
## n45 sound-gaps (dev): what a player sees happen, read off the game and not off its audio, one
## row an event: f frame, k kind, w weapon or detail, by who. SoundFight reads the fight (the
## arena and its duel, Rivet's hands, the boss), this class the bus of Events and the city's cars.

const BUS_KINDS: Array[StringName] = [
	&"soul_swapped",
	&"vehicle_hijacked",
	&"actor_knocked_down",
	&"wanted_changed",
	&"cash_changed",
	&"vehicle_entered",
	&"vehicle_exited",
	&"vehicle_wrecked",
	&"pedestrian_struck",
	&"wave_started",
	&"boss_engaged",
	&"attack_telegraphed",
	&"player_hit",
	&"rivet_knocked",
	&"run_ended",
]
const LOOK_EVERY: int = 20

var frame: int = 0
var rows: Array[Dictionary] = []
var _fight: SoundFight = SoundFight.new(_note)
var _stage: CollectCallStage = null
var _world: World = null
var _lost: Dictionary[int, float] = {}
var _wreck: Dictionary[int, bool] = {}


func watch_bus(bus: EventBus) -> void:
	for id: StringName in BUS_KINDS:
		var note: Callable = func(first: Variant = "") -> void: _note(id, str(first))
		var spare: int = 0
		for info: Dictionary in bus.get_signal_list():
			var args: Array = info["args"]
			spare = args.size() - 1 if info["name"] == id else spare
		@warning_ignore("return_value_discarded")
		bus.connect(id, note.unbind(spare) if spare > 0 else note)


## Rivet's place in the fight, m (INF: no fight yet).
func rivet_m() -> Vector2:
	return _stage.arena.rivet.pos if _stage != null and _stage.arena != null else Vector2.INF


func state_hash() -> String:
	return _world.loop().state_hash() if is_instance_valid(_world) else ""


func look(root: Node) -> void:
	if (_stage == null or _world == null) and frame % LOOK_EVERY == 1:
		_find(root)
	if _stage != null and _stage.arena != null:
		_fight.step(_stage)
	if is_instance_valid(_world) and _world.vehicles != null:
		_cars(_world.vehicles)


func _find(root: Node) -> void:
	for n: Node in root.find_children("*", "", true, false):
		if _world == null and n is World:
			_world = n
		var held: Object = n.get("session")
		if held is ArenaSession:
			_stage = (held as ArenaSession).stage
	if _stage == null and _world != null and _world._roam != null:
		_stage = _world._roam.stage


## A car's blow by its strength: hp lost since the last frame.
func _cars(svc: VehicleService) -> void:
	for b: VehicleBody in svc.cars:
		var lost: float = b.hp_lost - _lost.get(b.id, b.hp_lost)
		var wreck: bool = b.state == VehicleBody.State.WRECK
		if wreck and not _wreck.get(b.id, wreck):
			_note(&"car_wreck", "", b == svc.driving)
		elif lost > 0.0:
			var how: String = "hard" if lost >= 22.0 else ("mid" if lost >= 8.0 else "light")
			_note(&"car_hit", how, b == svc.driving)
		_lost[b.id] = b.hp_lost
		_wreck[b.id] = wreck


func _note(kind: StringName, detail: String, mine: bool = false) -> void:
	rows.append({"f": frame, "k": kind, "w": detail, "mine": mine})
